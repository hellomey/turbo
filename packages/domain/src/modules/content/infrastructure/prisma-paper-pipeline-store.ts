import { Prisma, type PrismaClient } from "@heymey/db";
import type { DraftReviewRow, PipelineStore, RankFilter, SourceRow } from "../application/paper-pipeline.js";

/** The pipeline tables belong to services/papers (sql 36) and are not Prisma models, so they are read with raw SQL. */
export class PrismaPaperPipelineStore implements PipelineStore {
  constructor(private readonly prisma: PrismaClient) {}

  async enabledHosts() {
    const rows = await this.prisma.$queryRaw<{ h: string }[]>`SELECT unnest("hosts") AS h FROM "PaperSource" WHERE "enabled"`;
    return rows.map((r) => r.h);
  }

  async sources(): Promise<SourceRow[]> {
    const rows = await this.prisma.$queryRaw<
      (Omit<SourceRow, "candidates" | "files" | "drafts"> & { candidates: bigint; files: bigint; drafts: bigint })[]
    >`
      SELECT s."id", s."body", s."hosts", s."enabled", s."crawlEveryHours", s."lastCrawlAt", s."nextCrawlAt", s."lastStatus", s."lastError",
             s."robotsStatus",
             (SELECT count(*) FROM "PaperCandidate" c WHERE c."sourceId" = s."id") AS candidates,
             (SELECT count(*) FROM "PaperFile" f WHERE f."sourceId" = s."id") AS files,
             (SELECT count(*) FROM "PaperDraftMeta" m JOIN "PaperFile" f ON f."id" = m."fileId" WHERE f."sourceId" = s."id") AS drafts
      FROM "PaperSource" s ORDER BY s."id"`;
    return rows.map((r) => ({ ...r, robotsStatus: r.robotsStatus ?? {}, candidates: Number(r.candidates), files: Number(r.files), drafts: Number(r.drafts) }));
  }

  async setSourceEnabled(id: string, enabled: boolean) {
    return (await this.prisma.$executeRaw`UPDATE "PaperSource" SET "enabled" = ${enabled} WHERE "id" = ${id}`) > 0;
  }

  async enqueueCrawl(sourceId: string, dedupeKey: string) {
    const n = await this.prisma.$executeRaw`
      INSERT INTO "PaperJob" ("kind", "sourceId", "ref", "payload", "priority", "dedupeKey")
      VALUES ('crawl', ${sourceId}, ${sourceId}, '{}'::jsonb, 2, ${dedupeKey})
      ON CONFLICT ("dedupeKey") DO NOTHING`;
    return n > 0;
  }

  async reviewFor(draftIds: string[]) {
    const out = new Map<string, DraftReviewRow>();
    if (draftIds.length === 0) return out;
    const rows = await this.prisma.$queryRaw<
      {
        draftId: string; confidence: number; needsReview: boolean; ocr: boolean; flags: string[]; duplicateOfId: string | null; duplicateScore: number | null;
        topicId: string | null; topicName: string | null; mapConfidence: number | null; mapMethod: string | null;
        altScript: string; altStem: string; altOptions: Record<string, string>;
        fileId: string | null; fStatus: string | null; hasTextLayer: boolean | null; parseConfidence: number | null; questionCount: number | null; expectedCount: number | null; fFlags: string[] | null;
      }[]
    >`
      SELECT m."draftId"::text AS "draftId", m."confidence", m."needsReview", m."ocr", m."flags", m."duplicateOfId"::text AS "duplicateOfId", m."duplicateScore",
             m."topicId"::text AS "topicId", t."name" AS "topicName", m."mapConfidence", m."mapMethod", m."altScript", m."altStem", m."altOptions",
             f."id"::text AS "fileId", f."status" AS "fStatus", f."hasTextLayer", f."parseConfidence", f."questionCount", f."expectedCount", f."flags" AS "fFlags"
      FROM "PaperDraftMeta" m
      LEFT JOIN "PaperFile" f ON f."id" = m."fileId"
      LEFT JOIN "Topic" t ON t."id" = m."topicId"
      WHERE m."draftId"::text IN (${Prisma.join(draftIds)})`;
    for (const r of rows) {
      out.set(r.draftId, {
        confidence: r.confidence, needsReview: r.needsReview, ocr: r.ocr, flags: r.flags ?? [],
        duplicateOfId: r.duplicateOfId, duplicateScore: r.duplicateScore,
        topic: r.topicId ? { id: r.topicId, name: r.topicName ?? "", confidence: r.mapConfidence, method: r.mapMethod } : null,
        altScript: r.altScript, altStem: r.altStem, altOptions: r.altOptions ?? {},
        file: r.fileId
          ? { id: r.fileId, status: r.fStatus ?? "downloaded", hasTextLayer: r.hasTextLayer, parseConfidence: r.parseConfidence, questionCount: r.questionCount ?? 0, expectedCount: r.expectedCount ?? 0, flags: r.fFlags ?? [] }
          : null,
      });
    }
    return out;
  }

  async rankedDrafts(f: RankFilter, offset: number, limit: number) {
    const where = Prisma.sql`d."status" = ${f.status}
      ${f.examCode ? Prisma.sql`AND d."examCode" = ${f.examCode}` : Prisma.empty}
      ${f.maxConfidence !== undefined ? Prisma.sql`AND m."confidence" <= ${f.maxConfidence}` : Prisma.empty}
      ${f.duplicatesOnly ? Prisma.sql`AND m."duplicateOfId" IS NOT NULL` : Prisma.empty}`;
    const order = f.sort === "confidence_desc" ? Prisma.sql`m."confidence" DESC, d."id"` : Prisma.sql`m."confidence" ASC, d."id"`;
    const [rows, total] = await Promise.all([
      this.prisma.$queryRaw<{ id: string }[]>`
        SELECT d."id"::text AS id FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
        WHERE ${where} ORDER BY ${order} LIMIT ${limit} OFFSET ${offset}`,
      this.prisma.$queryRaw<{ n: bigint }[]>`
        SELECT count(*) AS n FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE ${where}`,
    ]);
    return { ids: rows.map((r) => r.id), total: Number(total[0]?.n ?? 0) };
  }

  async confirmTopic(draftId: string, topicId: string | null) {
    const n =
      topicId === null
        ? await this.prisma.$executeRaw`UPDATE "PaperDraftMeta" SET "topicId" = NULL, "mapConfidence" = NULL, "mapMethod" = 'reviewer', "updatedAt" = now() WHERE "draftId"::text = ${draftId}`
        : await this.prisma.$executeRaw`UPDATE "PaperDraftMeta" SET "topicId" = ${topicId}::uuid, "mapConfidence" = 1, "mapMethod" = 'reviewer', "updatedAt" = now() WHERE "draftId"::text = ${draftId}`;
    return n > 0;
  }
}
