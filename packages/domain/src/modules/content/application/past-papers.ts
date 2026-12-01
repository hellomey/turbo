/**
 * Previous year question papers (BOLT-0136). The papers service fetches official PDFs from tnpsc.gov.in only, stores
 * them on Cloudinary, and sends their details here. New papers start hidden; Ops publishes each one after checking
 * it (and after the lawyer confirms reproduction, CLAUDE.md section 6). Aspirants see published papers only.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

export const PAPER_KINDS = ["question_paper", "answer_key", "final_key"] as const;
export type PaperKind = (typeof PAPER_KINDS)[number];

/** Official sources the papers service may report. Anything else is refused. */
/** Exam bodies' own sites the papers service may fetch from (plan v2 Phase 3). Same list as services/papers SOURCES. */
export const OFFICIAL_PAPER_HOSTS = [
  "tnpsc.gov.in", "www.tnpsc.gov.in", "apply.tnpscexams.in",
  "ssc.gov.in", "www.ssc.gov.in", "ibps.in", "www.ibps.in", "ctet.nic.in",
  "ugcnet.nta.ac.in", "cuet.nta.nic.in", "icai.org", "www.icai.org",
];

export interface PaperRow {
  id: string;
  examCode: string;
  title: string;
  year: number | null;
  kind: string;
  language: string | null;
  sourceUrl: string;
  sourcePage: string;
  fileUrl: string;
  bytes: number;
  sha256: string;
  status: string;
  reviewedAt: Date | null;
  fetchedAt: Date;
}

export interface PaperFilter {
  status?: "hidden" | "published" | undefined;
  examCode?: string | undefined;
  year?: number | undefined;
  kind?: string | undefined;
  q?: string | undefined;
}

export interface PaperInput {
  examCode: string;
  title: string;
  year: number | null;
  kind: PaperKind;
  language: string | null;
  sourceUrl: string;
  sourcePage: string;
  fileUrl: string;
  bytes: number;
  sha256: string;
}

export interface PaperStore {
  list(filter: { status: string | null; examCode: string | null; year: number | null }, limit: number): Promise<PaperRow[]>;
  /** Insert, or update the file if the official PDF changed. Returns whether it was new. Status is never changed here. */
  upsert(p: PaperInput, at: Date): Promise<"created" | "updated" | "unchanged">;
  setStatus(id: string, status: "hidden" | "published", by?: string | null, at?: Date): Promise<boolean>;
  counts(): Promise<{ published: number; hidden: number }>;
  /** Desk page: filtered, newest year first, with the total before paging. */
  page(f: PaperFilter, offset: number, limit: number): Promise<{ items: PaperRow[]; total: number }>;
  /** Every track (with its paper count) and every year that has papers. */
  facets(): Promise<{ examCodes: { code: string; count: number }[]; years: number[] }>;
  idsAfter(f: PaperFilter, afterId: string | null, limit: number): Promise<string[]>;
  count(f: PaperFilter): Promise<number>;
  byIds(ids: string[]): Promise<PaperRow[]>;
  /** Moves papers to the status. Publishing also records who checked them. Returns how many changed. */
  setStatuses(ids: string[], status: "hidden" | "published", by: string | null, at: Date): Promise<number>;
}

export interface PapersDeps {
  store: PaperStore;
  audit: AuditApi;
  now: () => Date;
}

function hostOf(url: string) {
  try {
    const u = new URL(url);
    return u.protocol === "https:" || u.protocol === "http:" ? u.hostname.toLowerCase() : "";
  } catch {
    return "";
  }
}

export function isOfficialPaperUrl(url: string) {
  return OFFICIAL_PAPER_HOSTS.includes(hostOf(url));
}

export function isCloudinaryUrl(url: string) {
  const h = hostOf(url);
  return url.startsWith("https://") && (h === "res.cloudinary.com" || h.endsWith(".cloudinary.com"));
}

/** Aspirants: published papers, newest year first. */
export function publishedPapers(d: PapersDeps, examCode: string | null, year: number | null) {
  return d.store.list({ status: "published", examCode, year }, 500);
}

/** Desk: every paper with its status. */
export async function allPapers(d: PapersDeps, status: string | null) {
  const [items, counts] = await Promise.all([d.store.list({ status, examCode: null, year: null }, 1000), d.store.counts()]);
  return { items, counts };
}

