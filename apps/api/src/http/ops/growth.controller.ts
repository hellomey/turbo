import { Controller, Get, Inject, Req } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { proPurchasesPerDay } from "@heymey/domain/modules/billing";
import { mockActiveDays } from "@heymey/domain/modules/exam-hall";
import { feedActivityPerDay } from "@heymey/domain/modules/feed";
import { focusActiveDays, focusMinutesPerDay } from "@heymey/domain/modules/focus";
import { composeGrowth, growthWindow } from "@heymey/domain/modules/liveops";
import { studyLogActiveDays } from "@heymey/domain/modules/plan";
import { practiceActiveDays } from "@heymey/domain/modules/practice";
import { signupsPerDay } from "@heymey/domain/modules/users";
import { DomainError } from "@heymey/domain/shared";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { PRISMA } from "../../platform/tokens.js";

/**
 * Desk Growth (plan v2 Phase 4). OPS or ADMIN. Each module counts its own tables; liveops lines the counts up by IST
 * day. Only per-day totals leave the server: no names, no ids.
 */
@Controller()
export class GrowthController {
  constructor(@Inject(PRISMA) private readonly prisma: PrismaClient) {}

  @Get("v1/desk/growth")
  async growth(@Req() req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("OPS") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    const now = new Date();
    const { since, days } = growthWindow(now, 30);
    const p = this.prisma;
    const [signups, feed, focusMinutes, proPurchases, practice, studyLog, focus, mocks] = await Promise.all([
      signupsPerDay(p, since),
      feedActivityPerDay(p, since),
      focusMinutesPerDay(p, since),
      proPurchasesPerDay(p, since),
      practiceActiveDays(p, since),
      studyLogActiveDays(p, since),
      focusActiveDays(p, since),
      mockActiveDays(p, since),
    ]);
    const g = composeGrowth(days, {
      signups,
      posts: feed.posts,
      comments: feed.comments,
      focusMinutes,
      proPurchases,
      active: [practice, studyLog, focus, mocks],
    });
    return { ...g, generatedAt: now.toISOString() };
  }
}
