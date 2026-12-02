import type { PrismaClient } from "@heymey/db";
import type { SparksStore } from "./sparks.js";

export class PrismaSparksStore implements SparksStore {
  constructor(private readonly prisma: PrismaClient) {}

  async append(a: { userId: string; delta: number; source: "purchase" | "spend" | "reversal"; reference: string; key: string }) {
    const r = await this.prisma.sparksLedger.createMany({
      data: [{ userId: a.userId, delta: a.delta, source: a.source, reference: a.reference, idempotencyKey: a.key }],
      skipDuplicates: true,
    });
    return r.count > 0;
  }

  async balance(userId: string) {
    const r = await this.prisma.sparksLedger.aggregate({ where: { userId }, _sum: { delta: true } });
    return r._sum.delta ?? 0;
  }

  async spentSince(userId: string, since: Date) {
    return (await this.prisma.sparksLedger.count({ where: { userId, source: "spend", createdAt: { gte: since } } })) > 0;
  }
}
