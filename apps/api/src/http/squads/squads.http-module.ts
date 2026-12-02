import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createCalendarFeedModule, createDistractingAppsModule, createFocusModule, createRoomsModule } from "@heymey/domain/modules/focus";
import type { ExamAlertsApi } from "@heymey/domain/modules/exams";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import { createBadges, type NotificationsApi } from "@heymey/domain/modules/notifications";
import type { Clock } from "@heymey/domain/shared";
import { createSquadsModule, type SquadsApi } from "@heymey/domain/modules/squads";
import type { UsersApi } from "@heymey/domain/modules/users";
import { AUDIT_API, BADGES_API, CALENDAR_FEED_API, CLOCK, DISTRACTING_APPS_API, EXAM_ALERTS_API, FOCUS_API, MODERATION_API, NOTIFICATIONS_API, PRISMA, ROOMS_API, SQUADS_API, USERS_API } from "../../platform/tokens.js";
import { BadgesController } from "./badges.controller.js";
import { RankingsController } from "./rankings.controller.js";
import { FocusAppsController } from "./focus-apps.controller.js";
import { RoomsController } from "./rooms.controller.js";
import { SquadsController } from "./squads.controller.js";

const displayNames = (users: UsersApi) => async (ids: string[]) => {
  const out = new Map<string, string>();
  const rows = await Promise.all(ids.map((id) => users.getById(id)));
  ids.forEach((id, i) => {
    const u = rows[i];
    if (u && !u.deletedAt) out.set(id, u.nickname?.trim() || "Aspirant");
  });
  return out;
};

/**
 * Squads (BOLT-0133), Study Timer (BOLT-0134), Rankings (Phase 4), and cam study rooms and the calendar feed
 * (ADR 0016). Squads and rooms file reports and check limits through moderation; rooms ask squads who is a member.
 */
@Module({
  controllers: [SquadsController, RankingsController, RoomsController, FocusAppsController, BadgesController],
  providers: [
    {
      provide: SQUADS_API,
      inject: [PRISMA, MODERATION_API, USERS_API],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi) =>
        createSquadsModule({ prisma, moderation, names: { displayNames: displayNames(users) } }),
    },
    { provide: FOCUS_API, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createFocusModule({ prisma }) },
    {
      provide: ROOMS_API,
      inject: [PRISMA, MODERATION_API, USERS_API, SQUADS_API],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi, squads: SquadsApi) =>
        createRoomsModule({
          prisma,
          moderation,
          names: { displayNames: displayNames(users) },
          squads: { mySquadIds: async (u) => (await squads.mine(u)).map((s) => s.id) },
        }),
    },
    {
      // App shell badges (release 2.1): Exam Alerts from exams, chats and nudges from squads, "seen" marks in notifications.
      provide: BADGES_API,
      inject: [PRISMA, CLOCK, EXAM_ALERTS_API, SQUADS_API, NOTIFICATIONS_API],
      useFactory: (prisma: PrismaClient, clock: Clock, alerts: ExamAlertsApi, squads: SquadsApi, notifications: NotificationsApi) =>
        createBadges({
          prisma,
          clock,
          recentAlerts: async (userId, limit) =>
            (await alerts.myAlerts(userId, { limit })).items.map((a) => ({ publishedAt: new Date(a.publishedAt) })),
          chatsUnread: async (userId) => (await squads.chats(userId)).totalUnread,
          notificationsUnseen: async (userId) => (await squads.myNudges(userId)).length + (await notifications.unreadNotices(userId)),
        }),
    },
    { provide: CALENDAR_FEED_API, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createCalendarFeedModule({ prisma }) },
    {
      provide: DISTRACTING_APPS_API,
      inject: [PRISMA, AUDIT_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi) => createDistractingAppsModule({ prisma, audit }),
    },
  ],
})
export class SquadsHttpModule {}
