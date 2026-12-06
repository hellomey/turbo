import type { PrismaClient } from "@heymey/db";

/** How long a handled event id is remembered. Razorpay retries a failed delivery for about a day. */
export const WEBHOOK_EVENT_TTL_DAYS = 30;

/**
 * A provider's event id as a safe table key, or null when the header is missing or odd. Razorpay ids are short and
 * plain; anything else is ignored, so the event is simply handled without the replay check (the payment and
 * subscription handlers repeat safely).
 */
export function normaliseEventId(raw: string | undefined): string | null {
  return raw && /^[A-Za-z0-9_-]{1,64}$/.test(raw) ? raw : null;
}

/**
 * Webhook events already handled, keyed by (source, event id). The unique key is the guard: a second `record` of the
 * same id inserts nothing and answers false. Callers write a row only after the signature was verified and the event
 * was processed, so a forged request cannot use up a real event id. Rows are removed by the `cleanup` job.
 */
export class PgWebhookEventStore {
  constructor(private readonly prisma: PrismaClient) {}

  async seen(source: string, eventId: string): Promise<boolean> {
    const rows = await this.prisma.$queryRaw<{ one: number }[]>`
      SELECT 1 AS one FROM "WebhookEvent" WHERE "source" = ${source} AND "eventId" = ${eventId}`;
    return rows.length > 0;
  }

  /** True for the first caller, false when the id was already recorded. */
  async record(source: string, eventId: string): Promise<boolean> {
    const rows = await this.prisma.$queryRaw<{ eventId: string }[]>`
      INSERT INTO "WebhookEvent" ("source", "eventId", "receivedAt", "expiresAt")
      VALUES (${source}, ${eventId}, now(), now() + (${WEBHOOK_EVENT_TTL_DAYS} * interval '1 day'))
      ON CONFLICT ("source", "eventId") DO NOTHING
      RETURNING "eventId"`;
    return rows.length > 0;
  }
}

/** Part of the `cleanup` job: deletes expired event ids, at most `limit` per call. */
export async function purgeExpiredWebhookEvents(prisma: PrismaClient, limit: number): Promise<number> {
  return prisma.$executeRaw`DELETE FROM "WebhookEvent" WHERE ctid IN (SELECT ctid FROM "WebhookEvent" WHERE "expiresAt" < now() LIMIT ${limit})`;
}
