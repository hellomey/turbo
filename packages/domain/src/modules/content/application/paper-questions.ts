/**
 * Questions read from official papers (r21 bolt D). The papers service reports DRAFTS; Desk edits and approves them;
 * learners see only approved ones. Pictures of figures are shown to learners only when the setting
 * papers.publish_figures is 1 (kept 0 until the lawyer has confirmed what may be reproduced, CLAUDE.md section 6).
 */
import type { Prisma, PrismaClient } from "@heymey/db";
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { SettingsPort } from "../../../shared/settings.js";
import { isCloudinaryUrl, isOfficialPaperUrl } from "./past-papers.js";

export type OptionId = "A" | "B" | "C" | "D";
export type PaperOption = { id: OptionId; text: string };
export type PaperQuestionStatus = "pending" | "approved" | "rejected";

export interface IngestQuestion {
  examCode: string;
  year: number | null;
  questionNo: number;
  stem: string;
  options: PaperOption[];
  correctOptionId: OptionId | null;
  answerKeySource: string | null;
  sourceUrl: string;
  sourceTitle: string;
  retrievedAt: string;
  imageUrls: string[];
}

export interface PaperQuestionsDeps {
  prisma: PrismaClient;
  settings: SettingsPort;
  audit: { record(e: { actor: Actor; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
}

type Row = {
  id: string; examCode: string; year: number | null; questionNo: number; stem: string; options: unknown;
  correctOptionId: string | null; answerKeySource: string | null; sourceUrl: string; sourceTitle: string;
  retrievedAt: Date; imageUrls: string[]; status: string; reviewNote: string | null;
};

const deskDto = (r: Row) => ({
  id: r.id, examCode: r.examCode, year: r.year, questionNo: r.questionNo, stem: r.stem,
  options: r.options as PaperOption[], correctOptionId: r.correctOptionId, answerKeySource: r.answerKeySource,
  sourceUrl: r.sourceUrl, sourceTitle: r.sourceTitle, retrievedAt: r.retrievedAt.toISOString(), imageUrls: r.imageUrls,
  status: r.status as PaperQuestionStatus, reviewNote: r.reviewNote,
});

/** A question is accepted only when it comes from an official exam-body paper, its answer (if any) is one of its options, and pictures are on Cloudinary. */
export function refusal(q: IngestQuestion): string | null {
  if (!isOfficialPaperUrl(q.sourceUrl)) return "source is not an official exam-body site";
  if (q.answerKeySource !== null && !isOfficialPaperUrl(q.answerKeySource)) return "answer key is not on an official exam-body site";
  if (q.imageUrls.some((u) => !isCloudinaryUrl(u))) return "pictures must be on Cloudinary";
  const ids = new Set(q.options.map((o) => o.id));
  if (ids.size !== q.options.length) return "duplicate option letters";
  if (q.correctOptionId !== null && !ids.has(q.correctOptionId)) return "the answer is not one of the options";
  if (q.correctOptionId !== null && q.answerKeySource === null) return "an answer needs its official key address";
  return null;
}

export async function ingest(d: PaperQuestionsDeps, items: IngestQuestion[]) {
  let created = 0;
  let updated = 0;
  let unchanged = 0;
  const refused: string[] = [];
  for (const q of items) {
    const why = refusal(q);
    if (why) {
      refused.push(`${q.sourceUrl}#${q.questionNo}: ${why}`);
      continue;
    }
    const where = { sourceUrl_questionNo: { sourceUrl: q.sourceUrl, questionNo: q.questionNo } };
    const existing = await d.prisma.paperQuestionDraft.findUnique({ where });
    const data = {
      examCode: q.examCode, year: q.year, stem: q.stem, options: q.options as unknown as Prisma.InputJsonValue, correctOptionId: q.correctOptionId,
      answerKeySource: q.answerKeySource, sourceTitle: q.sourceTitle, retrievedAt: new Date(q.retrievedAt), imageUrls: q.imageUrls,
    };
    if (!existing) {
      await d.prisma.paperQuestionDraft.create({ data: { ...data, sourceUrl: q.sourceUrl, questionNo: q.questionNo } });
      created++;
    } else if (existing.status !== "pending") {
      unchanged++; // a person has decided: a new run never overwrites it
    } else if (JSON.stringify(deskDto({ ...existing, ...data })) === JSON.stringify(deskDto(existing))) {
      unchanged++;
    } else {
      await d.prisma.paperQuestionDraft.update({ where, data });
      updated++;
    }
  }
  return { created, updated, unchanged, refused };
}

export async function list(d: PaperQuestionsDeps, q: { status: PaperQuestionStatus; examCode?: string | undefined; limit: number; cursor?: string | undefined }) {
  const rows = await d.prisma.paperQuestionDraft.findMany({
    where: { status: q.status, ...(q.examCode ? { examCode: q.examCode } : {}) },
    orderBy: [{ examCode: "asc" }, { year: "desc" }, { questionNo: "asc" }, { id: "asc" }],
    take: q.limit + 1,
    ...(q.cursor ? { cursor: { id: q.cursor }, skip: 1 } : {}),
  });
  const more = rows.length > q.limit;
  const page = more ? rows.slice(0, q.limit) : rows;
  const grouped = await d.prisma.paperQuestionDraft.groupBy({ by: ["status"], _count: { _all: true } });
  const count = (s: string) => grouped.find((g) => g.status === s)?._count._all ?? 0;
  return {
    items: page.map(deskDto),
    nextCursor: more ? (page[page.length - 1]?.id ?? null) : null,
    counts: { pending: count("pending"), approved: count("approved"), rejected: count("rejected") },
  };
}

async function pending(d: PaperQuestionsDeps, id: string) {
  const row = await d.prisma.paperQuestionDraft.findUnique({ where: { id } });
  if (!row) throw new DomainError("NOT_FOUND");
  if (row.status !== "pending") throw new DomainError("PAPER_QUESTION_DECIDED");
  return row;
}

export async function patch(
  d: PaperQuestionsDeps, actor: Actor, id: string,
  b: { stem?: string | undefined; options?: PaperOption[] | undefined; correctOptionId?: OptionId | null | undefined; imageUrls?: string[] | undefined },
) {
  const before = await pending(d, id);
  const options = b.options ?? (before.options as PaperOption[]);
  const correct = b.correctOptionId === undefined ? before.correctOptionId : b.correctOptionId;
  if (correct !== null && !options.some((o) => o.id === correct)) throw new DomainError("VALIDATION_FAILED", { reason: "the answer is not one of the options" });
  if (new Set(options.map((o) => o.id)).size !== options.length) throw new DomainError("VALIDATION_FAILED", { reason: "duplicate option letters" });
  if (b.imageUrls && b.imageUrls.some((u) => !isCloudinaryUrl(u))) throw new DomainError("VALIDATION_FAILED", { reason: "pictures must be on Cloudinary" });
  const row = await d.prisma.paperQuestionDraft.update({
    where: { id },
    data: {
      ...(b.stem !== undefined ? { stem: b.stem } : {}), options: options as unknown as Prisma.InputJsonValue, correctOptionId: correct,
      ...(b.imageUrls !== undefined ? { imageUrls: b.imageUrls } : {}),
    },
  });
  await d.audit.record({ actor, action: "paper_question.edited", target: `paper_question:${id}`, before: deskDto(before), after: deskDto(row) });
  return deskDto(row);
}

export async function decide(d: PaperQuestionsDeps, actor: Actor, id: string, b: { decision: "approve" | "reject"; note?: string | undefined }) {
  const before = await pending(d, id);
  // Approving needs an answer from the official key or typed by the reviewer: learners must never see a question with no answer.
  if (b.decision === "approve" && before.correctOptionId === null) {
    throw new DomainError("VALIDATION_FAILED", { reason: "set the correct answer from the official key before approving" });
  }
  const row = await d.prisma.paperQuestionDraft.update({
    where: { id },
    data: { status: b.decision === "approve" ? "approved" : "rejected", reviewedBy: actor.userId, reviewedAt: new Date(), reviewNote: b.note ?? null },
  });
  await d.audit.record({ actor, action: `paper_question.${b.decision}`, target: `paper_question:${id}`, before: deskDto(before), after: deskDto(row) });
  return deskDto(row);
}

/** Approved questions for learners. Pictures only when papers.publish_figures is 1. */
export async function forLearners(d: PaperQuestionsDeps, q: { examCode: string; year?: number | undefined; limit: number }) {
  const figures = (await d.settings.int("papers.publish_figures", 0)) === 1;
  const rows = await d.prisma.paperQuestionDraft.findMany({
    where: { status: "approved", examCode: q.examCode, ...(q.year ? { year: q.year } : {}) },
    orderBy: [{ year: "desc" }, { questionNo: "asc" }],
    take: q.limit,
  });
  return {
    items: rows.map((r) => ({
      id: r.id, examCode: r.examCode, year: r.year, questionNo: r.questionNo, stem: r.stem, options: r.options as PaperOption[],
      correctOptionId: r.correctOptionId, imageUrls: figures ? r.imageUrls : [], sourceUrl: r.sourceUrl, sourceTitle: r.sourceTitle,
    })),
  };
}
