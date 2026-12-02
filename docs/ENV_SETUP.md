# Environment setup

Secrets live only in Vercel, Supabase and GitHub settings. Never commit them and never paste them into chat or docs.
Local development runs `pnpm dev` against the staging Supabase project. Free tiers only until real revenue.

## Database (Supabase, staging and production)

- `DATABASE_URL`: transaction pooler, port 6543, with `pgbouncer=true&connection_limit=1`.
- `DIRECT_URL`: session pooler, port 5432, for migrations. Never the IPv6-only direct host.
- Fresh project: run `infra/supabase/sql/001`–`020` in order (a reset script is alongside), then
  `infra/supabase/sql/manual/grant_staff.sql` for staff. Old scripts are kept in `infra/supabase/sql/legacy/`.
  Prisma history starts at the baseline migration `20261205000000_baseline`.

## Sign-in and email

- Email OTP only at first sign-up and forgot-password; after that the learner signs in with a password.
- Passkeys (WebAuthn, via `credential_manager` in the app) and Continue with Google.
- Email: Brevo from `notifications@heymey.app` (300/day), then Gmail SMTP `heymeyapp@gmail.com` (500/day), then
  other providers when those quotas run out. SPF, DKIM and DMARC on heymey.app. Never SMS.

## Backups (GitHub Actions secrets)

`PRIMARY_DIRECT_URL`, `BACKUP_DIRECT_URL` (both session pooler URLs), and optionally `R2_ACCOUNT_ID`,
`R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BACKUP_BUCKET`. Details: `docs/BACKUP.md`.

## Papers pipeline

A daily GitHub Action wakes the Render papers service (`services/papers`): it fetches official papers, runs OCR,
stores images on Cloudinary and auto-checks items. Staff approve checked items in Desk with one click.

## Tooling

`pnpm graph` refreshes the graphify knowledge graph.
