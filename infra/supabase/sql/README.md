# HeyMey database: clean build for Supabase

These files build the whole HeyMey database from nothing, in order, in the Supabase SQL editor. The same database is
what `prisma migrate deploy` builds from the single baseline migration in
`packages/db/prisma/migrations/20261205000000_baseline`, so the two never drift. The baseline also carries the reference
rows the app needs to start (settings, trophies, role permissions, the Expo Challenge, cosmetics, distracting apps),
copied from 014, 018 and 019, so CI and local databases behave like a rebuilt project.

Every file is one paste and one **Run**. Each one:

- runs in one transaction (all or nothing),
- is safe to run again (it skips or keeps what already exists),
- ends with a verification `SELECT` whose result the SQL editor shows. Check it before you go on.

No file creates a user, an account or any other personal row. Seed files hold official reference data only (prices,
settings, the exam catalogue, syllabus topic names, exam patterns from official notifications, cosmetics, the list of
distracting apps, the official sites the papers service may crawl).

## Run order

Staging first. Production only after staging rebuilt cleanly and the app was smoke-tested against it.

| # | File | What it does | Verification shows |
| --- | --- | --- | --- |
| 0 | `reset/00_drop_everything.sql` | **Only to wipe an existing database.** Drops every HeyMey table, view, function and type in `public`, HeyMey's cron jobs and the post-images storage policy. Leaves Supabase's own schemas and the Vault secrets alone. Refuses to run until you edit its confirm line; read its header first. | every count `0` |
| 1 | `001_extensions.sql` | pgcrypto, pg_trgm, pg_cron, pg_net. | 4 extensions |
| 2 | `002_core_identity.sql` | Accounts, sign-in, roles, guardians, audit log, idempotency, rate limits, job queue. | `missing = 0` |
| 3 | `003_tracks_content.sql` | Exams, stages, papers, marking schemes, syllabus, topics, lessons, questions, review. | `missing = 0` |
| 4 | `004_learning.sql` | Lamps and mastery, practice, Exam Hall mocks, Expo Challenge, study plan, readiness. | `missing = 0` |
| 5 | `005_economy.sql` | Sparks and Points ledgers, XP, trophies, cosmetics, games, referrals. | `missing = 0` |
| 6 | `006_billing.sql` | Products, purchases, subscriptions, invoices, refunds, institutions, seats. | `missing = 0` |
| 7 | `007_social_feed.sql` | Feed, follows, squads and chat, moderation, support tickets. | `missing = 0` |
| 8 | `008_engagement.sql` | Notifications, Exam Alerts, focus and study rooms, live ops, analytics, AI. | `missing = 0` |
| 9 | `009_constraints_functions.sql` | What Prisma cannot express: partial unique indexes, check constraints, the append-only audit log trigger, the default-avatar trigger. | `7 / 4 / 3` |
| 10 | `010_papers_pipeline.sql` | Tables and views of the Python papers service (no Prisma model). | `missing = 0` |
| 11 | `011_auth_methods.sql` | Sign-in methods beyond email OTP: password credentials, passkeys (WebAuthn) and their challenges, per-provider daily email send counters. | `missing = 0` |
| 12 | `012_rls_grants.sql` | Row Level Security on every table, no rights for `anon` and `authenticated`, the private `post-images` bucket. | `tables_without_rls = 0`, `client_table_grants = 0` |
| 13 | `013_jobs_cron.sql` | The job functions and the 15 pg_cron schedules (API jobs and papers service). Needs the Vault secrets below to actually call anything. | `jobs = 15` and the secret names found |
| 14 | `014_seed_settings.sql` | Price list, runtime settings, trophies, Desk role permissions, the Expo Challenge season, nudge templates. | every count above 0 |
| 15 | `015_seed_tracks.sql` | The exam catalogue (52 tracks). | `missing = 0` |
| 16 | `016_seed_syllabus.sql` | Syllabus outlines, basics to exam practice (710 topics). | `missing = 0` |
| 17 | `017_seed_exam_patterns.sql` | Official exam patterns for five exams. Each applies only once that exam's "written / paper-1" paper exists (Desk, Tracks); run it again after creating them. | `patterns_in_place` of 5 |
| 18 | `018_seed_cosmetics.sql` | The cosmetics catalogue (avatars, frames, lamp skins, themes, map skins). Must exist before the first sign-up. | `missing = 0` |
| 19 | `019_seed_distracting_apps.sql` | Apps Focus offers to block, by category. | rows per category |
| 20 | `020_seed_paper_sources.sql` | Official sites the papers service may crawl, with the six priority sources. | `priority_sources = 6` |
| 21 | `021_receipts_and_prices.sql` | Only for a database built before 2 Dec 2026: receipt columns, new billing settings, prices from `docs/PRICING.md` (a price changed in Desk is kept). Harmless on a new build. | `receipt_columns = 3`, `receipt_settings = 5` |
| 22 | `022_papers_auto.sql` | Papers automation: `reviewState` and `autoCheckReasons` on `PaperDraftMeta` (auto-publish when `papers.auto_publish=1`), and the `PaperRun` log of daily runs. | `\d "PaperRun"` exists |
| 23 | `023_seed_eligibility_rules.sql` | Official age and qualification rules for 27 exams (TNPSC, UPSC CSE, SSC, IBPS, SBI, RBI, TN TET and TRB, CA, CMA), each with its notification link, so the eligibility check works. Exams without a rule show "Rules not added yet" in the app. Safe to run again. | `missing = 0` |
| 24 | `025_exam_papers_and_patterns.sql` | Exam Hall mock builder: topic prefixes per section, stages, papers and published marking schemes for the 17 exams of 017, clearly named practice patterns for other exams, and the daily `build-mocks` schedule. Run after 016 and 013. | `official = 17` |
| 25 | `052_r31_plan_limits.sql` | Free vs Pro limits as Desk settings (Plans and limits). Existing rows are never overwritten. Run after 014. | `limit_settings = 13` |
| 26 | `053_r31_mock_month_allowance.sql` | The free full mock allowance is per exam per IST month: adds the monthly setting, removes the weekly one. Old weekly rows are left alone. | `1` and `0` |
| 27 | `054_r31_ai_doubt_counter.sql` | The daily counter table for AI doubt help (free 3, Pro 25). | `1` and `0` |
| 55 | `055_flame_dash.sql` | Flame Dash (R31): the cached daily course per exam and day, one scored run per user per day, and the friends-board opt-in. RLS on, no app-role rights. | `tables_found = 3` |
| 56 | `056_flame_dash_settings.sql` | Desk settings for Flame Dash: finish Points (default 10, clamped 0 to 50) and the fewest questions needed (default 12). Keeps existing values. | 2 rows |

