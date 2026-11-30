import { DomainError } from "../../../shared/errors.js";
import { isRecurring, planPeriodOf, type ProductDef } from "../domain/catalogue.js";
import { entitlementOf, grant, isLiveKey, mySubscription, type BillingDeps, type PurchaseRow } from "./payments.js";

/**
 * Pro (and the track add-on) by UPI Autopay or card mandate: Razorpay Subscriptions (plan v2 §7). The webhook is the
 * source of truth. Every successful charge becomes a Purchase keyed `sub:<paymentId>` and goes through the same `grant`
 * as a one-time order, so a charge is granted, invoiced and refunded exactly once, however often Razorpay repeats it.
 * A charge adds the product's days of access on top of any paid time, like a prepaid purchase.
 */

/** Entitlement source and Purchase key of one subscription charge. */
export const SUB_SOURCE = "sub:";

export type SubStatus = "created" | "authenticated" | "active" | "pending" | "halted" | "cancelled" | "completed" | "expired" | "paused";
const SUB_STATUSES: readonly SubStatus[] = ["created", "authenticated", "active", "pending", "halted", "cancelled", "completed", "expired", "paused"];
const ENDED: readonly SubStatus[] = ["cancelled", "completed", "expired"];
/** A user may hold one of these per product kind at a time. */
const LIVE: readonly SubStatus[] = ["created", "authenticated", "active", "pending", "halted", "paused"];

