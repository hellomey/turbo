import type { SettingsPort } from "../../../shared/settings.js";
import { EXAM_HALL_CONFIG } from "../domain/config.js";
import { composeMocks, type ComposerSection, type ExistingAutoMock, type MockDraft, type PoolQuestion, type SectionCoverage } from "../domain/mock-composer.js";

/** One exam's official pattern as the builder needs it (the latest published scheme of its written paper 1). */
export interface PatternedExam {
  examCode: string;
  examName: string;
  paperId: string;
  paperName: string;
  schemeVersion: number;
  answerMode: "objective_omr" | "objective_cbt" | "descriptive";
  sections: ComposerSection[];
  /** No official pattern sourced yet: mocks are titled "practice test". */
  practice: boolean;
}

/** Port: what the builder reads and writes. Adapter: Prisma (Mock, plus the exams catalogue and the content pool). */
export interface MockBuilderStore {
  /** Published exams, each with its pattern or null when no published scheme exists yet. */
  exams(): Promise<{ examCode: string; examName: string; pattern: PatternedExam | null }[]>;
  /** Published objective questions on topics tagged for the exam (topic code included). */
  pool(examCode: string): Promise<PoolQuestion[]>;
  /** Every auto mock of the exam, any status. */
  autoMocks(examCode: string): Promise<ExistingAutoMock[]>;
  /** Insert-once by code (a code that already exists is skipped). Returns rows inserted. */
  createMocks(exam: PatternedExam, drafts: readonly MockDraft[]): Promise<number>;
  /** Sets status=archived on these published auto mocks. Returns rows changed. */
  archiveMocks(ids: readonly string[]): Promise<number>;
}

export interface MockBuilderDeps {
  store: MockBuilderStore;
  settings: SettingsPort;
  now: () => number;
}

export interface BuildResult {
  done: boolean;
  exams: number;
  created: number;
  archived: number;
}

export interface ExamMockCoverage {
  examCode: string;
  examName: string;
  paperName: string | null;
  sections: SectionCoverage[];
  fullPossible: boolean;
  liveFull: number;
  liveFree: number;
  liveSectional: number;
  archived: number;
  practice: boolean;
  /** Plain words: what stops more mocks, or null when the targets are met. */
  missing: string | null;
}

async function targets(settings: SettingsPort) {
  const c = EXAM_HALL_CONFIG.mockBuilder;
  const [full, sectional, freeFull] = await Promise.all([
    settings.int(c.targetFullSetting, c.targetFullDefault),
    settings.int(c.targetSectionalSetting, c.targetSectionalDefault),
    settings.int(c.freeFullSetting, c.freeFullDefault),
  ]);
  return { full: Math.max(0, full), sectional: Math.max(0, sectional), freeFull: Math.max(0, freeFull) };
}

const usable = (p: PatternedExam | null): PatternedExam | null => (p && p.answerMode !== "descriptive" && p.sections.length > 0 ? p : null);

/**
 * Build or top up the auto mocks of every patterned exam (job `build-mocks` and Desk "Build mocks now"). Idempotent:
 * an exam already at its targets costs one read. Stops starting new exams after `budgetMs`; `done: false` means the
 * next call carries on (exams already topped up are cheap).
 */
export async function buildMocks(d: MockBuilderDeps, opts: { budgetMs: number; examCode?: string }): Promise<BuildResult> {
  const started = d.now();
  const t = await targets(d.settings);
  const exams = (await d.store.exams()).flatMap((e) => {
    const pattern = usable(e.pattern);
    return pattern && (!opts.examCode || e.examCode === opts.examCode) ? [{ ...e, pattern }] : [];
  });
  let created = 0;
  let archived = 0;
  let n = 0;
  for (const e of exams) {
    if (d.now() - started >= opts.budgetMs) return { done: false, exams: n, created, archived };
    const pattern = e.pattern;
    const [pool, existing] = await Promise.all([d.store.pool(e.examCode), d.store.autoMocks(e.examCode)]);
    // The pattern moved to another paper (an official one replaced a practice one): its old mocks are retired.
    const stale = existing.filter((m) => m.status === "published" && m.paperId && m.paperId !== pattern.paperId).map((m) => m.id);
    const current = existing.map((m) => (stale.includes(m.id) ? { ...m, status: "archived" } : m));
    const plan = composeMocks({ examCode: e.examCode, examName: e.examName, sections: pattern.sections, pool, existing: current, targets: t, practice: pattern.practice });
    const retire = [...stale, ...plan.archive];
    if (retire.length) archived += await d.store.archiveMocks(retire);
    if (plan.create.length) created += await d.store.createMocks(pattern, plan.create);
    n++;
  }
  return { done: true, exams: n, created, archived };
}

/** Desk: per exam, what the pool can fill and what exists. Read-only. */
export async function mockCoverage(d: MockBuilderDeps): Promise<{ items: ExamMockCoverage[]; targets: { full: number; sectional: number; freeFull: number } }> {
  const t = await targets(d.settings);
  const exams = await d.store.exams();
  const items: ExamMockCoverage[] = [];
  for (const e of exams) {
    const pattern = usable(e.pattern);
    if (!pattern) {
      items.push({
        examCode: e.examCode, examName: e.examName, paperName: e.pattern?.paperName ?? null, sections: [], fullPossible: false,
        liveFull: 0, liveFree: 0, liveSectional: 0, archived: 0, practice: false,
        missing: e.pattern?.answerMode === "descriptive"
          ? "Descriptive paper: no timed mock on the phone."
          : "No official pattern yet. Add the exam's written paper and marking scheme in Tracks.",
      });
      continue;
    }
    const [pool, existing] = await Promise.all([d.store.pool(e.examCode), d.store.autoMocks(e.examCode)]);
    // Coverage only: no targets, so the plan creates nothing and shows the pool against the pattern.
    const plan = composeMocks({ examCode: e.examCode, examName: e.examName, sections: pattern.sections, pool, existing, targets: { full: 0, sectional: 0, freeFull: 0 } });
    const live = existing.filter((m) => m.status === "published");
    const liveFull = live.filter((m) => m.kind === "full");
    const short = plan.coverage.filter((s) => s.available < s.needed);
    const missing = short.length
      ? `Needs more reviewed questions: ${short.map((s) => `${s.name} ${s.available} of ${s.needed}`).join("; ")}.`
      : plan.fullPossible
        ? liveFull.length < t.full ? "Ready: the next run builds more full mocks." : null
        : "Sections share questions: there are not enough different questions for one full mock yet.";
    items.push({
      examCode: e.examCode, examName: e.examName, paperName: pattern.paperName, sections: plan.coverage, fullPossible: plan.fullPossible,
      liveFull: liveFull.length, liveFree: liveFull.filter((m) => m.free).length, liveSectional: live.filter((m) => m.kind === "sectional").length,
      archived: existing.filter((m) => m.status === "archived").length, practice: pattern.practice, missing,
    });
  }
  return { items, targets: t };
}