Run 012 again whenever a later file adds a table (it is safe to repeat).

## Before you start (once per project)

1. **Backup.** Supabase Free keeps no backups. Before step 0, dump the database with the session pooler URL and check
   the file opens (commands in the header of `reset/00_drop_everything.sql`). Keep a copy in Cloudflare R2.
2. **Pause writers.** Stop the API (Vercel) and the papers service (Render) from writing while you rebuild.
3. **Vault secrets** (they survive step 0; set them once if the project never had them). In the SQL editor:
   `select vault.create_secret('<random secret, 32+ chars>', 'jobs_secret');` (the same value as `JOBS_SECRET` on
   Vercel and Render), on staging also `select vault.create_secret('https://<staging api host>', 'jobs_base_url');`,
   and `select vault.create_secret('https://<papers service host>', 'papers_service_url');`. Never commit them.

## After the SQL: tell Prisma the schema is already there

The SQL built exactly what the baseline migration would build. Mark it applied, so `prisma migrate deploy` (CI, deploy)
does not try to create the tables again. From the repo root, with `DIRECT_URL` set to the project's **session pooler**
(port 5432) in your shell, never in a committed file:

```sh
pnpm --filter @heymey/db exec prisma migrate resolve --applied 20261205000000_baseline
pnpm --filter @heymey/db exec prisma migrate status          # "Database schema is up to date!"
```

## How to verify the whole build

1. Every file's verification `SELECT` showed the expected value (table above).
2. Prisma sees no difference except the papers-service tables, which have no Prisma model:

   ```sh
   pnpm --filter @heymey/db exec prisma migrate diff --from-config-datasource --to-schema prisma/schema --script
   ```

   The only statements printed must be `DROP TABLE` / `DROP CONSTRAINT` for the ten `Paper*` tables of file 010
   (`PaperSource`, `PaperCandidate`, `PaperFile`, `PaperJob`, `PaperPageText`, `PaperKeyEntry`, `PaperDraftMeta`,
   `PaperCrawlEvent`, `PaperUpload`, `PaperSvcCall`). Anything else means the database and the schema differ. Do not
   run that script; it only shows the difference.
3. In Table Editor every table shows "RLS enabled".
4. Smoke-test the app against the project: sign up, pick an exam, open the Study Map, open the Store.

## Changing the schema later

Expand, migrate, contract, as always. Edit `packages/db/prisma/schema/*.prisma`, then:

1. `pnpm --filter @heymey/db exec prisma migrate dev --name <change>` creates the next migration (local database).
2. `node tools/gen-supabase-sql.mjs` regenerates files 002-008, 011 and the baseline from the schema; `--check` fails when
   they are out of date. For a project that is already live, run the new migration's SQL in the editor (or let
   `prisma migrate deploy` run it from CI after a fresh backup); the regenerated files are for future clean builds.
3. Anything Prisma cannot express goes in `009_constraints_functions.sql` between the BASELINE markers.

Generated files: 002-008, 011 and the baseline (`tools/gen-supabase-sql.mjs`), 015 (`tools/gen-tracks-sql.mts`), 016
(`tools/gen-syllabi-v2.mjs`), 018 (`tools/gen-cosmetics-sql.mjs`), the SEED block of 020 (`python -m app.cli seed-sql`
in `services/papers`). Edit the source, not the output.

## What is not here

- Learner and staff data of any kind. The first Desk admin is a founder step after the build: edit the email in
  `manual/grant_staff.sql` and run it (it grants the role and writes an audit row); later staff are added in Desk.
- Lessons and questions: they come through the content pipeline (CLAUDE.md section 6) and Desk review, and only
  `verified` items reach learners.
- `legacy/` holds the old files 01-42, kept for history. Do not run them on a rebuilt project.
