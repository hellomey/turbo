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
    /** Who checked the file before it went live (Desk only; null on learner lists). */
    reviewedAt: z.iso.datetime().nullish(),
  })
  .openapi("PastPaper");

export const PapersQuery = z.object({
  examCode: z.string().max(64).optional(),
  year: z.coerce.number().int().min(1990).max(2100).optional(),
});

export const PaperList = z.object({ items: z.array(PastPaper) }).openapi("PaperList");

export const DeskPapersQuery = z.object({
  status: z.enum(["hidden", "published"]).optional(),
  examCode: z.string().max(64).optional(),
  year: z.coerce.number().int().min(1990).max(2100).optional(),
  kind: z.enum(["question_paper", "answer_key", "final_key"]).optional(),
  q: z.string().max(100).optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(25),
});

export const DeskPaperList = z
  .object({
    items: z.array(PastPaper),
    /** Papers matching the filters, before paging. */
    total: z.int(),
    counts: z.object({ published: z.int(), hidden: z.int() }),
    /** Every track and year that has papers, so the filters never offer an empty choice. */
    facets: z.object({
      examCodes: z.array(z.object({ code: z.string(), count: z.int() })),
      years: z.array(z.int()),
    }),
  })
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

// ---------------------------------------------------------------- questions read from official papers (r21 bolt D)

const CloudinaryPicture = z
  .url()
  .max(1000)
  .refine((u) => /^https:\/\/res\.cloudinary\.com\//.test(u), "pictures must be on Cloudinary");
const PaperOption = z.object({ id: z.enum(["A", "B", "C", "D"]), text: z.string().max(1000) });

export const PaperQuestionIngestItem = z
  .object({
    examCode: z.string().min(1).max(64),
    year: z.int().min(1990).max(2100).nullable(),
    questionNo: z.int().min(1).max(1000),
    stem: z.string().min(8).max(4000),
    options: z.array(PaperOption).min(2).max(4),
    correctOptionId: z.enum(["A", "B", "C", "D"]).nullable(),
    answerKeySource: z.url().max(1000).nullable(),
    sourceUrl: z.url().max(1000),
    sourceTitle: z.string().min(1).max(300),
    retrievedAt: z.iso.datetime(),
    imageUrls: z.array(CloudinaryPicture).max(4),
  })
  .strict()
  .openapi("PaperQuestionIngestItem");

export const PaperQuestionIngestBody = z
  .object({ items: z.array(PaperQuestionIngestItem).min(1).max(100) })
  .strict()
  .openapi("PaperQuestionIngestBody");

export const PaperQuestionIngestResult = z
  .object({ created: z.int(), updated: z.int(), unchanged: z.int(), refused: z.array(z.string()) })
  .openapi("PaperQuestionIngestResult");

export const PaperQuestionStatus = z.enum(["pending", "approved", "rejected"]).openapi("PaperQuestionStatus");

/** A question read from an official paper, as Desk sees it. */
export const DeskPaperQuestion = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    year: z.int().nullable(),
    questionNo: z.int(),
    stem: z.string(),
    options: z.array(PaperOption),
    correctOptionId: z.string().nullable(),
    answerKeySource: z.string().nullable(),
    sourceUrl: z.string(),
    sourceTitle: z.string(),
    retrievedAt: z.string(),
    imageUrls: z.array(z.string()),
    status: PaperQuestionStatus,
    reviewNote: z.string().nullable(),
  })
  .openapi("DeskPaperQuestion");

export const DeskPaperQuestionQuery = z
  .object({
    status: PaperQuestionStatus.default("pending"),
    examCode: z.string().max(64).optional(),
    limit: z.coerce.number().int().min(1).max(100).default(30),
    cursor: z.string().max(200).optional(),
  })
  .openapi("DeskPaperQuestionQuery");

export const DeskPaperQuestionList = z
  .object({
    items: z.array(DeskPaperQuestion),
    nextCursor: z.string().nullable(),
    counts: z.object({ pending: z.int(), approved: z.int(), rejected: z.int() }),
  })
  .openapi("DeskPaperQuestionList");

export const DeskPaperQuestionPatch = z
  .object({
    stem: z.string().min(8).max(4000).optional(),
    options: z.array(PaperOption).min(2).max(4).optional(),
    correctOptionId: z.enum(["A", "B", "C", "D"]).nullable().optional(),
    /** Pictures the reviewer keeps (Cloudinary only). */
    imageUrls: z.array(CloudinaryPicture).max(4).optional(),
  })
  .strict()
  .openapi("DeskPaperQuestionPatch");

export const DeskPaperQuestionDecision = z
  .object({ decision: z.enum(["approve", "reject"]), note: z.string().max(500).optional() })
  .strict()
  .openapi("DeskPaperQuestionDecision");

/** What a learner sees of an approved question: no review fields; pictures only when figures are switched on. */
export const PaperQuestion = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    year: z.int().nullable(),
    questionNo: z.int(),
    stem: z.string(),
    options: z.array(PaperOption),
    correctOptionId: z.string().nullable(),
    imageUrls: z.array(z.string()),
    sourceUrl: z.string(),
    sourceTitle: z.string(),
  })
  .openapi("PaperQuestion");

export const PaperQuestionList = z.object({ items: z.array(PaperQuestion) }).openapi("PaperQuestionList");

export const PaperQuestionsQuery = z
  .object({
    examCode: z.string().max(64),
    year: z.coerce.number().int().min(1990).max(2100).optional(),
    limit: z.coerce.number().int().min(1).max(200).default(100),
  })
  .openapi("PaperQuestionsQuery");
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
