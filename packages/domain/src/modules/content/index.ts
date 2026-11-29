/**
 * Public API of the `content` module. Lessons, questions, versions, sources, explanations, corrections, reports.
 * Export use cases and types only. Never export repositories or Prisma models.
 * Design: aidlc/construction/units/U-content/.
 */
import type { PrismaClient } from "@heymey/db";
import type { SyllabusApi } from "../syllabus/index.js";
import { getLesson, type LessonRepository } from "./application/get-lesson.js";
import type { LessonDto } from "./domain/lesson.js";
import { PrismaLessonRepository } from "./infrastructure/prisma-lesson-repository.js";
import type { QuestionReader, QuestionWithKey } from "./domain/question.js";
import { PrismaQuestionReader } from "./infrastructure/prisma-question-reader.js";
import { questionBank, type QuestionBank } from "./application/question-bank.js";
import { PrismaQuestionCandidates } from "./infrastructure/prisma-question-candidates.js";
import { practiceContent, type PracticeContentApi } from "./application/practice-content.js";
import { PrismaPracticeContentStore } from "./infrastructure/prisma-practice-content-store.js";

export const ContentModule = { name: "content" } as const;

export type { LessonRepository, TextbookRefSource } from "./application/get-lesson.js";
export type { LessonDto, LessonRecord } from "./domain/lesson.js";
export { latestPublished } from "./domain/lesson.js";

export interface ContentApi {
  lesson(topicId: string): Promise<LessonDto>;
  /** For the Study Map's `hasLesson` flags. */
  topicsWithPublishedLesson(topicIds: string[]): Promise<Set<string>>;
}

export function createContentModule(
  deps: ({ prisma: PrismaClient } | { repository: LessonRepository }) & { syllabus: Pick<SyllabusApi, "textbookRefs"> },
): ContentApi {
  const repo = "repository" in deps ? deps.repository : new PrismaLessonRepository(deps.prisma);
  return {
    lesson: (topicId) => getLesson(repo, deps.syllabus, topicId),
    topicsWithPublishedLesson: (ids) => repo.topicsWithPublished(ids),
  };
}

// ---- BOLT-0011 (exam-hall): read-only question access for timed tests. Additive; BOLT-0010 owns the full question flow.
export type { QuestionDto, QuestionKeyDto, QuestionReader, QuestionSourceDto, QuestionWithKey } from "./domain/question.js";

/** Latest published version of each question, with its server-only key (for grading on the server, §34.1). */
export function createQuestionReader(deps: { prisma: PrismaClient }): QuestionReader {
  return new PrismaQuestionReader(deps.prisma);
}

// ---- BOLT-0009 (mastery): server-picked check questions + server grading. Additive.
export type { QuestionBank } from "./application/question-bank.js";
export type { GradedAnswerDto } from "./domain/question.js";
export { isCorrect, shuffle } from "./domain/question.js";

/** Question picking (CSPRNG injected: node:crypto randomInt in apps) and grading for mastery checks. */
export function createQuestionBank(deps: { prisma: PrismaClient; randomInt: (maxExclusive: number) => number }): QuestionBank {
  return questionBank(new PrismaQuestionReader(deps.prisma), new PrismaQuestionCandidates(deps.prisma), deps.randomInt);
}

// ---- BOLT-0010 (practice): practice questions, PYQ Vault, reports, packs. Additive.
export type {
  ContentPackDto,
  PackRow,
  PracticeContentApi,
  PracticeContentStore,
  PyqFilter,
  QuestionReportAckDto,
  QuestionReportInput,
} from "./application/practice-content.js";
export { practiceContent };
export { gradeWithKey } from "./domain/question.js";

/** Questions for practice/PYQ (CSPRNG injected), reports and packs over content-owned tables (§10.6, §19.4, §39). */
export function createPracticeContent(deps: {
  prisma: PrismaClient;
  syllabus: Pick<SyllabusApi, "topicsForExam" | "topic">;
  randomInt: (maxExclusive: number) => number;
}): PracticeContentApi {
  return practiceContent({ store: new PrismaPracticeContentStore(deps.prisma), syllabus: deps.syllabus, randomInt: deps.randomInt });
}

// ---- BOLT-0112 (stall): published questions of a named content set (Source.setName), with keys for server grading.
export interface QuestionSetReader {
  publishedIdsInSet(setName: string): Promise<string[]>;
  withKeys(questionIds: readonly string[]): Promise<QuestionWithKey[]>;
}

export function createQuestionSetReader(deps: { prisma: PrismaClient }): QuestionSetReader {
  const reader = new PrismaQuestionReader(deps.prisma);
  return {
    async publishedIdsInSet(setName) {
      const source = await deps.prisma.source.findUnique({ where: { setName }, select: { id: true } });
      if (!source) return [];
      const rows = await deps.prisma.questionVersion.findMany({
        where: { sourceId: source.id, status: "published", question: { status: "published" } },
        select: { questionId: true },
        distinct: ["questionId"],
      });
      return rows.map((r) => r.questionId);
    },
    withKeys: (ids) => reader.withKeys(ids),
  };
}

// ---- BOLT-0126 (Review Desk): reviewers verify, send back or reject questions and lessons; triage aspirant reports.
import * as review from "./application/review.js";
import { PrismaReviewStore } from "./infrastructure/prisma-review-store.js";
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/index.js";
export type { ReportRow, ReviewDecision, ReviewKind, ReportStatus, ReviewQueueFilter, ReviewStore, ReviewSummary, QuestionForReview, LessonForReview, ReviewQueueRow } from "./application/review.js";

export interface ReviewApi {
  summary(): Promise<review.ReviewSummary>;
  queue(filter: review.ReviewQueueFilter): ReturnType<typeof review.reviewQueue>;
  question(id: string): ReturnType<typeof review.questionForReview>;
  lesson(id: string): ReturnType<typeof review.lessonForReview>;
  decide(actor: Actor, input: { kind: review.ReviewKind; id: string; decision: review.ReviewDecision; note?: string | null }): ReturnType<typeof review.decide>;
  reports(status: review.ReportStatus | null, offset: number, limit: number): ReturnType<typeof review.listReports>;
  setReportStatus(actor: Actor, id: string, status: review.ReportStatus): ReturnType<typeof review.setReportStatus>;
}

export function createReviewDesk(
  deps: ({ prisma: PrismaClient } | { store: review.ReviewStore }) & {
    audit: AuditApi;
    syllabus: Pick<SyllabusApi, "topic">;
    now?: () => Date;
  },
): ReviewApi {
  const d: review.ReviewDeps = {
    store: "store" in deps ? deps.store : new PrismaReviewStore(deps.prisma),
    audit: deps.audit,
    topics: deps.syllabus,
    now: deps.now ?? (() => new Date()),
  };
  return {
    summary: () => review.reviewSummary(d),
    queue: (f) => review.reviewQueue(d, f),
    question: (id) => review.questionForReview(d, id),
    lesson: (id) => review.lessonForReview(d, id),
    decide: (actor, input) => review.decide(d, actor, input),
    reports: (s, o, l) => review.listReports(d, s, o, l),
    setReportStatus: (actor, id, s) => review.setReportStatus(d, actor, id, s),
  };
}
