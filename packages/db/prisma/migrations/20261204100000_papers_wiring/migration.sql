-- r23 papers 3 (same columns as infra/supabase/sql/42_papers_wiring.sql section 1).
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "kind" TEXT NOT NULL DEFAULT 'single_choice';
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "marks" DOUBLE PRECISION;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "parts" JSONB;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "suggestedAnswer" TEXT;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "suggestedAnswerSource" TEXT;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "questionId" UUID;
CREATE UNIQUE INDEX IF NOT EXISTS "PaperQuestionDraft_questionId_key" ON "PaperQuestionDraft"("questionId");
