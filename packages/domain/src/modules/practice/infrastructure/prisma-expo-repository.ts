import { Prisma, type PrismaClient } from "@heymey/db";
import type { ExpoChallengeRecord, ExpoRepository, RedeemOutcome, RedeemTxHook } from "../application/expo-service.js";
import type { ExpoAttempt, StickerReason } from "../domain/expo.js";

const ATTEMPT = { id: true, userId: true, score: true, questionIds: true, leftApp: true, screenCaptures: true, submittedAt: true } as const;
function attempt(c: {
  id: string;
  score: number | null;
  questionIds: string[];
  leftApp: number | null;
  screenCaptures: number | null;
  submittedAt: Date | null;
}): ExpoAttempt {
  return {
    id: c.id,
    score: c.score ?? 0,
    total: c.questionIds.length,
    leftApp: c.leftApp,
    screenCaptures: c.screenCaptures,
    submittedAt: c.submittedAt ?? new Date(0),
  };
}

/** `ExpoChallenge` + `StickerCode` (owned by practice, BOLT-0112). */
export class PrismaExpoRepository implements ExpoRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async createChallenge(c: Omit<ExpoChallengeRecord, "id" | "submittedAt">): Promise<string> {
    const row = await this.prisma.expoChallenge.create({ data: c, select: { id: true } });
    return row.id;
  }

  getChallenge(id: string): Promise<ExpoChallengeRecord | null> {
    return this.prisma.expoChallenge.findUnique({
      where: { id },
      select: { id: true, userId: true, questionIds: true, createdAt: true, expiresAt: true, submittedAt: true },
    });
  }

  async markSubmitted(id: string, at: Date, score: number, leftApp: number, screenCaptures: number): Promise<boolean> {
    const r = await this.prisma.expoChallenge.updateMany({
      where: { id, submittedAt: null },
      data: { submittedAt: at, score, leftApp, screenCaptures },
    });
    return r.count === 1;
  }

  async attemptsOf(userId: string): Promise<ExpoAttempt[]> {
    const rows = await this.prisma.expoChallenge.findMany({ where: { userId, submittedAt: { not: null } }, select: ATTEMPT });
    return rows.map(attempt);
  }

  codeOwner(code: string): Promise<{ userId: string; code: string; redeemedAt: Date | null } | null> {
    return this.prisma.stickerCode.findUnique({ where: { code }, select: { userId: true, code: true, redeemedAt: true } });
  }

  stickerCodeOf(userId: string): Promise<{ code: string; redeemedAt: Date | null } | null> {
    return this.prisma.stickerCode.findUnique({ where: { userId }, select: { code: true, redeemedAt: true } });
  }

  async insertStickerCode(userId: string, code: string, reason: StickerReason, at: Date): Promise<"ok" | "user_has_code" | "code_taken"> {
    try {
      await this.prisma.stickerCode.create({ data: { userId, code, reason, createdAt: at } });
      return "ok";
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === "P2002") {
        const taken = await this.prisma.stickerCode.findUnique({ where: { userId }, select: { userId: true } });
        return taken ? "user_has_code" : "code_taken";
      }
      throw e;
    }
  }

  redeem(code: string, by: string, at: Date, inTx?: RedeemTxHook): Promise<RedeemOutcome> {
    return this.prisma.$transaction(async (tx) => {
      const r = await tx.stickerCode.updateMany({ where: { code, redeemedAt: null }, data: { redeemedAt: at, redeemedBy: by } });
      if (r.count === 0) {
        const exists = await tx.stickerCode.findUnique({ where: { code }, select: { code: true } });
        return { kind: exists ? "already" : "not_found" } as const;
      }
      if (inTx) await inTx(tx);
      return { kind: "ok", redeemedAt: at } as const;
    });
  }

  async stallCounts() {
    const [started, submitted, issued, redeemed, recent] = await Promise.all([
      this.prisma.expoChallenge.count(),
      this.prisma.expoChallenge.findMany({ where: { submittedAt: { not: null } }, select: ATTEMPT }),
      this.prisma.stickerCode.count(),
      this.prisma.stickerCode.count({ where: { redeemedAt: { not: null } } }),
      this.prisma.stickerCode.findMany({
        where: { redeemedAt: { not: null } },
        orderBy: { redeemedAt: "desc" },
        take: 20,
        select: { code: true, redeemedAt: true },
      }),
    ]);
    return {
      started,
      submitted: submitted.map((c) => ({ ...attempt(c), userId: c.userId })),
      issued,
      redeemed,
      recent: recent.flatMap((r) => (r.redeemedAt ? [{ code: r.code, redeemedAt: r.redeemedAt }] : [])),
    };
  }
}

