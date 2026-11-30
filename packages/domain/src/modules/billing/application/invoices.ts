import { DomainError } from "../../../shared/errors.js";
import type { Clock, SettingsPort } from "../../../shared/index.js";
import {
  DEFAULT_SAC,
  GST_RATE_PCT,
  financialYear,
  renderInvoiceHtml,
  signInvoiceToken,
  splitGst,
  verifyInvoiceToken,
  type CreditNoteRecord,
  type InvoiceRecord,
} from "../domain/invoice.js";

export type InvoiceDraft = Omit<InvoiceRecord, "id" | "seq" | "number">;

export interface InvoiceStore {
  byPurchase(purchaseId: string): Promise<InvoiceRecord | null>;
  byId(id: string): Promise<InvoiceRecord | null>;
  listOf(userId: string, limit: number): Promise<InvoiceRecord[]>;
  /**
   * Takes the next number of the invoice series for `draft.fy` and writes the row in ONE transaction, so a failed write
   * hands no number out and a number is never reused. If the purchase already has an invoice, returns that one.
   */
  create(draft: InvoiceDraft): Promise<InvoiceRecord>;
  creditNoteOf(invoiceId: string): Promise<CreditNoteRecord | null>;
  /** Same rules as `create`, for the credit note series; one per invoice. */
  createCreditNote(invoice: InvoiceRecord, at: Date): Promise<CreditNoteRecord>;
  /** Invoice numbers by purchase id, for Desk Finance. */
  numbersFor(purchaseIds: string[]): Promise<Map<string, string>>;
  buyerOf(userId: string): Promise<{ name: string | null; email: string | null }>;
}

export interface InvoiceDeps {
  invoices: InvoiceStore;
  settings: SettingsPort;
  clock: Clock;
  /** Secret for short-lived invoice links. Without it links are refused. */
  linkSecret: string | undefined;
  /** The buyer's GST state, when the app knows it. Optional; unknown means IGST. */
  buyerStateOf?: (userId: string) => Promise<string | null>;
}

export const LINK_TTL_MS = 10 * 60 * 1000;

export interface PaidPurchase {
  id: string;
  userId: string;
  title: string;
  totalPaise: number;
  paymentRef: string | null;
  /** Overrides the account name on the invoice, e.g. the institution for a seat plan. */
  buyerName?: string;
}

/** Issues the invoice for a paid purchase. Safe to call again: the second call returns the first invoice. */
export async function issueInvoice(d: InvoiceDeps, p: PaidPurchase): Promise<InvoiceRecord> {
  const existing = await d.invoices.byPurchase(p.id);
  if (existing) return existing;
  const [sellerName, sellerGstin, sellerAddress, sellerState, sac, buyer, buyerState] = await Promise.all([
    d.settings.text("billing.seller_name", ""),
    d.settings.text("billing.seller_gstin", ""),
    d.settings.text("billing.seller_address", ""),
    d.settings.text("billing.seller_state", ""),
    d.settings.text("billing.sac_code", DEFAULT_SAC),
    d.invoices.buyerOf(p.userId),
    d.buyerStateOf ? d.buyerStateOf(p.userId) : Promise.resolve(null),
  ]);
  const now = d.clock.now();
  return d.invoices.create({
    purchaseId: p.id,
    userId: p.userId,
    fy: financialYear(now),
    issuedAt: now,
    sellerName,
    sellerGstin,
    sellerAddress,
    sellerState,
    buyerName: p.buyerName ?? buyer.name,
    buyerEmail: buyer.email,
    buyerState,
    title: p.title,
    sac,
    gstRatePct: GST_RATE_PCT,
    totalPaise: p.totalPaise,
    paymentRef: p.paymentRef,
    ...splitGst(p.totalPaise, sellerState, buyerState),
  });
}

/** A refunded purchase gets a credit note against its invoice (the invoice is issued first if it was missing). One per invoice. */
export async function issueCreditNote(d: InvoiceDeps, p: PaidPurchase): Promise<CreditNoteRecord> {
  const inv = await issueInvoice(d, p);
  return (await d.invoices.creditNoteOf(inv.id)) ?? d.invoices.createCreditNote(inv, d.clock.now());
}

export function invoiceView(inv: InvoiceRecord, cn: CreditNoteRecord | null) {
  return {
    id: inv.id,
    purchaseId: inv.purchaseId,
    number: inv.number,
    issuedAt: inv.issuedAt.toISOString(),
    title: inv.title,
    sac: inv.sac,
    gstRatePct: inv.gstRatePct,
    totalPaise: inv.totalPaise,
    taxablePaise: inv.taxablePaise,
    cgstPaise: inv.cgstPaise,
    sgstPaise: inv.sgstPaise,
    igstPaise: inv.igstPaise,
    sellerName: inv.sellerName || "HeyMey Technologies",
    sellerGstin: inv.sellerGstin || null,
    sellerAddress: inv.sellerAddress || null,
    buyerState: inv.buyerState,
    paymentRef: inv.paymentRef,
    creditNote: cn ? { number: cn.number, issuedAt: cn.issuedAt.toISOString() } : null,
  };
}

export async function listMyInvoices(d: InvoiceDeps, userId: string) {
  const rows = await d.invoices.listOf(userId, 100);
  const items = await Promise.all(rows.map(async (r) => invoiceView(r, await d.invoices.creditNoteOf(r.id))));
  return { items };
}

async function owned(d: InvoiceDeps, userId: string, id: string): Promise<InvoiceRecord> {
  const inv = await d.invoices.byId(id);
  // Not found and not yours look the same, so ids cannot be probed.
  if (!inv || inv.userId !== userId) throw new DomainError("NOT_FOUND");
  return inv;
}

export async function getMyInvoice(d: InvoiceDeps, userId: string, id: string) {
  const inv = await owned(d, userId, id);
  return invoiceView(inv, await d.invoices.creditNoteOf(inv.id));
}

/** A signed, 10 minute link to the printable page, so the phone's browser can open it without a bearer token. */
export async function invoiceLink(d: InvoiceDeps, userId: string, id: string) {
  if (!d.linkSecret) throw new DomainError("PAYMENTS_NOT_SET_UP");
  const inv = await owned(d, userId, id);
  const expiresAt = d.clock.now().getTime() + LINK_TTL_MS;
  const token = signInvoiceToken(d.linkSecret, inv.id, userId, expiresAt);
  return { path: `/v1/invoices/doc/${token}`, expiresAt: new Date(expiresAt).toISOString() };
}

/** The page behind a link token. Checks signature, expiry and that the invoice still belongs to the signed user. */
export async function renderByToken(d: InvoiceDeps, token: string): Promise<string> {
  if (!d.linkSecret) throw new DomainError("NOT_FOUND");
  const t = verifyInvoiceToken(d.linkSecret, token, d.clock.now().getTime());
  if (!t) throw new DomainError("NOT_FOUND");
  const inv = await owned(d, t.userId, t.invoiceId);
  return renderInvoiceHtml(inv, await d.invoices.creditNoteOf(inv.id));
}
