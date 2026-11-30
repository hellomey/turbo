import { DomainError } from "../../../shared/errors.js";
import type { Clock } from "../../../shared/index.js";
import { CATALOGUE, GST_NOTE, productOf, type ProductDef } from "../domain/catalogue.js";

const DAY_MS = 24 * 60 * 60 * 1000;

export type PurchaseStatus = "pending" | "paid" | "refunded" | "failed";

export interface PurchaseRow {
  id: string;
  userId: string;
  productId: string;
  orderId: string;
  paymentId: string | null;
  amountPaise: number | null;
  status: PurchaseStatus;
  createdAt: Date;
  paidAt: Date | null;
}

export interface EntitlementRow {
  kind: "pro" | "exam_pass";
  startsAt: Date;
  endsAt: Date | null;
  revokedAt: Date | null;
  source: string;
}

export interface BillingStore {
  createPending(p: { userId: string; productId: string; orderId: string; amountPaise: number; at: Date }): Promise<PurchaseRow>;
  byOrderId(orderId: string): Promise<PurchaseRow | null>;
  /** pending|failed -> paid. Returns false when it was already paid (a repeat), so grants happen once. */
  markPaid(orderId: string, paymentId: string, at: Date, raw: unknown): Promise<boolean>;
  markFailed(orderId: string, raw: unknown): Promise<void>;
  /** paid -> refunded. False if not paid or already refunded. */
  markRefunded(orderId: string, at: Date, raw: unknown): Promise<boolean>;
  purchasesOf(userId: string, limit: number): Promise<PurchaseRow[]>;
  entitlementsOf(userId: string): Promise<EntitlementRow[]>;
  addEntitlement(e: { userId: string; kind: "pro" | "exam_pass"; startsAt: Date; endsAt: Date; source: string }): Promise<void>;
  revokeBySource(source: string, at: Date): Promise<void>;
  recent(f: { status: PurchaseStatus | null; limit: number }): Promise<(PurchaseRow & { email: string | null })[]>;
  totals(since: Date): Promise<{ paidPaise: number; paidCount: number; todayPaise: number; todayCount: number }>;
}

/** Razorpay, behind a port so tests never call the network. */
export interface PaymentGateway {
  readonly configured: boolean;
  readonly keyId: string;
  createOrder(a: { amountPaise: number; receipt: string; notes: Record<string, string> }): Promise<{ id: string }>;
  /** HMAC-SHA256(orderId + "|" + paymentId, key secret) === signature, compared in constant time. */
  verifyPayment(orderId: string, paymentId: string, signature: string): boolean;
  /** HMAC-SHA256(raw body, webhook secret) === signature. */
  verifyWebhook(rawBody: string, signature: string): boolean;
}

export interface BillingDeps {
  store: BillingStore;
  gateway: PaymentGateway;
  sparks: {
    creditPurchase(userId: string, amount: number, ref: string): Promise<boolean>;
    reversePurchase(userId: string, amount: number, ref: string): Promise<boolean>;
    balance(userId: string): Promise<number>;
  };
  /** The user's nearest exam date, for the Exam Pass. Null when none is set. */
  examDateOf(userId: string): Promise<Date | null>;
  audit: { record(e: { actor: { userId: string | null; role: string }; action: string; target: string; after?: unknown }): Promise<void> };
  clock: Clock;
  live: boolean;
}

/** Razorpay live keys start with rzp_live_; test keys with rzp_test_. */
export const isLiveKey = (keyId: string) => keyId.startsWith("rzp_live_");

export function listProducts(d: Pick<BillingDeps, "live">) {
  return {
    items: CATALOGUE.map((p) => ({ ...p })),
    currency: "INR" as const,
    gstNote: GST_NOTE,
    live: d.live,
  };
}

