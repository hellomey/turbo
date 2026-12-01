import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import { createFeedModule, type Person } from "@heymey/domain/modules/feed";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import type { UsersApi } from "@heymey/domain/modules/users";
import { ENV, EXAMS_API, FEED_API, MODERATION_API, PRISMA, SETTINGS, USERS_API } from "../../platform/tokens.js";
import type { ApiEnv } from "../../platform/env.js";
import { imageStorageFrom } from "../../platform/supabase-storage.js";
import type { SettingsPort } from "@heymey/domain/shared";
import { FeedController } from "./feed.controller.js";

/**
 * Feed (plan v2 Phase 2). People come from users (display name + avatar), the track from exams, safety from moderation.
 * Global: the stall checklist (expo) reads qualifying posts through FEED_API (D-2026-11-30-10).
 */
@Global()
@Module({
  controllers: [FeedController],
  providers: [
    {
      provide: FEED_API,
      inject: [PRISMA, MODERATION_API, USERS_API, EXAMS_API, SETTINGS, ENV],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi, exams: ExamsApi, settings: SettingsPort, env: ApiEnv) => {
        const person = (u: { id: string; nickname: string | null; avatarId: number | null; avatarSeed?: string | null; avatarStyle?: string | null }): Person => ({
          id: u.id,
          displayName: u.nickname?.trim() || "Learner",
          avatarId: u.avatarId,
          avatarSeed: u.avatarSeed ?? null,
          avatarStyle: u.avatarStyle ?? null,
        });
        return createFeedModule({
          prisma,
          moderation,
          settings,
          // Without SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY image posting is off and the app says so.
          images: imageStorageFrom(env),
          people: {
            people: async (ids) => {
              const out = new Map<string, Person>();
              const rows = await Promise.all(ids.map((id) => users.getById(id)));
              for (const u of rows) if (u && !u.deletedAt) out.set(u.id, person(u));
              return out;
            },
            search: async (q, limit) => (await users.searchByNickname(q, limit)).map(person),
            trackOf: async (userId) => (await exams.getMyExams(userId)).main?.code ?? null,
          },
        });
      },
    },
  ],
  exports: [FEED_API],
})
export class FeedHttpModule {}