/** From the papers service: only official sources and Cloudinary files are accepted. */
export async function ingest(d: PapersDeps, rows: PaperInput[]) {
  const result = { created: 0, updated: 0, unchanged: 0, refused: [] as string[] };
  for (const r of rows) {
    if (!isOfficialPaperUrl(r.sourceUrl) || !isOfficialPaperUrl(r.sourcePage) || !isCloudinaryUrl(r.fileUrl)) {
      result.refused.push(r.sourceUrl);
      continue;
    }
    if (!/^[a-f0-9]{64}$/.test(r.sha256) || r.bytes <= 0 || !r.title.trim()) {
      result.refused.push(r.sourceUrl);
      continue;
    }
    result[await d.store.upsert({ ...r, title: r.title.trim().slice(0, 200) }, d.now())]++;
  }
  return result;
}

/**
 * Why a paper must not go live yet, or null. A paper is ready when it comes from an official site, its file is stored
 * on Cloudinary, and it has a title and a year (learners filter by year, so an undated paper cannot be placed).
 */
export function paperNotReady(p: Pick<PaperRow, "sourceUrl" | "fileUrl" | "year" | "title">): string | null {
  if (!isOfficialPaperUrl(p.sourceUrl)) return "Not from an official site";
  if (!isCloudinaryUrl(p.fileUrl)) return "File is not stored yet";
  if (!p.title.trim()) return "No title";
  if (p.year === null) return "Year is not known";
  return null;
}

export async function setPaperStatus(d: PapersDeps, actor: Actor, id: string, status: "hidden" | "published") {
  if (status === "published") {
    const [row] = await d.store.byIds([id]);
    if (!row) throw new DomainError("NOT_FOUND");
    const why = paperNotReady(row);
    if (why) throw new DomainError("PAPER_NOT_READY", { reason: why });
  }
  if (!(await d.store.setStatus(id, status, actor.userId, d.now()))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: status === "published" ? "papers.publish" : "papers.hide", target: `past_paper:${id}` });
  return { id, status };
}

/** Desk list: filters and paging over every track, plus the counts and the filter choices that really exist. */
export async function deskPapers(d: PapersDeps, f: PaperFilter, offset: number, limit: number) {
  const [page, counts, facets] = await Promise.all([d.store.page(f, offset, limit), d.store.counts(), d.store.facets()]);
  return { items: page.items, total: page.total, counts, facets };
}

export interface PaperBulkInput {
  action: "publish" | "unpublish";
  ids?: string[] | undefined;
  filter?: PaperFilter | undefined;
  afterId?: string | null | undefined;
  limit: number;
  confirmReviewed: boolean;
  dryRun: boolean;
}

/**
 * One chunk of a bulk publish or unpublish. Publishing needs the person to confirm they checked the files, and skips any
 * paper that is not ready (with the reason counted). Papers already in the target state are skipped, so a repeat is safe.
 */
export async function bulkPapers(d: PapersDeps, actor: Actor, input: PaperBulkInput) {
  const publish = input.action === "publish";
  if (publish && !input.confirmReviewed && !input.dryRun) throw new DomainError("PAPER_REVIEW_NOT_CONFIRMED");
  const target = publish ? "published" : "hidden";
  const skipped = new Map<string, number>();
  const skip = (reason: string, n = 1) => skipped.set(reason, (skipped.get(reason) ?? 0) + n);
  let ids: string[];
  let nextAfterId: string | null = null;
  let done = true;
  if (input.ids) {
    ids = [...new Set(input.ids)];
  } else {
    const f = { ...(input.filter ?? {}), status: publish ? ("hidden" as const) : ("published" as const) };
    ids = await d.store.idsAfter(f, input.afterId ?? null, input.limit);
    done = ids.length < input.limit;
    nextAfterId = done ? null : (ids.at(-1) ?? null);
  }
  const rows = new Map((await d.store.byIds(ids)).map((r) => [r.id, r]));
  const ready: string[] = [];
  for (const id of ids) {
    const r = rows.get(id);
    if (!r) skip("Not found");
    else if (r.status === target) skip(publish ? "Already published" : "Already hidden");
    else {
      const why = publish ? paperNotReady(r) : null;
      if (why) skip(why);
      else ready.push(id);
    }
  }
  let changed = 0;
  if (!input.dryRun && ready.length) {
    changed = await d.store.setStatuses(ready, target, actor.userId, d.now());
    await d.audit.record({
      actor,
      action: publish ? "papers.bulk_publish" : "papers.bulk_hide",
      target: "past_paper:bulk",
      after: { changed, ids: ready.slice(0, 200) },
    });
  }
  return {
    action: input.action,
    dryRun: input.dryRun,
    matched: input.dryRun ? ready.length : ids.length,
    changed,
    skipped: [...skipped].map(([reason, count]) => ({ reason, count })),
    nextAfterId,
    done,
  };
}
