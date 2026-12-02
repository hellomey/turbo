-- r23 engagement: nudge planner, templates, profile signals, milestones, first-party analytics. Idempotent; mirrors
-- infra/supabase/sql/40_engagement.sql (without the cron schedules and the template seed).
-- AlterTable
ALTER TABLE "AlertPreference" ADD COLUMN IF NOT EXISTS "nudgeFrequency" TEXT NOT NULL DEFAULT 'daily';

-- AlterTable
ALTER TABLE "SendLog" ADD COLUMN IF NOT EXISTS "body" TEXT,
ADD COLUMN IF NOT EXISTS "openedAt" TIMESTAMP(3),
ADD COLUMN IF NOT EXISTS "route" TEXT,
ADD COLUMN IF NOT EXISTS "title" TEXT;

-- AlterTable
ALTER TABLE "UserNotice" ADD COLUMN IF NOT EXISTS "route" TEXT;

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsEvent" (
    "id" BIGSERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "props" JSONB,
    "at" TIMESTAMP(3) NOT NULL,
    "istDay" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AnalyticsEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsActiveDay" (
    "userId" UUID NOT NULL,
    "istDay" TEXT NOT NULL,
    "sessions" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "AnalyticsActiveDay_pkey" PRIMARY KEY ("userId","istDay")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsCohort" (
    "userId" UUID NOT NULL,
    "firstDay" TEXT NOT NULL,

    CONSTRAINT "AnalyticsCohort_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsDaily" (
    "istDay" TEXT NOT NULL,
    "metric" TEXT NOT NULL,
    "key" TEXT NOT NULL DEFAULT '',
    "value" INTEGER NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AnalyticsDaily_pkey" PRIMARY KEY ("istDay","metric","key")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "NotifyTemplate" (
    "key" TEXT NOT NULL,
    "trigger" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" UUID,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "NotifyTemplate_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "EngagementProfile" (
    "userId" UUID NOT NULL,
    "notifyMinute" INTEGER,
    "preferredSessionMinutes" INTEGER,
    "activeHours" INTEGER[],
    "weakTopicIds" UUID[],
    "favouriteSubjectIds" UUID[],
    "lastActiveAt" TIMESTAMP(3),
    "minor" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EngagementProfile_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "Milestone" (
    "userId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "points" INTEGER NOT NULL DEFAULT 0,
    "at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Milestone_pkey" PRIMARY KEY ("userId","code")
);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsEvent_createdAt_idx" ON "AnalyticsEvent"("createdAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsEvent_istDay_name_idx" ON "AnalyticsEvent"("istDay", "name");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsEvent_userId_idx" ON "AnalyticsEvent"("userId");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsActiveDay_istDay_idx" ON "AnalyticsActiveDay"("istDay");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsCohort_firstDay_idx" ON "AnalyticsCohort"("firstDay");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "EngagementProfile_notifyMinute_lastActiveAt_idx" ON "EngagementProfile"("notifyMinute", "lastActiveAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "SendLog_userId_createdAt_idx" ON "SendLog"("userId", "createdAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "SendLog_istDay_templateKey_idx" ON "SendLog"("istDay", "templateKey");
