-- Release 2.1 feed: image posts, reactions, unique-viewer impressions, and badge "seen" marks.
-- Idempotent (IF NOT EXISTS / ON CONFLICT guards) so it also applies cleanly to a Supabase project that already ran
-- infra/supabase/sql/18_feed_v2.sql. The storage bucket and its policies live only in that SQL file (Supabase-only schema).

-- AlterTable
ALTER TABLE "Post" ADD COLUMN IF NOT EXISTS "viewerCount" INTEGER NOT NULL DEFAULT 0;

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostReaction" (
    "postId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PostReaction_pkey" PRIMARY KEY ("postId","userId")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostUpload" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "usedAt" TIMESTAMP(3),
    "postId" UUID,

    CONSTRAINT "PostUpload_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostImage" (
    "id" UUID NOT NULL,
    "postId" UUID NOT NULL,
    "position" INTEGER NOT NULL,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,

    CONSTRAINT "PostImage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostView" (
    "postId" UUID NOT NULL,
    "viewerId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PostView_pkey" PRIMARY KEY ("postId","viewerId","day")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "BadgeSeen" (
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "seenAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "BadgeSeen_pkey" PRIMARY KEY ("userId","kind")
);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "PostReaction_postId_type_idx" ON "PostReaction"("postId", "type");
CREATE INDEX IF NOT EXISTS "PostReaction_userId_idx" ON "PostReaction"("userId");
CREATE UNIQUE INDEX IF NOT EXISTS "PostUpload_path_key" ON "PostUpload"("path");
CREATE INDEX IF NOT EXISTS "PostUpload_userId_createdAt_idx" ON "PostUpload"("userId", "createdAt");
CREATE UNIQUE INDEX IF NOT EXISTS "PostImage_path_key" ON "PostImage"("path");
CREATE INDEX IF NOT EXISTS "PostImage_postId_position_idx" ON "PostImage"("postId", "position");
CREATE INDEX IF NOT EXISTS "PostView_viewerId_idx" ON "PostView"("viewerId");

-- Checks Prisma cannot express.
DO $$ BEGIN
  ALTER TABLE "PostReaction" ADD CONSTRAINT "PostReaction_type_check"
    CHECK ("type" IN ('like', 'support', 'love', 'insightful', 'funny', 'sad'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "PostUpload" ADD CONSTRAINT "PostUpload_limits_check"
    CHECK ("contentType" IN ('image/jpeg', 'image/png', 'image/webp') AND "bytes" > 0 AND "bytes" <= 5242880);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "PostImage" ADD CONSTRAINT "PostImage_position_check" CHECK ("position" BETWEEN 0 AND 3);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Existing likes become "like" reactions. Post.likeCount already counts them, so totals stay right.
INSERT INTO "PostReaction" ("postId", "userId", "type", "createdAt", "updatedAt")
SELECT "postId", "userId", 'like', "createdAt", "createdAt" FROM "PostLike"
ON CONFLICT ("postId", "userId") DO NOTHING;
