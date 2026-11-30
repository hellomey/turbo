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
import type { Clock } from "../../shared/index.js";
import { createSparksWallet, PrismaSparksStore } from "../economy/index.js";
import * as payments from "./application/payments.js";
import type { BillingDeps, BillingStore, PaymentGateway, PurchaseStatus } from "./application/payments.js";
import { PrismaBillingStore } from "./infrastructure/prisma-billing-store.js";
import { RazorpayGateway } from "./infrastructure/razorpay-gateway.js";

export type { BillingStore, EntitlementRow, PaymentGateway, PurchaseRow, PurchaseStatus } from "./application/payments.js";
export { CATALOGUE, productOf, type ProductDef, type ProductId } from "./domain/catalogue.js";
export { RazorpayGateway } from "./infrastructure/razorpay-gateway.js";

export interface BillingApi extends EntitlementReader {
  products(): ReturnType<typeof payments.listProducts>;
  createOrder(user: { userId: string; email: string | null; isGuest: boolean }, productId: string): ReturnType<typeof payments.createOrder>;
  verify(userId: string, orderId: string, paymentId: string, signature: string): ReturnType<typeof payments.verifyPayment>;
  webhook(rawBody: string, signature: string): Promise<{ ok: true }>;
  subscription(userId: string): ReturnType<typeof payments.mySubscription>;
  isPro(userId: string): Promise<boolean>;
  desk(f: { status: PurchaseStatus | null; limit: number }): ReturnType<typeof payments.deskPayments>;
}

export function createBilling(
  deps: ({ prisma: PrismaClient } | { store: BillingStore; sparks: BillingDeps["sparks"] }) & {
    gateway: PaymentGateway;
    audit: BillingDeps["audit"];
    clock: Clock;
    live: boolean;
    examDateOf?: (userId: string) => Promise<Date | null>;
  },
): BillingApi {
  const d: BillingDeps = {
    store: "prisma" in deps ? new PrismaBillingStore(deps.prisma) : deps.store,
    sparks: "prisma" in deps ? createSparksWallet(new PrismaSparksStore(deps.prisma)) : deps.sparks,
    gateway: deps.gateway,
    audit: deps.audit,
    clock: deps.clock,
    live: deps.live,
    examDateOf: deps.examDateOf ?? (async () => null),
  };
  return {
    products: () => payments.listProducts(d),
    createOrder: (user, productId) => payments.createOrder(d, user, productId),
    verify: (userId, orderId, paymentId, signature) => payments.verifyPayment(d, userId, orderId, paymentId, signature),
    webhook: (raw, sig) => payments.handleWebhook(d, raw, sig),
    subscription: (userId) => payments.mySubscription(d, userId),
    entitlementOf: (userId) => payments.entitlementOf(d, userId),
    isPro: async (userId) => (await payments.entitlementOf(d, userId)) === "pro",
    desk: (f) => payments.deskPayments(d, f),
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
