-- BOLT-0130: Exam Alert drafts that need a second person to publish. Idempotent.
CREATE TABLE IF NOT EXISTS "ExamAlertDraft" (
    "id" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "officialUrl" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'waiting',
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedBy" UUID,
    "decidedAt" TIMESTAMP(3),
    "alertId" UUID,
    CONSTRAINT "ExamAlertDraft_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "ExamAlertDraft_status_createdAt_idx" ON "ExamAlertDraft"("status", "createdAt");