/** Pro (or Exam Pass) is active now; the latest end date wins. */
export function proUntil(rows: EntitlementRow[], now: Date): Date | null {
  let until: Date | null = null;
  for (const e of rows) {
    if (e.revokedAt || e.startsAt > now) continue;
    if (!e.endsAt || e.endsAt <= now) continue;
    if (!until || e.endsAt > until) until = e.endsAt;
  }
  return until;
}

export async function entitlementOf(d: BillingDeps, userId: string): Promise<"free" | "pro"> {
  return proUntil(await d.store.entitlementsOf(userId), d.clock.now()) ? "pro" : "free";
}

export async function mySubscription(d: BillingDeps, userId: string) {
  const now = d.clock.now();
  const [ents, purchases, sparks] = await Promise.all([
    d.store.entitlementsOf(userId),
    d.store.purchasesOf(userId, 50),
    d.sparks.balance(userId),
  ]);
  const until = proUntil(ents, now);
  return {
    plan: until ? ("pro" as const) : ("free" as const),
    proUntil: until ? until.toISOString() : null,
    sparks,
    purchases: purchases.map(view),
  };
}

export function view(p: PurchaseRow) {
  return {
    id: p.id,
    productId: p.productId,
    title: productOf(p.productId)?.title ?? p.productId,
    amountPaise: p.amountPaise,
    status: p.status,
    createdAt: p.createdAt.toISOString(),
    paidAt: p.paidAt ? p.paidAt.toISOString() : null,
    paymentRef: p.paymentId,
  };
}

