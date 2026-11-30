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
  fetchedAt: Date;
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
  setStatus(id: string, status: "hidden" | "published"): Promise<boolean>;
  counts(): Promise<{ published: number; hidden: number }>;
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

export async function setPaperStatus(d: PapersDeps, actor: Actor, id: string, status: "hidden" | "published") {
  if (!(await d.store.setStatus(id, status))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: status === "published" ? "papers.publish" : "papers.hide", target: `past_paper:${id}` });
  return { id, status };
}
