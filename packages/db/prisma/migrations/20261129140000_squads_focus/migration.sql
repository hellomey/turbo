-- BOLT-0133/0134: squads (members, chat, nudges) and the Study Timer (sessions, planner, settings). Idempotent.
CREATE TABLE IF NOT EXISTS "Squad" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "examCode" TEXT NOT NULL,
    "district" TEXT,
    "language" TEXT NOT NULL DEFAULT 'en',
    "isOpen" BOOLEAN NOT NULL DEFAULT true,
    "inviteCode" TEXT NOT NULL,
    "capacity" INTEGER NOT NULL DEFAULT 30,
    "memberCount" INTEGER NOT NULL DEFAULT 0,
    "ownerId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Squad_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Squad_inviteCode_key" ON "Squad"("inviteCode");
CREATE INDEX IF NOT EXISTS "Squad_examCode_district_idx" ON "Squad"("examCode", "district");

CREATE TABLE IF NOT EXISTS "SquadMember" (
    "squadId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "role" TEXT NOT NULL DEFAULT 'member',
    "showStudying" BOOLEAN NOT NULL DEFAULT true,
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "SquadMember_pkey" PRIMARY KEY ("squadId", "userId")
);
CREATE INDEX IF NOT EXISTS "SquadMember_userId_idx" ON "SquadMember"("userId");
DO $$ BEGIN
  ALTER TABLE "SquadMember" ADD CONSTRAINT "SquadMember_squadId_fkey" FOREIGN KEY ("squadId") REFERENCES "Squad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS "ChatMessage" (
    "id" UUID NOT NULL,
    "squadId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "hiddenAt" TIMESTAMP(3),
    CONSTRAINT "ChatMessage_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "ChatMessage_squadId_createdAt_idx" ON "ChatMessage"("squadId", "createdAt");
DO $$ BEGIN
  ALTER TABLE "ChatMessage" ADD CONSTRAINT "ChatMessage_squadId_fkey" FOREIGN KEY ("squadId") REFERENCES "Squad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS "SquadNudge" (
    "id" UUID NOT NULL,
    "squadId" UUID NOT NULL,
    "fromUserId" UUID NOT NULL,
    "toUserId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "seenAt" TIMESTAMP(3),
    CONSTRAINT "SquadNudge_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "SquadNudge_toUserId_seenAt_idx" ON "SquadNudge"("toUserId", "seenAt");
CREATE INDEX IF NOT EXISTS "SquadNudge_fromUserId_toUserId_createdAt_idx" ON "SquadNudge"("fromUserId", "toUserId", "createdAt");

CREATE TABLE IF NOT EXISTS "FocusSession" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "subject" TEXT NOT NULL,
    "mode" TEXT NOT NULL,
    "plannedMinutes" INTEGER NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "endedAt" TIMESTAMP(3),
    "focusSeconds" INTEGER NOT NULL DEFAULT 0,
    "breakSeconds" INTEGER NOT NULL DEFAULT 0,
    "interruptions" INTEGER NOT NULL DEFAULT 0,
    "status" TEXT NOT NULL DEFAULT 'running',
    CONSTRAINT "FocusSession_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "FocusSession_userId_startedAt_idx" ON "FocusSession"("userId", "startedAt");
CREATE INDEX IF NOT EXISTS "FocusSession_status_startedAt_idx" ON "FocusSession"("status", "startedAt");

CREATE TABLE IF NOT EXISTS "StudyTask" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "subject" TEXT,
    "plannedMinutes" INTEGER,
    "done" BOOLEAN NOT NULL DEFAULT false,
    "doneAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "StudyTask_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "StudyTask_userId_day_idx" ON "StudyTask"("userId", "day");

CREATE TABLE IF NOT EXISTS "FocusSettings" (
    "userId" UUID NOT NULL,
    "dailyGoalMinutes" INTEGER NOT NULL DEFAULT 120,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "FocusSettings_pkey" PRIMARY KEY ("userId")
);
