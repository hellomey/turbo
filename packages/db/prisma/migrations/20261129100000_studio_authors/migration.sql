-- BOLT-0127: Studio authorship and the reviewer's note on questions and lessons. Idempotent.
ALTER TABLE "Question" ADD COLUMN IF NOT EXISTS "createdBy" UUID;
ALTER TABLE "Question" ADD COLUMN IF NOT EXISTS "reviewNote" TEXT;
ALTER TABLE "Lesson" ADD COLUMN IF NOT EXISTS "createdBy" UUID;
ALTER TABLE "Lesson" ADD COLUMN IF NOT EXISTS "reviewNote" TEXT;
CREATE INDEX IF NOT EXISTS "Question_createdBy_status_idx" ON "Question"("createdBy", "status");
CREATE INDEX IF NOT EXISTS "Lesson_createdBy_status_idx" ON "Lesson"("createdBy", "status");
