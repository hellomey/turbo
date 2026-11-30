/**
 * Public API of the `billing` module. Store receipts, server notifications, entitlements, refunds, gifts, Razorpay.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
export const BillingModule = { name: "billing" } as const;

// ---- BOLT-0010 (practice): Phase 2 entitlement stub (everyone Free). Additive.
import type { EntitlementReader } from "./application/entitlements.js";
export type { Entitlement, EntitlementReader } from "./application/entitlements.js";
export { createEntitlementStub } from "./application/entitlements.js";

// ---- Plan v2 Phase 1: Razorpay payments, real entitlements, Desk Finance.
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type Actor, type Clock, type SettingsPort } from "../../shared/index.js";
import { createSparksWallet, PrismaSparksStore } from "../economy/index.js";
import * as payments from "./application/payments.js";
import type { BillingDeps, BillingStore, PaymentGateway, PurchaseStatus } from "./application/payments.js";
import type { ProductDef, ProductPatch } from "./domain/catalogue.js";
import * as invoices from "./application/invoices.js";
import type { InvoiceStore } from "./application/invoices.js";
import { PrismaInvoiceStore } from "./infrastructure/prisma-invoice-store.js";
import { PrismaBillingStore } from "./infrastructure/prisma-billing-store.js";
import { RazorpayGateway } from "./infrastructure/razorpay-gateway.js";

export type { ReconcileResult } from "./application/payments.js";
export type { BillingStore, EntitlementRow, PaymentGateway, PurchaseRow, PurchaseStatus } from "./application/payments.js";
export { CATALOGUE, GST_NOTE, PRICE_MAX_PAISE, PRICE_MIN_PAISE, type ProductDef, type ProductId, type ProductKind, type ProductPatch } from "./domain/catalogue.js";
export type { InvoiceStore } from "./application/invoices.js";
export * from "./domain/invoice.js";
export { RazorpayGateway } from "./infrastructure/razorpay-gateway.js";

const CATALOGUE_CACHE_MS = 60_000;

export interface BillingApi extends EntitlementReader {
  products(): ReturnType<typeof payments.listProducts>;
  deskProducts(): ReturnType<typeof payments.deskProducts>;
  updateProduct(actor: Actor, id: string, patch: ProductPatch): ReturnType<typeof payments.updateProduct>;
  createOrder(user: { userId: string; email: string | null; isGuest: boolean }, productId: string): ReturnType<typeof payments.createOrder>;
  verify(userId: string, orderId: string, paymentId: string, signature: string): ReturnType<typeof payments.verifyPayment>;
  webhook(rawBody: string, signature: string): Promise<{ ok: true }>;
  subscription(userId: string): ReturnType<typeof payments.mySubscription>;
  isPro(userId: string): Promise<boolean>;
  /** Institute seat: Pro until `endsAt`, source `seat:<seatId>`. Idempotent. Called by institutions only. */
  grantSeat(g: { userId: string; seatId: string; endsAt: Date }): Promise<void>;
  /** Ends the Pro of `seat:<seatId>`. Idempotent. */
  revokeSeat(seatId: string): Promise<void>;
  desk(f: { status: PurchaseStatus | null; limit: number }): ReturnType<typeof payments.deskPayments>;
  /** GST invoices (read side). Issuing happens inside the paid and refund paths. */
  myInvoices(userId: string): ReturnType<typeof invoices.listMyInvoices>;
  myInvoice(userId: string, id: string): ReturnType<typeof invoices.getMyInvoice>;
  /** Short-lived signed path to the printable page; the caller prefixes its API base URL. */
  invoiceLink(userId: string, id: string): ReturnType<typeof invoices.invoiceLink>;
  /** The printable page for a link token (no bearer token; the signature is the credential). */
  invoiceDocument(token: string): Promise<string>;
  /** Job `payments-reconcile`: settle purchases stuck pending by asking Razorpay (see payments.reconcilePending). */
  reconcile(opts: { olderThanMs: number; limit: number; deadline: () => boolean }): Promise<payments.ReconcileResult>;
}

