-- 43_papers_auto.sql (r24, papers automation): the daily GitHub Actions run, its run log, and the auto-check that
-- sorts drafts into a one-click batch and a manual queue. Idempotent: safe to run again.
-- Depends on 22_paper_question_drafts.sql, 34_desk_content.sql (DeskNotification), 36_papers_pipeline.sql and
-- 42_papers_wiring.sql.
--
-- Nothing here publishes anything. "auto_checked" is a review hint on PaperDraftMeta: the draft itself stays
-- status 'pending' in PaperQuestionDraft until a person approves it in Desk (one click for the whole batch, or one by one).

-- 1. Review state per draft, set by the map job.
--    manual       a person must read it (the default, and the state of every draft the checks did not pass)
--    auto_checked every automatic check passed (official key answer, 4 or 5 options, no OCR damage, figure present
--                 when the stem mentions one, no duplicate, confidence at or above the bar)
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "reviewState" TEXT NOT NULL DEFAULT 'manual';
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "autoCheckReasons" TEXT[] NOT NULL DEFAULT ARRAY[]::text[];
DO $$ BEGIN
  ALTER TABLE "PaperDraftMeta" ADD CONSTRAINT "PaperDraftMeta_reviewState_check" CHECK ("reviewState" IN ('manual', 'auto_checked'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE INDEX IF NOT EXISTS "PaperDraftMeta_reviewState_idx" ON "PaperDraftMeta"("reviewState");

-- 2. One row per pipeline run (the daily workflow, Desk's "Fetch new papers", a manual CLI run).
CREATE TABLE IF NOT EXISTS "PaperRun" (
  "id" BIGSERIAL NOT NULL,
  "trigger" TEXT NOT NULL,                       -- schedule | workflow_dispatch | desk | cli
  "examFilter" TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  "sources" TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  "status" TEXT NOT NULL DEFAULT 'running',      -- running | ok | partial | failed
  "startedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "finishedAt" TIMESTAMPTZ,
  "summary" JSONB NOT NULL DEFAULT '{}'::jsonb,
  "error" TEXT,
  CONSTRAINT "PaperRun_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "PaperRun_startedAt_idx" ON "PaperRun"("startedAt" DESC);
ALTER TABLE "PaperRun" ENABLE ROW LEVEL SECURITY;