export async function createOrder(
  d: BillingDeps,
  user: { userId: string; email: string | null; isGuest: boolean },
  productId: string,
) {
  if (!d.gateway.configured) throw new DomainError("PAYMENTS_NOT_SET_UP");
  // BILLING_LIVE is the founder's switch: live keys never take real money while it is off.
  if (!d.live && isLiveKey(d.gateway.keyId)) throw new DomainError("PAYMENTS_NOT_SET_UP");
  if (user.isGuest || !user.email) throw new DomainError("GUEST_CANNOT_PAY");
  const product = productOf(productId);
  if (!product) throw new DomainError("VALIDATION_FAILED", { field: "productId" });
  const now = d.clock.now();
  let order: { id: string };
  try {
    order = await d.gateway.createOrder({
      amountPaise: product.pricePaise,
      receipt: `hm_${now.getTime().toString(36)}`,
      notes: { userId: user.userId, productId: product.id },
    });
  } catch {
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  await d.store.createPending({ userId: user.userId, productId: product.id, orderId: order.id, amountPaise: product.pricePaise, at: now });
  return {
    orderId: order.id,
    productId: product.id,
    amountPaise: product.pricePaise,
    currency: "INR" as const,
    keyId: d.gateway.keyId,
    name: "HeyMey",
    description: product.title,
    prefillEmail: user.email,
  };
}

/** Grants what the order bought, exactly once (markPaid is the gate). */
async function grant(d: BillingDeps, row: PurchaseRow, paymentId: string, raw: unknown): Promise<boolean> {
  const now = d.clock.now();
  if (!(await d.store.markPaid(row.orderId, paymentId, now, raw))) return false;
  const product = productOf(row.productId) as ProductDef;
  if (product.kind === "sparks") {
    await d.sparks.creditPurchase(row.userId, product.sparks ?? 0, row.orderId);
  } else {
    // Prepaid time stacks: a new purchase starts when the current Pro ends.
    const current = proUntil(await d.store.entitlementsOf(row.userId), now);
    const startsAt = current && current > now ? current : now;
    let endsAt = new Date(startsAt.getTime() + (product.days ?? 30) * DAY_MS);
    if (product.kind === "exam_pass") {
      const exam = await d.examDateOf(row.userId);
      // Until the exam day ends (IST), never longer than the 12-month cap, never shorter than 7 days.
      if (exam && exam > now) {
        const examEnd = new Date(exam.getTime() + DAY_MS);
        const floor = new Date(startsAt.getTime() + 7 * DAY_MS);
        endsAt = new Date(Math.max(floor.getTime(), Math.min(endsAt.getTime(), examEnd.getTime())));
      }
    }
    await d.store.addEntitlement({ userId: row.userId, kind: product.kind === "exam_pass" ? "exam_pass" : "pro", startsAt, endsAt, source: row.orderId });
  }
  await d.audit.record({
    actor: { userId: row.userId, role: "USER" },
    action: "billing.paid",
    target: `order:${row.orderId}`,
    after: { productId: row.productId, amountPaise: row.amountPaise, paymentId },
  });
  return true;
}

export async function verifyPayment(d: BillingDeps, userId: string, orderId: string, paymentId: string, signature: string) {
  const row = await d.store.byOrderId(orderId);
  if (!row || row.userId !== userId) throw new DomainError("ORDER_NOT_FOUND");
  if (!d.gateway.verifyPayment(orderId, paymentId, signature)) throw new DomainError("PAYMENT_SIGNATURE_INVALID");
  const fresh = await grant(d, row, paymentId, { via: "checkout", paymentId });
  return { status: fresh ? ("paid" as const) : ("already_paid" as const), subscription: await mySubscription(d, userId) };
}

interface RazorpayEvent {
  event?: string;
  payload?: {
    payment?: { entity?: { id?: string; order_id?: string; status?: string; amount?: number; currency?: string } };
    refund?: { entity?: { id?: string; payment_id?: string } };
  };
}

/** Razorpay webhook. The signature covers the exact raw body. Unknown orders and events are acknowledged and ignored. */
export async function handleWebhook(d: BillingDeps, rawBody: string, signature: string): Promise<{ ok: true }> {
  if (!d.gateway.verifyWebhook(rawBody, signature)) throw new DomainError("WEBHOOK_UNAUTHORIZED");
  let e: RazorpayEvent;
  try {
    e = JSON.parse(rawBody) as RazorpayEvent;
  } catch {
    return { ok: true };
  }
  const payment = e.payload?.payment?.entity;
  const orderId = payment?.order_id;
  if (!orderId) return { ok: true };
  const row = await d.store.byOrderId(orderId);
  if (!row) return { ok: true };
  if ((e.event === "payment.captured" || e.event === "order.paid") && payment?.id) {
    // Grant only for the full catalogue amount in INR. Anything else is audited and left for staff.
    const amountOk = payment.amount === undefined || payment.amount === row.amountPaise;
    const currencyOk = payment.currency === undefined || payment.currency === "INR";
    if (!amountOk || !currencyOk) {
      await d.audit.record({
        actor: { userId: null, role: "SYSTEM" },
        action: "billing.amount_mismatch",
        target: `order:${orderId}`,
        after: { paymentId: payment.id, amount: payment.amount ?? null, currency: payment.currency ?? null },
      });
      return { ok: true };
    }
    await grant(d, row, payment.id, { via: "webhook", event: e.event, paymentId: payment.id });
  } else if (e.event === "payment.failed" && row.status === "pending") {
    await d.store.markFailed(orderId, { event: e.event, paymentId: payment?.id ?? null });
  } else if (e.event === "refund.processed" || e.event === "refund.created") {
    if (await d.store.markRefunded(orderId, d.clock.now(), { event: e.event })) {
      const product = productOf(row.productId);
      if (product?.kind === "sparks") await d.sparks.reversePurchase(row.userId, product.sparks ?? 0, row.orderId);
      else await d.store.revokeBySource(row.orderId, d.clock.now());
      await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.refunded", target: `order:${orderId}` });
    }
  }
  return { ok: true };
}

export async function deskPayments(d: BillingDeps, f: { status: PurchaseStatus | null; limit: number }) {
  const now = d.clock.now();
  const [rows, totals] = await Promise.all([d.store.recent(f), d.store.totals(new Date(now.getTime() - DAY_MS))]);
  return { items: rows.map((r) => ({ ...view(r), userId: r.userId, email: r.email })), totals };
}
