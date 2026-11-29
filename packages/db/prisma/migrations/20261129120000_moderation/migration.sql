-- BOLT-0129: moderation cases, reports, sanctions and appeals. Idempotent.
CREATE TABLE IF NOT EXISTS "ModerationCase" (
    "id" UUID NOT NULL,
    "targetKind" TEXT NOT NULL,
    "targetId" TEXT NOT NULL,
    "targetUserId" UUID,
    "snapshot" TEXT NOT NULL,
    "context" JSONB,
    "squadName" TEXT,
    "status" TEXT NOT NULL DEFAULT 'waiting',
    "autoFlagged" BOOLEAN NOT NULL DEFAULT false,
    "reporterCount" INTEGER NOT NULL DEFAULT 0,
    "action" TEXT,
    "reasonShown" TEXT,
    "internalNote" TEXT,
    "decidedBy" UUID,
    "decidedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "ModerationCase_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "ModerationCase_targetKind_targetId_key" ON "ModerationCase"("targetKind", "targetId");
CREATE INDEX IF NOT EXISTS "ModerationCase_status_autoFlagged_createdAt_idx" ON "ModerationCase"("status", "autoFlagged", "createdAt");
CREATE INDEX IF NOT EXISTS "ModerationCase_targetUserId_idx" ON "ModerationCase"("targetUserId");

CREATE TABLE IF NOT EXISTS "CaseReport" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "reporterId" UUID,
    "reason" TEXT NOT NULL,
    "note" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "CaseReport_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "CaseReport_caseId_reporterId_key" ON "CaseReport"("caseId", "reporterId");
DO $$ BEGIN
  ALTER TABLE "CaseReport" ADD CONSTRAINT "CaseReport_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "ModerationCase"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS "Sanction" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "until" TIMESTAMP(3),
    "caseId" UUID,
    "createdBy" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "liftedAt" TIMESTAMP(3),
    "liftedBy" UUID,
    CONSTRAINT "Sanction_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "Sanction_userId_createdAt_idx" ON "Sanction"("userId", "createdAt");

CREATE TABLE IF NOT EXISTS "Appeal" (
    "id" UUID NOT NULL,
    "sanctionId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "message" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'open',
    "decidedBy" UUID,
    "decidedAt" TIMESTAMP(3),
    "note" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Appeal_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Appeal_sanctionId_key" ON "Appeal"("sanctionId");
CREATE INDEX IF NOT EXISTS "Appeal_status_createdAt_idx" ON "Appeal"("status", "createdAt");
