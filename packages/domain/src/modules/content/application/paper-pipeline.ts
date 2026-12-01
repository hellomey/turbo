/**
 * Desk's view of the papers pipeline (r22 follow-up): sources (enable, disable, run now) and the review facts the
 * Python service stores for each draft question (confidence, duplicate, topic, other-language text, stages).
 * The pipeline tables are written by services/papers; this module only reads them, except for the source switch,
 * the run-now job and a reviewer confirming a topic.
 */
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import type { HostSource } from "./paper-hosts.js";

export interface SourceRow {
  id: string;
  body: string;
  hosts: string[];
  enabled: boolean;
  crawlEveryHours: number;
  lastCrawlAt: Date | null;
  nextCrawlAt: Date | null;
  lastStatus: string | null;
  lastError: string | null;
  /** host -> allowed | no_robots_file | refused_403 | unreachable */
  robotsStatus: Record<string, string>;
  candidates: number;
  files: number;
  drafts: number;
}

export interface DraftReviewRow {
  confidence: number;
  needsReview: boolean;
  ocr: boolean;
  flags: string[];
  duplicateOfId: string | null;
  duplicateScore: number | null;
  topic: { id: string; name: string; confidence: number | null; method: string | null } | null;
  altScript: string;
  altStem: string;
  altOptions: Record<string, string>;
  file: { id: string; status: string; hasTextLayer: boolean | null; parseConfidence: number | null; questionCount: number; expectedCount: number; flags: string[] } | null;
}

export type ReviewSort = "default" | "confidence_asc" | "confidence_desc";
export interface RankFilter {
  status: string;
  examCode?: string | undefined;
  sort: ReviewSort;
  maxConfidence?: number | undefined;
  duplicatesOnly?: boolean | undefined;
}

export interface PipelineStore extends HostSource {
  sources(): Promise<SourceRow[]>;
  setSourceEnabled(id: string, enabled: boolean): Promise<boolean>;
  /** Adds a crawl job unless one with this key exists. Returns whether it was added. */
  enqueueCrawl(sourceId: string, dedupeKey: string): Promise<boolean>;
  reviewFor(draftIds: string[]): Promise<Map<string, DraftReviewRow>>;
  /** Draft ids ordered by the review facts, one page. */
  rankedDrafts(f: RankFilter, offset: number, limit: number): Promise<{ ids: string[]; total: number }>;
  /** Marks the suggested (or a chosen) topic as confirmed by a reviewer; null clears it. False when the draft has no review row. */
  confirmTopic(draftId: string, topicId: string | null): Promise<boolean>;
}

export interface PipelineDeps {
  store: PipelineStore;
  audit: Pick<AuditApi, "record">;
  now: () => Date;
}

type Stage = "done" | "pending" | "skipped" | "failed";

/** Crawl -> OCR -> parse, read from the stored file's state. The file exists, so the crawl is done. */
export function paperStages(f: { status: string; hasTextLayer: boolean | null }): { crawl: Stage; ocr: Stage; parse: Stage } {
  const ocr: Stage =
    f.hasTextLayer === true ? "skipped" : f.status === "needs_ocr_tool" ? "failed" : f.status === "downloaded" || f.status === "ocr" ? "pending" : "done";
  const parse: Stage = f.status === "parsed" || f.status === "mapped" ? "done" : f.status === "failed" ? "failed" : "pending";
  return { crawl: "done", ocr, parse };
}

export async function listSources(d: PipelineDeps) {
  return { items: await d.store.sources() };
}

export async function setSourceEnabled(d: PipelineDeps, actor: Actor, id: string, enabled: boolean) {
  if (!(await d.store.setSourceEnabled(id, enabled))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: enabled ? "paper_source.enabled" : "paper_source.disabled", target: `paper_source:${id}` });
  return { id, enabled };
}

/** Queues one crawl now. The key holds the minute, so a double tap queues one job. */
export async function runSourceNow(d: PipelineDeps, actor: Actor, id: string) {
  const source = (await d.store.sources()).find((s) => s.id === id);
  if (!source) throw new DomainError("NOT_FOUND");
  if (!source.enabled) throw new DomainError("PAPER_SOURCE_DISABLED");
  const queued = await d.store.enqueueCrawl(id, `crawl:${id}:manual:${d.now().toISOString().slice(0, 16)}`);
  await d.audit.record({ actor, action: "paper_source.run_now", target: `paper_source:${id}`, after: { queued } });
  return { queued };
}

export async function confirmTopic(d: PipelineDeps, actor: Actor, draftId: string, topicId: string | null) {
  if (!(await d.store.confirmTopic(draftId, topicId))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: "paper_question.topic_confirmed", target: `paper_question:${draftId}`, after: { topicId } });
  return { id: draftId, topicId };
}

/** The review block Desk shows beside a question. */
export function reviewDto(r: DraftReviewRow) {
  return {
    confidence: r.confidence,
    needsReview: r.needsReview,
    ocr: r.ocr,
    flags: r.flags,
    duplicate: r.duplicateOfId ? { ofId: r.duplicateOfId, score: r.duplicateScore } : null,
    topic: r.topic ? { ...r.topic, confirmed: r.topic.method === "reviewer" } : null,
    other: r.altStem || Object.keys(r.altOptions).length > 0 ? { script: r.altScript, stem: r.altStem, options: r.altOptions } : null,
    paper: r.file ? { ...r.file, stages: paperStages(r.file) } : null,
  };
}
