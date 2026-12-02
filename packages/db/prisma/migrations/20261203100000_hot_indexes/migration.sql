-- Hot-path index for the unread notice count (badge poll). Idempotent; mirrors infra/supabase/sql/38_indexes.sql.
CREATE INDEX IF NOT EXISTS "UserNotice_userId_readAt_idx" ON "UserNotice"("userId", "readAt");
