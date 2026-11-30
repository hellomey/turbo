import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createBilling, razorpayFromEnv, type BillingApi } from "@heymey/domain/modules/billing";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { AUDIT_API, BILLING_API, CLOCK, ENV, PRISMA, SETTINGS } from "../../platform/tokens.js";
import { BillingController } from "./billing.controller.js";

/** HTTP adapter for `billing` (plan v2 Phase 1). BILLING_API is global: practice, content and readiness read Pro from it. */
@Global()
@Module({
  controllers: [BillingController],
  providers: [
    {
      provide: BILLING_API,
      inject: [PRISMA, AUDIT_API, CLOCK, ENV, SETTINGS],
      useFactory: (prisma: PrismaClient, audit: AuditApi, clock: Clock, env: ApiEnv, settings: SettingsPort): BillingApi =>
        createBilling({
          prisma,
          gateway: razorpayFromEnv(env as unknown as Record<string, string | undefined>),
          audit,
          clock,
          live: env.BILLING_LIVE === "true",
          settings,
          invoiceLinkSecret: env.INVOICE_LINK_SECRET,
        }),
    },
  ],
  exports: [BILLING_API],
})
export class BillingHttpModule {}
