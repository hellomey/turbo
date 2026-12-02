-- 011_auth_methods: SLOT, intentionally empty for now.
-- TODO(r24/auth): the branch r24/auth adds the tables for the new sign-in methods: password credentials, passkey
-- (WebAuthn) credentials, Google identities, and the per-provider daily email send counters. When that branch lands,
-- its Prisma models are generated into 002_core_identity.sql by tools/gen-supabase-sql.mjs (they live in auth.prisma),
-- and anything Prisma cannot express (partial indexes, checks, backfills) goes in this file. Keep it re-runnable,
-- wrapped in one transaction, and ending with a verification SELECT. Runs before 012, so RLS covers its tables.

BEGIN;
-- (nothing yet)
COMMIT;

-- Verify: the slot ran.
SELECT '011_auth_methods' AS file, 'empty slot' AS status;
