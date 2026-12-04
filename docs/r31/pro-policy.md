# Free vs Pro policy (R31)

Free users get real value, not everything. Limits start after a level gate. Pro removes them. Every number below is a
Desk setting (Admin > Settings > Plans and limits), seeded by `infra/supabase/sql/052_r31_plan_limits.sql` (also in 014 for
a clean rebuild). Changes take effect within a minute, with no release.

Code: pure rules in `packages/domain/src/modules/billing/domain/limits.ts`; use case in
`billing/application/limits-service.ts`; route `GET /v1/me/limits`; the Flutter pieces are in
`dart/hm_features/lib/src/limits/`.

## Free never loses

Study Map, text lessons, the daily practice allowance, focus timer, plan, mates and the feed. Nothing already earned is
taken away. After a downgrade all data stays; limits only gate new use.

## Settings

| Key | Default | Meaning |
| --- | --- | --- |
| `limits.level_gate` | 10 | Last level with the larger free daily practice allowance. |
| `limits.practice_daily_early` | 30 | Free practice questions per IST day, level 1 up to the gate. |
| `limits.practice_daily_later` | 15 | Free practice questions per IST day from the next level. Pro: no limit. |
| `limits.tracks_free` | 1 | Exams a free learner can follow. |
| `limits.tracks_pro` | 3 | Exams a Pro learner can follow. |
| `exam_hall.free_full_mocks_per_week` | 1 | Existing key. Free full mocks per IST week (see "Not yet monthly"). |
| `limits.free_pyq_years` | 2 | Latest paper years open for free. Pro: all years with explanations. |
| `limits.mistakes_free` | 20 | Latest mistakes a free learner can open. Older ones are kept. Pro: all. |
| `limits.ai_doubt_free` | 3 | AI doubt help questions per day, free. |
| `limits.ai_doubt_pro` | 25 | AI doubt help questions per day, Pro. |
| `limits.squad_size_free` | 10 | Squad members, free. |
| `limits.squad_size_pro` | 50 | Squad members, Pro. |

Pro-only (no number): readiness trend and weak-topic breakdown, full Sunday Report, full study statistics, Lesson Listen
(audio), post impressions for the author, section-wise mock report with time analysis and percentile.

## Where each limit is enforced today

| Feature | Enforced | Where |
| --- | --- | --- |
| Practice daily cap, level aware | yes | `practice` via `PracticeLimitsPort`; error `PRACTICE_DAILY_LIMIT` (existing, the app already handles it) |
| Mistakes: latest 20 for free | yes | `practice.listMistakes` |
| Mocks | yes, weekly | `exam-hall` (existing) |
| PYQ years: latest 2 free | yes | `practice/domain/pyq.ts`, constant 2 |
| Readiness trend, Sunday Report, stats | existing Pro checks | `readiness`, `practice.trend` |
| Tracks, AI doubt, squad size | policy and `/v1/me/limits` only | see "Not done" |

The structured error for new gates is `LIMIT_REACHED` (HTTP 429) with details
`{ feature, limit, used, resetsAt, proFeature }`; `LimitsService.assertWithin(userId, feature)` throws it.

## Not done in this bolt

- Mocks are still counted per IST week, not per month; moving them needs the exam-hall allowance rows and the
  `weekStart` contract field changed together.
- AI doubt help has no route yet, so its counter reads 0 and `assertWithin("ai_doubt")` is ready for it.
- `limits.free_pyq_years`, `limits.tracks_*` and `limits.squad_size_*` are settings and appear in `/v1/me/limits` (tracks),
  but the PYQ, track-add and squad-create code still use their built-in values.