export function createBilling(
  deps: ({ prisma: PrismaClient } | { store: BillingStore; sparks: BillingDeps["sparks"] }) & {
    gateway: PaymentGateway;
    audit: BillingDeps["audit"];
    clock: Clock;
    live: boolean;
    examDateOf?: (userId: string) => Promise<Date | null>;
    settings?: SettingsPort;
    /** Memory mode only; Prisma mode builds its own invoice store. */
    invoiceStore?: InvoiceStore;
    /** Secret for invoice links (INVOICE_LINK_SECRET). Without it, links are refused. */
    invoiceLinkSecret?: string;
    buyerStateOf?: (userId: string) => Promise<string | null>;
  },
): BillingApi {
  const store = "prisma" in deps ? new PrismaBillingStore(deps.prisma) : deps.store;
  // One read per instance per minute; a Desk edit on this instance drops it at once, other instances within a minute.
  let cache: { at: number; rows: ProductDef[] } | null = null;
  const catalogue: BillingDeps["catalogue"] = {
    all: async () => {
      const now = deps.clock.now().getTime();
      if (!cache || now - cache.at >= CATALOGUE_CACHE_MS) cache = { at: now, rows: await store.products() };
      return cache.rows;
    },
    invalidate: () => void (cache = null),
  };
  const invoiceStore = "prisma" in deps ? new PrismaInvoiceStore(deps.prisma) : deps.invoiceStore;
  const invoicing: invoices.InvoiceDeps | undefined = invoiceStore
    ? { invoices: invoiceStore, settings: deps.settings ?? codeDefaults, clock: deps.clock, linkSecret: deps.invoiceLinkSecret, buyerStateOf: deps.buyerStateOf }
    : undefined;
  const need = () => {
    if (!invoicing) throw new Error("invoices are not configured");
    return invoicing;
  };
  const d: BillingDeps = {
    invoicing,
    store,
    catalogue,
    settings: deps.settings ?? codeDefaults,
    sparks: "prisma" in deps ? createSparksWallet(new PrismaSparksStore(deps.prisma)) : deps.sparks,
    gateway: deps.gateway,
    audit: deps.audit,
    clock: deps.clock,
    live: deps.live,
    examDateOf: deps.examDateOf ?? (async () => null),
  };
  return {
    products: () => payments.listProducts(d),
    deskProducts: () => payments.deskProducts(d),
    updateProduct: (actor, id, patch) => payments.updateProduct(d, actor, id, patch),
    createOrder: (user, productId) => payments.createOrder(d, user, productId),
    verify: (userId, orderId, paymentId, signature) => payments.verifyPayment(d, userId, orderId, paymentId, signature),
    webhook: (raw, sig) => payments.handleWebhook(d, raw, sig),
    subscription: (userId) => payments.mySubscription(d, userId),
    entitlementOf: (userId) => payments.entitlementOf(d, userId),
    isPro: async (userId) => (await payments.entitlementOf(d, userId)) === "pro",
    grantSeat: (g) => payments.grantSeat(d, g),
    revokeSeat: (seatId) => payments.revokeSeat(d, seatId),
    desk: (f) => payments.deskPayments(d, f),
    myInvoices: (u) => invoices.listMyInvoices(need(), u),
    myInvoice: (u, id) => invoices.getMyInvoice(need(), u, id),
    invoiceLink: (u, id) => invoices.invoiceLink(need(), u, id),
    invoiceDocument: (t) => invoices.renderByToken(need(), t),
    reconcile: (o) => payments.reconcilePending(d, o),
  };
}

/** Razorpay keys from the environment. Accepts the founder's names (RAZORPAY_API_KEY / RAZORPAY_SECRET) too. */
export function razorpayFromEnv(env: Record<string, string | undefined>): RazorpayGateway {
  return new RazorpayGateway({
    keyId: env.RAZORPAY_KEY_ID ?? env.RAZORPAY_API_KEY,
    keySecret: env.RAZORPAY_KEY_SECRET ?? env.RAZORPAY_SECRET,
    webhookSecret: env.RAZORPAY_WEBHOOK_SECRET,
  });
}
export * from "./infrastructure/growth-reads.js";
