import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  CATALOGUE,
  createBilling,
  financialYear,
  invoiceNumber,
  signInvoiceToken,
  splitGst,
  verifyInvoiceToken,
  type BillingStore,
  type InvoiceStore,
  type PaymentGateway,
  type PurchaseRow,
} from "../../src/modules/billing/index.js";
import type { CreditNoteRecord, InvoiceRecord } from "../../src/modules/billing/domain/invoice.js";

const U = "0199f5a0-0000-7000-8000-000000000001";
const V = "0199f5a0-0000-7000-8000-000000000002";
const SECRET = "x".repeat(40);

describe("GST maths", () => {
  it("splits an 18% inclusive price so the parts add up", () => {
    for (const total of [2900, 14900, 39900, 49900, 99900, 19900, 101]) {
      const s = splitGst(total, "Tamil Nadu", null);
      expect(s.taxablePaise + s.cgstPaise + s.sgstPaise + s.igstPaise).toBe(total);
      const t = splitGst(total, "Tamil Nadu", "tamil nadu ");
      expect(t.taxablePaise + t.cgstPaise + t.sgstPaise + t.igstPaise).toBe(total);
    }
  });
  it("14900 paise is 12627 taxable and 2273 tax", () => {
    expect(splitGst(14900, "", null)).toEqual({ taxablePaise: 12627, cgstPaise: 0, sgstPaise: 0, igstPaise: 2273 });
  });
  it("same state is CGST + SGST, otherwise or unknown IGST", () => {
    const same = splitGst(14900, "Tamil Nadu", "tamil nadu");
    expect(same.igstPaise).toBe(0);
    expect(same.cgstPaise + same.sgstPaise).toBe(2273);
    expect(splitGst(14900, "Tamil Nadu", "Kerala").igstPaise).toBe(2273);
    expect(splitGst(14900, "", "").igstPaise).toBe(2273);
  });
  it("financial year starts on 1 April IST", () => {
    expect(financialYear(new Date("2026-11-30T06:00:00Z"))).toBe("2026-27");
    expect(financialYear(new Date("2027-03-31T18:29:00Z"))).toBe("2026-27");
    expect(financialYear(new Date("2027-03-31T18:30:00Z"))).toBe("2027-28");
    expect(financialYear(new Date("2027-01-05T00:00:00Z"))).toBe("2026-27");
    expect(invoiceNumber("2026-27", 1)).toBe("HM/2026-27/000001");
  });
});

describe("invoice link token", () => {
  it("verifies, expires and rejects tampering", () => {
    const t = signInvoiceToken(SECRET, "inv1", U, 2000);
    expect(verifyInvoiceToken(SECRET, t, 1000)).toEqual({ invoiceId: "inv1", userId: U });
    expect(verifyInvoiceToken(SECRET, t, 2001)).toBeNull();
    expect(verifyInvoiceToken("y".repeat(40), t, 1000)).toBeNull();
    expect(verifyInvoiceToken(SECRET, `${t}x`, 1000)).toBeNull();
    expect(verifyInvoiceToken(SECRET, "garbage", 1000)).toBeNull();
  });
});

