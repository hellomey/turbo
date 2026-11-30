import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import { createReferralsModule } from "@heymey/domain/modules/referrals";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock } from "@heymey/domain/shared";
import { CLOCK, ECONOMY_API, PRISMA, REFERRALS_API, USERS_API } from "../../platform/tokens.js";
import { ReferralsController } from "./referrals.controller.js";

/** Invite friends (plan v2 Phase 4). Accounts come from users; study days and Points (only) from economy. */
@Module({
  controllers: [ReferralsController],
  providers: [
    {
      provide: REFERRALS_API,
      inject: [PRISMA, CLOCK, USERS_API, ECONOMY_API],
      useFactory: (prisma: PrismaClient, clock: Clock, users: UsersApi, economy: EconomyProgressionApi) =>
        createReferralsModule({
          prisma,
          clock,
          people: {
            account: async (id) => {
              const u = await users.getById(id);
              return u && !u.deletedAt ? { isGuest: u.isGuest, createdAt: u.createdAt } : null;
            },
          },
          activity: { studyDays: (id) => economy.studyDays(id) },
          rewards: {
            awardPoints: (a) => economy.awardReferralPoints(a),
            awardTrophy: async (id) => void (await economy.awardTrophy(id, "first_referral")),
          },
        }),
    },
  ],
})
export class ReferralsHttpModule {}
