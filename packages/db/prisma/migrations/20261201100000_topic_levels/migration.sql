-- r21 bolt B: syllabus levels. Each topic sits at a level (basics, core, advanced, practice) and can be retired by Desk.
-- Idempotent so it also applies to a Supabase project that already ran infra/supabase/sql/21_syllabus_full.sql.
ALTER TABLE "Topic" ADD COLUMN IF NOT EXISTS "level" TEXT NOT NULL DEFAULT 'core';
ALTER TABLE "Topic" ADD COLUMN IF NOT EXISTS "retiredAt" TIMESTAMP(3);
DO $$ BEGIN
  ALTER TABLE "Topic" ADD CONSTRAINT "Topic_level_check" CHECK ("level" IN ('basics', 'core', 'advanced', 'practice'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
