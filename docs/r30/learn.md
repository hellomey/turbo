# R30 learn bolt

## Lit check
- Cause: a check needs 3 published questions for the topic; many topics only have in-review ones.
- `QuestionBank.pick` takes `allowPractice`. Lit, recall and relight draw published questions first, then top up from
  in-review questions of the same topic (never draft or retired). An in-review question with no answer key is skipped.
  Gold never uses them.
- The top-up questions carry `source.unverified`, so the check shows "Practice set, not official". Lamps still light;
  Gold and official claims stay with published items. Grading reads in-review versions only for questions the server issued.
- With fewer than 3 usable questions the app shows "We are still preparing questions for this topic" with
  "Read the lesson" and "Try another topic". Any other `CHECK_NOT_AVAILABLE` says the check opens after the lesson.
- Tests: `packages/domain/test/modules/question-bank-topup.spec.ts` (0, 1, 2, 3+ published, top-up, keyless, grading, Gold), and a widget test in `practice_test.dart`.

## Goal prompt
The plan-setup screen opened after every sign-in because onboarding marked it pending on any "done". It is now pending only
when this phone created the account (`OnboardingController.newAccount`). Plan setup has a "Set later" action. The daily
goal itself already lives on the account (default 600 minutes).

## Study time
Session cap, daily goal cap and room cap are 15 hours (900 minutes). Room presets 1h, 2h, 4h, 8h, 12h plus Custom slider.
Contract bounds changed (`StartFocusBody`, `FocusGoalBody`, `CreateRoomBody`); `hm_api` regenerated.

## One Study screen
`FocusHome` is titled "Study" with a Solo timer / Study room switch. The room side is `RoomsPanel(inline: true)`
(start, join with code, open rooms) plus a link to squads and the hours board. The Home shortcut is an icon-only button
with a "Study" tooltip and keeps hide-on-scroll.

## Today
"More for today" opens the first time Today opens each day (phone day, `todayMoreOpenProvider`), then rests as a summary line.

## Study Map screens
Practice, Relight, Mistakes and PYQ lists use the same page padding (lg sides, xl bottom).

## Help images
Only the private `help-images` bucket is in place (SQL 047). Upload tickets, the ticket-image table, the device
compression and Desk display are not built yet.

## Goldens
Changed: practice, relight, mistakes, pyq vault (padding). New states without goldens: check "preparing", Study room mode.
