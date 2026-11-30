import { Body, Controller, Get, Headers, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { CreateOrderBody, DeskPaymentsQuery, RAZORPAY_SIGNATURE_HEADER, VerifyPaymentBody, z } from "@heymey/contracts";
import type { BillingApi } from "@heymey/domain/modules/billing";
import type { UsersApi } from "@heymey/domain/modules/users";
import { DomainError } from "@heymey/domain/shared";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { BILLING_API, USERS_API } from "../../platform/tokens.js";

const OrderId = z.string().min(4).max(64).regex(/^[A-Za-z0-9_]+$/);

/**
 * Payments with Razorpay (plan v2 Phase 1). The amount always comes from the server catalogue; entitlements change
 * only after a verified signature (checkout) or a signed webhook. Razorpay's key secret never leaves the server.
 */
@Controller()
export class BillingController {
  constructor(
    @Inject(BILLING_API) private readonly billing: BillingApi,
    @Inject(USERS_API) private readonly users: UsersApi,
  ) {}

  @Get("v1/billing/products")
  products() {
    return this.billing.products();
  }

  @Post("v1/billing/orders")
  @HttpCode(200)
  async order(@Req() req: HmRequest, @Body() body: unknown) {
    const { userId } = requireAuth(req);
    const me = await this.users.getMe(userId);
    return this.billing.createOrder({ userId, email: me.email, isGuest: me.isGuest }, parse(CreateOrderBody, body).productId);
  }

  @Post("v1/billing/orders/:orderId/verify")
  @HttpCode(200)
  verify(@Req() req: HmRequest, @Param("orderId") orderId: string, @Body() body: unknown) {
    const { userId } = requireAuth(req);
    const b = parse(VerifyPaymentBody, body);
    return this.billing.verify(userId, parse(OrderId, orderId), b.paymentId, b.signature);
  }

  @Post("v1/webhooks/razorpay")
  @HttpCode(200)
  webhook(@Req() req: HmRequest & { rawBody?: Buffer }, @Headers(RAZORPAY_SIGNATURE_HEADER) signature: string | undefined) {
    if (!signature || !req.rawBody) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    return this.billing.webhook(req.rawBody.toString("utf8"), signature);
  }

  @Get("v1/me/subscription")
  subscription(@Req() req: HmRequest) {
    return this.billing.subscription(requireAuth(req).userId);
  }

  @Get("v1/desk/payments")
  desk(@Req() req: HmRequest, @Query() query: unknown) {
    const auth = requireAuth(req);
    if (!["FINANCE", "ADMIN"].some((r) => auth.roles.includes(r as never))) throw new DomainError("FORBIDDEN");
    const q = parse(DeskPaymentsQuery, query);
    return this.billing.desk({ status: q.status ?? null, limit: q.limit });
  }
}
