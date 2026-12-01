import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Previous year papers (BOLT-0136). */
export const PAPERS_SECRET_HEADER = "x-heymey-papers-secret";

export const PastPaper = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    title: z.string(),
    year: z.int().nullable(),
    kind: z.string(),
    language: z.string().nullable(),
    sourceUrl: z.string(),
    fileUrl: z.string(),
    bytes: z.int(),
    status: z.string(),
    fetchedAt: z.iso.datetime(),
  })
  .openapi("PastPaper");

export const PapersQuery = z.object({
  examCode: z.string().max(64).optional(),
  year: z.coerce.number().int().min(1990).max(2100).optional(),
});

export const PaperList = z.object({ items: z.array(PastPaper) }).openapi("PaperList");

export const DeskPapersQuery = z.object({ status: z.enum(["hidden", "published"]).optional() });

export const DeskPaperList = z
  .object({ items: z.array(PastPaper), counts: z.object({ published: z.int(), hidden: z.int() }) })
  .openapi("DeskPaperList");

export const PaperStatusBody = z.object({ status: z.enum(["hidden", "published"]) }).strict().openapi("PaperStatusBody");
export const PaperStatusResult = z.object({ id: z.uuid(), status: z.string() }).openapi("PaperStatusResult");

export const PaperIngestItem = z
  .object({
    examCode: z.string().min(1).max(64),
    title: z.string().min(1).max(300),
    year: z.int().min(1990).max(2100).nullable(),
    kind: z.enum(["question_paper", "answer_key", "final_key"]),
    language: z.enum(["en", "ta", "both"]).nullable(),
    sourceUrl: z.url().max(1000),
    sourcePage: z.url().max(1000),
    fileUrl: z.url().max(1000),
    bytes: z.int().min(1).max(200_000_000),
    sha256: z.string().regex(/^[a-f0-9]{64}$/),
  })
  .strict()
  .openapi("PaperIngestItem");

export const PaperIngestBody = z.object({ items: z.array(PaperIngestItem).min(1).max(200) }).strict().openapi("PaperIngestBody");

export const PaperIngestResult = z
  .object({ created: z.int(), updated: z.int(), unchanged: z.int(), refused: z.array(z.string()) })
  .openapi("PaperIngestResult");

export const KnownPapers = z.object({ urls: z.array(z.string()) }).openapi("KnownPapers");

export const PapersRunResult = z
  .object({ started: z.boolean(), message: z.string() })
  .openapi("PapersRunResult");

export const PapersServiceStatus = z
  .object({ configured: z.boolean(), reachable: z.boolean(), service: z.unknown().nullable() })
  .openapi("PapersServiceStatus");

/** One official notice found on an exam body's website (r21 bolt C). It becomes a pending item in Desk Exam changes. */
export const PaperNoticeItem = z
  .object({
    kind: z.enum(["notification", "exam_date", "syllabus"]),
    /** The exam the service believes this is about, or null. Desk confirms it before anything is published. */
    examCode: z.string().min(1).max(64).nullable(),
    title: z.string().min(1).max(300),
    /** The official page the notice was listed on. */
    sourcePage: z.url().max(1000),
    /** The official PDF, when the notice links one. */
    pdfUrl: z.url().max(1000).nullable(),
    /** Dates (YYYY-MM-DD) read from the listing row, oldest first. Desk checks them against the PDF. */
    dates: z.array(z.string().regex(/^\d{4}-\d{2}-\d{2}$/)).max(10),
  })
  .strict()
  .openapi("PaperNoticeItem");

export const PaperNoticeIngestBody = z.object({ items: z.array(PaperNoticeItem).min(1).max(200) }).strict().openapi("PaperNoticeIngestBody");

export const PaperNoticeIngestResult = z
  .object({ created: z.int(), duplicates: z.int(), refused: z.array(z.string()) })
  .openapi("PaperNoticeIngestResult");
