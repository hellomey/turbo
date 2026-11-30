-- v2 platform (D-2026-11-30). Idempotent: safe to run again.
ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "avatarId" INTEGER;
ALTER TABLE "Purchase" ADD COLUMN IF NOT EXISTS "paymentId" TEXT;
ALTER TYPE "Role" ADD VALUE IF NOT EXISTS 'FINANCE';