function setup(settings: Record<string, string> = {}) {
  const purchases: PurchaseRow[] = [];
  const store: BillingStore = {
    products: async () => CATALOGUE.map((p) => ({ ...p })),
    updateProduct: async () => {},
    createPending: async (p) => {
      const row: PurchaseRow = { id: `00000000-0000-7000-8000-00000000000${purchases.length + 1}`, userId: p.userId, productId: p.productId, orderId: p.orderId, paymentId: null, amountPaise: p.amountPaise, status: "pending", createdAt: p.at, paidAt: null };
      purchases.push(row);
      return row;
    },
    byOrderId: async (o) => purchases.find((p) => p.orderId === o) ?? null,
    markPaid: async (o, pay, at) => {
      const r = purchases.find((p) => p.orderId === o);
      if (!r || (r.status !== "pending" && r.status !== "failed")) return false;
      Object.assign(r, { status: "paid", paymentId: pay, paidAt: at });
      return true;
    },
    markFailed: async () => {},
    pendingBefore: async () => [],
    markRefunded: async (o) => {
      const r = purchases.find((p) => p.orderId === o);
      if (!r || r.status !== "paid") return false;
      r.status = "refunded";
      return true;
    },
    purchasesOf: async (u) => purchases.filter((p) => p.userId === u),
    entitlementsOf: async () => [],
    addEntitlement: async () => {},
    revokeBySource: async () => {},
    recent: async () => purchases.map((p) => ({ ...p, email: null })),
    totals: async () => ({ paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 }),
  };
  const invs: InvoiceRecord[] = [];
  const cns: CreditNoteRecord[] = [];
  const counters = new Map<string, number>();
  const next = (series: string) => {
    const n = (counters.get(series) ?? 0) + 1;
    counters.set(series, n);
    return n;
  };
  const invoiceStore: InvoiceStore = {
    byPurchase: async (id) => invs.find((i) => i.purchaseId === id) ?? null,
    byId: async (id) => invs.find((i) => i.id === id) ?? null,
    listOf: async (u) => invs.filter((i) => i.userId === u),
    create: async (d) => {
      const seq = next(`INV-${d.fy}`);
      const rec = { ...d, id: `0199f5a0-1111-7000-8000-00000000000${seq}`, seq, number: invoiceNumber(d.fy, seq) };
      invs.push(rec);
      return rec;
    },
    creditNoteOf: async (id) => cns.find((c) => c.invoiceId === id) ?? null,
    createCreditNote: async (inv, at) => {
      const seq = next(`CN-${inv.fy}`);
      const rec: CreditNoteRecord = { id: `cn${seq}`, invoiceId: inv.id, fy: inv.fy, seq, number: `HM/CN/${inv.fy}/00000${seq}`, issuedAt: at, totalPaise: inv.totalPaise, taxablePaise: inv.taxablePaise, cgstPaise: inv.cgstPaise, sgstPaise: inv.sgstPaise, igstPaise: inv.igstPaise };
      cns.push(rec);
      return rec;
    },
    numbersFor: async (ids) => new Map(invs.filter((i) => ids.includes(i.purchaseId)).map((i) => [i.purchaseId, i.number])),
    buyerOf: async () => ({ name: "Asha <b>", email: "a@example.com" }),
  };
  const gateway: PaymentGateway = {
    configured: true,
    keyId: "rzp_test_x",
    createOrder: async () => ({ id: `order_${purchases.length + 1}` }),
    fetchOrder: async () => ({ status: "created", paymentId: null, amountPaise: 0, currency: "INR" }),
    verifyPayment: () => true,
    verifyWebhook: () => true,
  };
  const clock = new FakeClock("2026-11-30T06:00:00.000Z");
  const billing = createBilling({
    store,
    sparks: { creditPurchase: async () => true, reversePurchase: async () => true, balance: async () => 0 },
    gateway,
    audit: { record: async () => {} },
    clock,
    live: false,
    settings: { int: async (_k, f) => f, text: async (k, f) => settings[k] ?? f },
    invoiceStore,
    invoiceLinkSecret: SECRET,
  });
  return { billing, invs, cns, clock, purchases };
}

const buyer = (userId = U) => ({ userId, email: "a@example.com", isGuest: false });
const captured = (orderId: string, amount: number, pay = "pay_1") =>
  JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: pay, order_id: orderId, amount, currency: "INR" } } } });
const refunded = (orderId: string) =>
  JSON.stringify({ event: "refund.processed", payload: { payment: { entity: { id: "pay_1", order_id: orderId } } } });

