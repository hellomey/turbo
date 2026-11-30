import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createFocusModule } from "@heymey/domain/modules/focus";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import { createSquadsModule } from "@heymey/domain/modules/squads";
import type { UsersApi } from "@heymey/domain/modules/users";
import { FOCUS_API, MODERATION_API, PRISMA, SQUADS_API, USERS_API } from "../../platform/tokens.js";
import { RankingsController } from "./rankings.controller.js";
import { SquadsController } from "./squads.controller.js";

/**
 * Squads (BOLT-0133), Study Timer (BOLT-0134) and Rankings (Phase 4). Squads file reports and check limits through
 * moderation.
 */
@Module({
  controllers: [SquadsController, RankingsController],
  providers: [
    {
      provide: SQUADS_API,
      inject: [PRISMA, MODERATION_API, USERS_API],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi) =>
        createSquadsModule({
          prisma,
          moderation,
          names: {
            displayNames: async (ids) => {
              const out = new Map<string, string>();
              for (const id of ids) {
                const u = await users.getById(id);
                if (u && !u.deletedAt) out.set(id, u.nickname?.trim() || "Aspirant");
              }
              return out;
            },
          },
        }),
    },
    { provide: FOCUS_API, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createFocusModule({ prisma }) },
  ],
})
export class SquadsHttpModule {}
