import type { PrismaClient } from "@heymey/db";
import type { AiDoubtCounter } from "../application/limits-service.js";

/** One row per (user, IST day) in "AiDoubtDay" (SQL 054). The cap check and the increment are one statement. */
export class PrismaAiDoubtCounter implements AiDoubtCounter {
  constructor(private readonly prisma: PrismaClient) {}

  async used(userId: string, istDay: string): Promise<number> {
    const rows = await this.prisma.$queryRaw<{ used: number }[]>`SELECT "used" FROM "AiDoubtDay" WHERE "userId" = ${userId}::uuid AND "istDay" = ${istDay}`;
    return rows[0]?.used ?? 0;
  }

  async tryTake(userId: string, istDay: string, limit: number): Promise<number | null> {
    if (limit <= 0) return null;
    const rows = await this.prisma.$queryRaw<{ used: number }[]>`
      INSERT INTO "AiDoubtDay" ("userId", "istDay", "used") VALUES (${userId}::uuid, ${istDay}, 1)
      ON CONFLICT ("userId", "istDay") DO UPDATE SET "used" = "AiDoubtDay"."used" + 1 WHERE "AiDoubtDay"."used" < ${limit}
      RETURNING "used"`;
    return rows[0]?.used ?? null;
  }
}