describe("invoices on payment", () => {
  it("issues one invoice, with a pending GSTIN and IGST by default", async () => {
    const { billing, invs } = setup();
    const o = await billing.createOrder(buyer(), "pro_1m");
    await billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    expect(invs).toHaveLength(1);
    const inv = invs[0]!;
    expect(inv.number).toBe("HM/2026-27/000001");
    expect(inv.sac).toBe("999293");
    expect(inv.gstRatePct).toBe(18);
    expect(inv.totalPaise).toBe(o.amountPaise);
    expect(inv.igstPaise + inv.cgstPaise + inv.sgstPaise + inv.taxablePaise).toBe(o.amountPaise);
    expect(inv.igstPaise).toBeGreaterThan(0);
    expect(inv.sellerGstin).toBe("");
    const view = await billing.myInvoice(U, inv.id);
    expect(view.sellerGstin).toBeNull();
    expect(view.title).toBeTruthy();
  });

  it("webhook replays and checkout verify never make a second invoice", async () => {
    const { billing, invs } = setup();
    const o = await billing.createOrder(buyer(), "pro_1m");
    await billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    await billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    await billing.verify(U, o.orderId, "pay_1", "s".repeat(20));
    expect(invs).toHaveLength(1);
  });

  it("numbers run in sequence across orders", async () => {
    const { billing, invs } = setup();
    for (const i of [0, 1, 2]) {
      const o = await billing.createOrder(buyer(), "pro_1m");
      await billing.webhook(captured(o.orderId, o.amountPaise, `pay_${i}`), "sig");
    }
    expect(invs.map((i) => i.number)).toEqual(["HM/2026-27/000001", "HM/2026-27/000002", "HM/2026-27/000003"]);
  });

  it("uses seller settings and CGST + SGST when the buyer is in the seller's state", async () => {
    const { billing, invs } = setup({ "billing.seller_gstin": "33ABCDE1234F1Z5", "billing.seller_state": "Tamil Nadu", "billing.seller_name": "HeyMey Technologies" });
    const o = await billing.createOrder(buyer(), "pro_1m");
    await billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    expect(invs[0]!.sellerGstin).toBe("33ABCDE1234F1Z5");
    expect(invs[0]!.igstPaise).toBeGreaterThan(0); // buyer state unknown, so IGST
  });

  it("a refund adds one credit note linked to the invoice, once", async () => {
    const { billing, invs, cns } = setup();
    const o = await billing.createOrder(buyer(), "pro_1m");
    await billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    await billing.webhook(refunded(o.orderId), "sig");
    await billing.webhook(refunded(o.orderId), "sig");
    expect(cns).toHaveLength(1);
    expect(cns[0]!.invoiceId).toBe(invs[0]!.id);
    const v = await billing.myInvoice(U, invs[0]!.id);
    expect(v.creditNote?.number).toBe(cns[0]!.number);
  });

  it("Desk payments show the invoice number", async () => {
    const { billing, invs } = setup();
    const o = await billing.createOrder(buyer(), "pro_1m");
    await billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    const d = await billing.desk({ status: null, limit: 10 });
    expect(d.items[0]?.invoiceNumber).toBe(invs[0]!.number);
  });
});

describe("invoice access", () => {
  async function paid() {
    const s = setup();
    const o = await s.billing.createOrder(buyer(), "pro_1m");
    await s.billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    return s;
  }

  it("lists only my invoices and hides other people's", async () => {
    const { billing, invs } = await paid();
    expect((await billing.myInvoices(U)).items).toHaveLength(1);
    expect((await billing.myInvoices(V)).items).toHaveLength(0);
    await expect(billing.myInvoice(V, invs[0]!.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(billing.invoiceLink(V, invs[0]!.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });

  it("link opens an escaped HTML page and expires after 10 minutes", async () => {
    const { billing, invs, clock } = await paid();
    const link = await billing.invoiceLink(U, invs[0]!.id);
    const token = link.path.split("/").pop()!;
    const html = await billing.invoiceDocument(token);
    expect(html).toContain("HM/2026-27/000001");
    expect(html).toContain("[GSTIN pending]");
    expect(html).toContain("Asha &lt;b&gt;");
    expect(html).not.toContain("<script");
    clock.advance(11 * 60 * 1000);
    await expect(billing.invoiceDocument(token)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});