export interface SubscriptionRow {
  id: string;
  userId: string;
  productId: string;
  razorpaySubscriptionId: string;
  status: SubStatus;
  amountPaise: number;
  currentPeriodEnd: Date | null;
  nextChargeAt: Date | null;
  cancelAtCycleEnd: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export type SubPatch = Partial<Pick<SubscriptionRow, "status" | "currentPeriodEnd" | "nextChargeAt" | "cancelAtCycleEnd">>;

export interface SubscriptionStore {
  setPlanId(productId: string, planId: string | null): Promise<void>;
  createSubscription(r: Omit<SubscriptionRow, "id" | "updatedAt">): Promise<SubscriptionRow>;
  subscription(id: string): Promise<SubscriptionRow | null>;
  byRazorpayId(razorpaySubscriptionId: string): Promise<SubscriptionRow | null>;
  subscriptionsOf(userId: string): Promise<SubscriptionRow[]>;
  updateSubscription(id: string, patch: SubPatch, at: Date): Promise<void>;
  /** Reconcile: not-ended subscriptions untouched since `before`, oldest first. */
  stale(before: Date, limit: number): Promise<SubscriptionRow[]>;
}

export interface GatewaySubscription {
  status: string;
  currentEnd: Date | null;
  chargeAt: Date | null;
}

/** Razorpay Plans and Subscriptions API, behind a port so tests never call the network. */
export interface SubscriptionGateway {
  createPlan(a: { period: "monthly" | "yearly"; interval: number; amountPaise: number; name: string; description: string }): Promise<{ id: string }>;
  createSubscription(a: { planId: string; totalCount: number; notes: Record<string, string>; notifyEmail: string }): Promise<{ id: string }>;
  fetchSubscription(id: string): Promise<GatewaySubscription>;
  cancelSubscription(id: string, atCycleEnd: boolean): Promise<GatewaySubscription>;
  /** HMAC-SHA256(paymentId + "|" + subscriptionId, key secret) === signature, in constant time. */
  verifySubscriptionPayment(subscriptionId: string, paymentId: string, signature: string): boolean;
  fetchPayment(paymentId: string): Promise<{ status: string; amountPaise: number; currency: string }>;
}

/** Five years of charges at most; the mandate ends there and the user subscribes again. */
const MAX_MONTHS = 60;
const SUB_RECONCILE_AFTER_MS = 6 * 3_600_000;

const statusOf = (s: string | undefined): SubStatus | null => (SUB_STATUSES.includes(s as SubStatus) ? (s as SubStatus) : null);
const fromUnix = (n: unknown): Date | null => (typeof n === "number" && n > 0 ? new Date(n * 1000) : null);

function need(d: BillingDeps): { subs: SubscriptionStore; gw: SubscriptionGateway } {
  if (!d.subs || !d.subGateway || !d.gateway.configured) throw new DomainError("PAYMENTS_NOT_SET_UP");
  return { subs: d.subs, gw: d.subGateway };
}

const SYSTEM = { userId: null, role: "SYSTEM" } as const;

/** The product's Razorpay plan, created on first use. Two racing first calls may make two plans; either one works. */
async function planIdOf(d: BillingDeps, p: ProductDef): Promise<string> {
  if (p.razorpayPlanId) return p.razorpayPlanId;
  const { subs, gw } = need(d);
  const period = planPeriodOf(p.days);
  if (!period) throw new DomainError("VALIDATION_FAILED", { field: "productId", reason: "unsupported period" });
  let plan: { id: string };
  try {
    plan = await gw.createPlan({ ...period, amountPaise: p.pricePaise, name: p.title, description: p.description.slice(0, 200) });
  } catch {
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  await subs.setPlanId(p.id, plan.id);
  d.catalogue.invalidate();
  await d.audit.record({ actor: SYSTEM, action: "billing.plan_created", target: `product:${p.id}`, after: { razorpayPlanId: plan.id, pricePaise: p.pricePaise } });
  return plan.id;
}

/** POST /v1/billing/subscriptions: a Razorpay subscription for a recurring product. Checkout then sets up the mandate. */
export async function createSubscription(d: BillingDeps, user: { userId: string; email: string | null; isGuest: boolean }, productId: string) {
  const { subs, gw } = need(d);
  if (!d.live && isLiveKey(d.gateway.keyId)) throw new DomainError("PAYMENTS_NOT_SET_UP");
  if ((await d.settings.int("billing.autopay_enabled", 1)) !== 1) throw new DomainError("PAYMENTS_NOT_SET_UP", { reason: "autopay_off" });
  if (user.isGuest || !user.email) throw new DomainError("GUEST_CANNOT_PAY");
  const product = (await d.catalogue.all()).find((p) => p.id === productId);
  if (!product?.active || !isRecurring(product.kind)) throw new DomainError("VALIDATION_FAILED", { field: "productId" });
  const period = planPeriodOf(product.days);
  if (!period) throw new DomainError("VALIDATION_FAILED", { field: "productId", reason: "unsupported period" });
  const all = await d.catalogue.all();
  const kindOf = (id: string) => all.find((p) => p.id === id)?.kind;
  // Stale "created" rows (checkout opened, never finished) do not block; anything that can still charge does.
  const now = d.clock.now();
  const blocking = (await subs.subscriptionsOf(user.userId)).some(
    (s) => LIVE.includes(s.status) && kindOf(s.productId) === product.kind && !(s.status === "created" && now.getTime() - s.createdAt.getTime() > 3_600_000),
  );
  if (blocking) throw new DomainError("SUBSCRIPTION_EXISTS");
  // The add-on extends Pro to more tracks; without Pro it would unlock nothing.
  if (product.kind === "track_addon" && (await entitlementOf(d, user.userId)) !== "pro") throw new DomainError("PRO_REQUIRED", { feature: "track_addon" });
  const planId = await planIdOf(d, product);
  let sub: { id: string };
  try {
    sub = await gw.createSubscription({
      planId,
      totalCount: Math.floor(MAX_MONTHS / period.months),
      notes: { userId: user.userId, productId: product.id },
      notifyEmail: user.email,
    });
  } catch {
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  const row = await subs.createSubscription({
    userId: user.userId,
    productId: product.id,
    razorpaySubscriptionId: sub.id,
    status: "created",
    amountPaise: product.pricePaise,
    currentPeriodEnd: null,
    nextChargeAt: null,
    cancelAtCycleEnd: false,
    createdAt: now,
  });
  await d.audit.record({ actor: { userId: user.userId, role: "USER" }, action: "billing.subscription_created", target: `subscription:${row.id}`, after: { productId: product.id, amountPaise: product.pricePaise } });
  return {
    id: row.id,
    subscriptionId: sub.id,
    productId: product.id,
    amountPaise: product.pricePaise,
    currency: "INR" as const,
    keyId: d.gateway.keyId,
    name: "HeyMey",
    description: product.title,
    prefillEmail: user.email,
    mandateTerms: mandateTerms(product),
  };
}

/** The e-mandate terms shown before checkout (RBI e-mandate rules: amount, frequency, how to stop, pre-debit notice). */
export function mandateTerms(p: Pick<ProductDef, "pricePaise" | "days">): string {
  const rupees = (p.pricePaise / 100).toFixed(2).replace(/\.00$/, "");
  const every = p.days === 365 ? "every year" : p.days === 90 ? "every 3 months" : "every month";
  return (
    `You authorise HeyMey Technologies to charge Rs ${rupees} (GST included) ${every} through UPI Autopay or your card until you stop it, ` +
    `for at most ${MAX_MONTHS / 12} years. Your bank or UPI app sends a pre-debit notice at least 24 hours before each charge. ` +
    `Stop auto-renew any time in Subscription; the time you have paid for stays.`
  );
}

/** Records a checkout result. The signature proves the payment belongs to this subscription; granting needs it captured. */
export async function verifySubscription(d: BillingDeps, userId: string, id: string, paymentId: string, signature: string) {
  const { subs, gw } = need(d);
  const sub = await subs.subscription(id);
  if (!sub || sub.userId !== userId) throw new DomainError("NOT_FOUND");
  if (!gw.verifySubscriptionPayment(sub.razorpaySubscriptionId, paymentId, signature)) throw new DomainError("PAYMENT_SIGNATURE_INVALID");
  let granted = false;
  try {
    const [payment, remote] = await Promise.all([gw.fetchPayment(paymentId), gw.fetchSubscription(sub.razorpaySubscriptionId)]);
    await sync(d, sub, remote);
    if (payment.status === "captured") await charge(d, sub, paymentId, payment.amountPaise, payment.currency, { via: "checkout", paymentId });
  } catch (e) {
    if (e instanceof DomainError) throw e;
    // The webhook settles it; the app shows "processing".
  }
  // Paid once the charge row is paid, whether this call or an earlier webhook granted it.
  if ((await d.store.byOrderId(`${SUB_SOURCE}${paymentId}`))?.status === "paid") granted = true;
  return { status: granted ? ("paid" as const) : ("processing" as const), subscription: await mySubscription(d, userId) };
}

/** One tap: no further charges. Paid time stays. Razorpay cancels at the end of the current cycle. */
export async function cancelSubscription(d: BillingDeps, userId: string, id: string) {
  const { subs, gw } = need(d);
  const sub = await subs.subscription(id);
  if (!sub || sub.userId !== userId) throw new DomainError("NOT_FOUND");
  if (!ENDED.includes(sub.status) && !sub.cancelAtCycleEnd) {
    // A mandate that never charged has no cycle to wait for, so it ends now.
    const atCycleEnd = sub.status === "active" || sub.status === "pending" || sub.status === "halted";
    let remote: GatewaySubscription;
    try {
      remote = await gw.cancelSubscription(sub.razorpaySubscriptionId, atCycleEnd);
    } catch {
      throw new DomainError("PAYMENT_GATEWAY_ERROR");
    }
    const status = statusOf(remote.status);
    await subs.updateSubscription(sub.id, { cancelAtCycleEnd: true, nextChargeAt: null, ...(status ? { status } : {}) }, d.clock.now());
    await d.audit.record({ actor: { userId, role: "USER" }, action: "billing.subscription_cancelled", target: `subscription:${sub.id}`, after: { atCycleEnd } });
  }
  return mySubscription(d, userId);
}

/** Account deletion: stop every mandate now so a deleted account is never charged again. Errors are audited. */
export async function cancelAllFor(d: BillingDeps, userId: string): Promise<number> {
  if (!d.subs || !d.subGateway) return 0;
  let n = 0;
  for (const s of await d.subs.subscriptionsOf(userId)) {
    if (ENDED.includes(s.status)) continue;
    try {
      await d.subGateway.cancelSubscription(s.razorpaySubscriptionId, false);
      await d.subs.updateSubscription(s.id, { status: "cancelled", cancelAtCycleEnd: true, nextChargeAt: null }, d.clock.now());
      n++;
    } catch {
      await d.audit.record({ actor: SYSTEM, action: "billing.subscription_cancel_failed", target: `subscription:${s.id}` });
    }
  }
  return n;
}

async function sync(d: BillingDeps, sub: SubscriptionRow, remote: GatewaySubscription): Promise<void> {
  if (!d.subs) return;
  const status = statusOf(remote.status);
  const patch: SubPatch = {};
  if (status && status !== sub.status) patch.status = status;
  if (remote.currentEnd) patch.currentPeriodEnd = remote.currentEnd;
  patch.nextChargeAt = status && ENDED.includes(status) ? null : sub.cancelAtCycleEnd ? null : remote.chargeAt;
  await d.subs.updateSubscription(sub.id, patch, d.clock.now());
}

/**
 * One charge of a subscription. Only the subscription's own amount in INR is granted; anything else is audited and left
 * for staff. The Purchase row is keyed by the payment, so a replay finds the same row and `grant` does nothing twice.
 */
async function charge(d: BillingDeps, sub: SubscriptionRow, paymentId: string, amount: number | undefined, currency: string | undefined, raw: unknown): Promise<boolean> {
  if (amount !== sub.amountPaise || currency !== "INR") {
    await d.audit.record({ actor: SYSTEM, action: "billing.amount_mismatch", target: `subscription:${sub.id}`, after: { paymentId, amount: amount ?? null, currency: currency ?? null } });
    return false;
  }
  const key = `${SUB_SOURCE}${paymentId}`;
  let row: PurchaseRow | null = await d.store.byOrderId(key);
  if (!row) {
    try {
      row = await d.store.createPending({ userId: sub.userId, productId: sub.productId, orderId: key, amountPaise: sub.amountPaise, at: d.clock.now() });
    } catch {
      row = await d.store.byOrderId(key); // a concurrent delivery made it first
    }
  }
  if (!row) return false;
  return grant(d, row, paymentId, raw);
}

interface SubEvent {
  event?: string;
  payload?: {
    subscription?: { entity?: { id?: string; status?: string; current_end?: number; charge_at?: number } };
    payment?: { entity?: { id?: string; amount?: number; currency?: string; status?: string } };
  };
}

/** subscription.* webhooks. Unknown subscriptions are acknowledged and ignored. */
export async function handleSubscriptionEvent(d: BillingDeps, e: SubEvent): Promise<void> {
  const entity = e.payload?.subscription?.entity;
  if (!d.subs || !entity?.id) return;
  const sub = await d.subs.byRazorpayId(entity.id);
  if (!sub) return;
  await sync(d, sub, { status: entity.status ?? sub.status, currentEnd: fromUnix(entity.current_end), chargeAt: fromUnix(entity.charge_at) });
  const payment = e.payload?.payment?.entity;
  if (e.event === "subscription.charged" && payment?.id) {
    await charge(d, sub, payment.id, payment.amount, payment.currency, { via: "webhook", event: e.event, paymentId: payment.id });
  }
}

/**
 * payment.captured for a subscription payment (it has no order of ours). Granted only when the subscription is ours;
 * subscription.charged for the same payment then finds the same row.
 */
export async function handleSubscriptionPayment(d: BillingDeps, p: { id: string; subscription_id?: string; amount?: number; currency?: string }): Promise<void> {
  if (!d.subs || !p.subscription_id) return;
  const sub = await d.subs.byRazorpayId(p.subscription_id);
  if (sub) await charge(d, sub, p.id, p.amount, p.currency, { via: "webhook", event: "payment.captured", paymentId: p.id });
}

/** Reconcile job: subscriptions with no news for 6 hours are read back from Razorpay. Charges come from webhooks. */
export async function reconcileSubscriptions(d: BillingDeps, opts: { limit: number; deadline: () => boolean }): Promise<{ synced: number; errors: number }> {
  const out = { synced: 0, errors: 0 };
  if (!d.subs || !d.subGateway || !d.gateway.configured) return out;
  const rows = await d.subs.stale(new Date(d.clock.now().getTime() - SUB_RECONCILE_AFTER_MS), opts.limit);
  for (const s of rows) {
    if (opts.deadline()) break;
    try {
      await sync(d, s, await d.subGateway.fetchSubscription(s.razorpaySubscriptionId));
      out.synced++;
    } catch {
      out.errors++;
    }
  }
  return out;
}

export function subscriptionView(s: SubscriptionRow, titles: Map<string, string>) {
  return {
    id: s.id,
    productId: s.productId,
    title: titles.get(s.productId) ?? s.productId,
    status: s.status,
    amountPaise: s.amountPaise,
    currentPeriodEnd: s.currentPeriodEnd ? s.currentPeriodEnd.toISOString() : null,
    nextChargeAt: s.nextChargeAt ? s.nextChargeAt.toISOString() : null,
    cancelAtCycleEnd: s.cancelAtCycleEnd,
    canCancel: !ENDED.includes(s.status) && !s.cancelAtCycleEnd,
  };
}
