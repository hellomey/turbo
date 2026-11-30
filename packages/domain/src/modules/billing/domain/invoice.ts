import { createHmac, timingSafeEqual } from "node:crypto";

/** GST on digital education services is 18%, and every HeyMey price already includes it. */
export const GST_RATE_PCT = 18;
export const DEFAULT_SAC = "999293";
const IST_MS = 5.5 * 60 * 60 * 1000;

/** Financial year label for a moment in time. India's year starts on 1 April (IST). "2026-27" for 30 Nov 2026. */
export function financialYear(at: Date): string {
  const ist = new Date(at.getTime() + IST_MS);
  const y = ist.getUTCFullYear();
  const start = ist.getUTCMonth() >= 3 ? y : y - 1;
  return `${start}-${String((start + 1) % 100).padStart(2, "0")}`;
}

export const invoiceNumber = (fy: string, seq: number) => `HM/${fy}/${String(seq).padStart(6, "0")}`;
export const creditNoteNumber = (fy: string, seq: number) => `HM/CN/${fy}/${String(seq).padStart(6, "0")}`;

export interface GstSplit {
  taxablePaise: number;
  cgstPaise: number;
  sgstPaise: number;
  igstPaise: number;
}

const norm = (s: string | null | undefined) => (s ?? "").trim().toLowerCase();

/**
 * Splits a GST-inclusive total (integer paise). Taxable = total / 1.18 rounded to the paisa; tax is the rest, so the parts
 * always add up to the total. Same state as the seller: half CGST, half SGST. Any other case (or an unknown state): IGST.
 */
export function splitGst(totalPaise: number, sellerState: string, buyerState: string | null): GstSplit {
  const taxablePaise = Math.round((totalPaise * 100) / (100 + GST_RATE_PCT));
  const tax = totalPaise - taxablePaise;
  const intra = norm(sellerState) !== "" && norm(sellerState) === norm(buyerState);
  if (!intra) return { taxablePaise, cgstPaise: 0, sgstPaise: 0, igstPaise: tax };
  const cgstPaise = Math.floor(tax / 2);
  return { taxablePaise, cgstPaise, sgstPaise: tax - cgstPaise, igstPaise: 0 };
}

export interface InvoiceRecord extends GstSplit {
  id: string;
  purchaseId: string;
  userId: string;
  fy: string;
  seq: number;
  number: string;
  issuedAt: Date;
  sellerName: string;
  sellerGstin: string;
  sellerAddress: string;
  sellerState: string;
  buyerName: string | null;
  buyerEmail: string | null;
  buyerState: string | null;
  title: string;
  sac: string;
  gstRatePct: number;
  totalPaise: number;
  paymentRef: string | null;
}

export interface CreditNoteRecord extends GstSplit {
  id: string;
  invoiceId: string;
  fy: string;
  seq: number;
  number: string;
  issuedAt: Date;
  totalPaise: number;
}

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
const rupees = (paise: number) => `Rs ${(paise / 100).toLocaleString("en-IN", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
const date = (d: Date) => new Date(d.getTime() + IST_MS).toISOString().slice(0, 10);

/** A plain, printable page. Every dynamic value is escaped; there is no script and no outside resource. */
export function renderInvoiceHtml(inv: InvoiceRecord, cn: CreditNoteRecord | null): string {
  const row = (label: string, paise: number, show = true) => (show ? `<tr><td>${label}</td><td class="r">${rupees(paise)}</td></tr>` : "");
  const half = inv.gstRatePct / 2;
  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="robots" content="noindex,nofollow"><title>Invoice ${esc(inv.number)}</title>
<style>body{font:16px/1.5 system-ui,sans-serif;max-width:640px;margin:24px auto;padding:0 16px;color:#111}table{width:100%;border-collapse:collapse;margin:12px 0}td,th{border:1px solid #111;padding:6px 8px;text-align:left}.r{text-align:right}h1{font-size:22px;margin:0}@media print{body{margin:0}}</style></head>
<body>
<h1>Tax invoice</h1>
<p>Invoice no: <b>${esc(inv.number)}</b><br>Date: ${date(inv.issuedAt)}</p>
<p><b>${esc(inv.sellerName || "HeyMey Technologies")}</b><br>${esc(inv.sellerAddress || "[address pending]")}<br>State: ${esc(inv.sellerState || "[state pending]")}<br>GSTIN: ${esc(inv.sellerGstin || "[GSTIN pending]")}</p>
<p>Billed to: ${esc(inv.buyerName || inv.buyerEmail || "HeyMey learner")}${inv.buyerEmail && inv.buyerName ? `<br>${esc(inv.buyerEmail)}` : ""}<br>Place of supply: ${esc(inv.buyerState || "Not given")}</p>
<table><tr><th>Item</th><th>SAC</th><th class="r">Amount</th></tr>
<tr><td>${esc(inv.title)}</td><td>${esc(inv.sac)}</td><td class="r">${rupees(inv.taxablePaise)}</td></tr></table>
<table>
${row("Taxable value", inv.taxablePaise)}
${row(`CGST ${half}%`, inv.cgstPaise, inv.igstPaise === 0)}
${row(`SGST ${half}%`, inv.sgstPaise, inv.igstPaise === 0)}
${row(`IGST ${inv.gstRatePct}%`, inv.igstPaise, inv.igstPaise > 0)}
<tr><td><b>Total (GST included)</b></td><td class="r"><b>${rupees(inv.totalPaise)}</b></td></tr></table>
${inv.paymentRef ? `<p>Payment reference: ${esc(inv.paymentRef)}</p>` : ""}
${cn ? `<p><b>Refunded.</b> Credit note ${esc(cn.number)} dated ${date(cn.issuedAt)} reverses this invoice in full (${rupees(cn.totalPaise)}).</p>` : ""}
<p>This is a computer-generated invoice.</p>
</body></html>`;
}

/** Short-lived link token: base64url(`invoiceId.userId.expiresAtMs`) + "." + HMAC-SHA256. */
export function signInvoiceToken(secret: string, invoiceId: string, userId: string, expiresAtMs: number): string {
  const body = Buffer.from(`${invoiceId}.${userId}.${expiresAtMs}`).toString("base64url");
  const sig = createHmac("sha256", secret).update(body).digest("base64url");
  return `${body}.${sig}`;
}

export function verifyInvoiceToken(secret: string, token: string, nowMs: number): { invoiceId: string; userId: string } | null {
  const [body, sig, extra] = token.split(".");
  if (!body || !sig || extra !== undefined) return null;
  const want = createHmac("sha256", secret).update(body).digest("base64url");
  const a = Buffer.from(sig);
  const b = Buffer.from(want);
  if (a.length !== b.length || !timingSafeEqual(a, b)) return null;
  const [invoiceId, userId, exp] = Buffer.from(body, "base64url").toString("utf8").split(".");
  if (!invoiceId || !userId || !exp || Number(exp) < nowMs) return null;
  return { invoiceId, userId };
}
