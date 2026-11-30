import { CATALOGUE } from "../../src/modules/billing/domain/catalogue.js";
import { createHmac } from "node:crypto";
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  createBilling,
  RazorpayGateway,
  type BillingStore,
  type EntitlementRow,
  type PurchaseRow,
  type PurchaseStatus,
} from "../../src/modules/billing/index.js";

const WEBHOOK_SECRET = "whsec_test_0123456789";
const KEY_SECRET = "key_secret_0123456789";

class MemStore implements BillingStore {
  async products() {
    return [...CATALOGUE];
  }
  async updateProduct() {}
  rows: PurchaseRow[] = [];
  ents: (EntitlementRow & { userId: string })[] = [];
  async createPending(p: { userId: string; productId: string; orderId: string; amountPaise: number; at: Date }) {
    const row: PurchaseRow = { id: `p${this.rows.length}`, ...p, paymentId: null, status: "pending", createdAt: p.at, paidAt: null };
    this.rows.push(row);
    return row;
  }
  async byOrderId(orderId: string) {
    return this.rows.find((r) => r.orderId === orderId) ?? null;
  }
  async markPaid(orderId: string, paymentId: string, at: Date) {
    const r = this.rows.find((x) => x.orderId === orderId && (x.status === "pending" || x.status === "failed"));
    if (!r) return false;
    Object.assign(r, { status: "paid", paymentId, paidAt: at });
    return true;
  }
  async markFailed(orderId: string) {
    const r = this.rows.find((x) => x.orderId === orderId);
    if (r) r.status = "failed";
  }
  async markRefunded(orderId: string) {
    const r = this.rows.find((x) => x.orderId === orderId && x.status === "paid");
    if (!r) return false;
    r.status = "refunded";
    return true;
  }
  async purchasesOf(userId: string) {
    return this.rows.filter((r) => r.userId === userId);
  }
  async entitlementsOf(userId: string) {
    return this.ents.filter((e) => e.userId === userId);
  }
  async addEntitlement(e: { userId: string; kind: "pro" | "exam_pass"; startsAt: Date; endsAt: Date; source: string }) {
    this.ents.push({ ...e, revokedAt: null });
  }
  async revokeBySource(source: string, at: Date) {
    for (const e of this.ents) if (e.source === source) e.revokedAt = at;
  }
  async recent(f: { status: PurchaseStatus | null; limit: number }) {
    return this.rows.slice(0, f.limit).map((r) => ({ ...r, email: null }));
  }
  async totals() {
    return { paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 };
  const credited = new Set<string>();
  }
}

function harness(opts: { keyId?: string; live?: boolean } = {}) {
  const store = new MemStore();
  const sparks = new Map<string, number>();
  const audits: { action: string }[] = [];
  let n = 0;
  const gateway = new RazorpayGateway(
    { keyId: opts.keyId ?? "rzp_test_abc12345", keySecret: KEY_SECRET, webhookSecret: WEBHOOK_SECRET },
    (async () => new Response(JSON.stringify({ id: `order_${++n}` }), { status: 200 })) as typeof fetch,
  );
  const billing = createBilling({
    store,
    sparks: {
      creditPurchase: async (u, a, ref) => (credited.has(ref) ? false : (credited.add(ref), sparks.set(u, (sparks.get(u) ?? 0) + a), true)),
      reversePurchase: async (u, a) => (sparks.set(u, (sparks.get(u) ?? 0) - a), true),
      balance: async (u) => sparks.get(u) ?? 0,
    },
    gateway,
    audit: { record: async (e) => void audits.push(e) },
    clock: new FakeClock("2026-11-30T00:00:00.000Z"),
    live: opts.live ?? false,
  });
  return { billing, store, sparks, audits };
}

const user = { userId: "u1", email: "a@example.test", isGuest: false };
const sign = (body: string) => createHmac("sha256", WEBHOOK_SECRET).update(body).digest("hex");
const checkoutSig = (o: string, p: string) => createHmac("sha256", KEY_SECRET).update(`${o}|${p}`).digest("hex");

describe("billing security", () => {
  it("live Razorpay keys cannot take money while BILLING_LIVE is off", async () => {
    const h = harness({ keyId: "rzp_live_abc12345", live: false });
    await expect(h.billing.createOrder(user, "pro_1m")).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
    const on = harness({ keyId: "rzp_live_abc12345", live: true });
    await expect(on.billing.createOrder(user, "pro_1m")).resolves.toMatchObject({ amountPaise: 14_900 });
  });

  it("test keys keep working with BILLING_LIVE off", async () => {
    const h = harness();
    await expect(h.billing.createOrder(user, "sparks_100")).resolves.toMatchObject({ amountPaise: 2_900 });
  });

  it("a signed webhook whose amount differs from the order grants nothing", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "sparks_800");
    const body = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_1", order_id: o.orderId, amount: 100, currency: "INR" } } } });
    await h.billing.webhook(body, sign(body));
    expect(h.sparks.get("u1") ?? 0).toBe(0);
    expect(h.audits.some((a) => a.action === "billing.amount_mismatch")).toBe(true);
    expect(h.store.rows[0]!.status).toBe("pending");
  });

  it("the full amount grants once, even when the webhook is replayed", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "sparks_100");
    const body = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_1", order_id: o.orderId, amount: 2_900, currency: "INR" } } } });
    await h.billing.webhook(body, sign(body));
    await h.billing.webhook(body, sign(body));
    expect(h.sparks.get("u1")).toBe(100);
  });

  it("an unsigned or wrongly signed webhook is rejected", async () => {
    const h = harness();
    await expect(h.billing.webhook("{}", "0".repeat(64))).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
  });

  it("another user cannot verify someone else's order", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "pro_1m");
    await expect(h.billing.verify("u2", o.orderId, "pay_1", checkoutSig(o.orderId, "pay_1"))).rejects.toMatchObject({ code: "ORDER_NOT_FOUND" });
    await expect(h.billing.verify("u1", o.orderId, "pay_1", "f".repeat(64))).rejects.toMatchObject({ code: "PAYMENT_SIGNATURE_INVALID" });
  });

  it("a refund revokes the Pro it bought", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "pro_1m");
    await h.billing.verify("u1", o.orderId, "pay_1", checkoutSig(o.orderId, "pay_1"));
    expect(await h.billing.isPro("u1")).toBe(true);
    const body = JSON.stringify({ event: "refund.processed", payload: { payment: { entity: { id: "pay_1", order_id: o.orderId } } } });
    await h.billing.webhook(body, sign(body));
    expect(await h.billing.isPro("u1")).toBe(false);
  });
});
