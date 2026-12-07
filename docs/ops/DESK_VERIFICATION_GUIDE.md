# Desk verification guide for the Ops team

Written for: HeyMey Ops and Review staff who check content before learners rely on it.
Desk is at `desk.heymey.app`. Sign in with your staff account and your authenticator code (TOTP). Roles: **OPS** and **ADMIN**
can publish topics and papers; only **ADMIN** can publish lessons and questions in bulk. If a button is missing, your role
does not allow it. Ask an ADMIN.

## Ground rules (read once)

1. **Verified means a person checked it against an official source.** Nothing is verified today. Every question shows the label
   "Practice set, not official" until a reviewer approves it.
2. **Allowed sources only:** official exam bodies (tnpsc.gov.in, upsc.gov.in, ssc.gov.in, ibps.in, icai.org, icsi.edu, nta.ac.in, state
   PSCs), government textbooks (NCERT, Samacheer Kalvi), PIB and Gazette. Never confirm an answer from a coaching site, an app,
   YouTube or a Telegram PDF.
3. **If you cannot trace it to an allowed source, reject it** (or mark Needs changes). Do not guess.
4. Bulk actions are undoable in **Ops, Automation log**. Use a dry run first, spot-check, then publish.
5. Work in this order for each exam: **syllabus, lessons, questions, past papers, mock.**

## Order of exams

CA, CS, TNPSC, UPSC, TET, TRB. Status per exam is in `docs/content/PRIORITY_EXAMS_READINESS.md`. UPSC and TRB cannot go live
until their official syllabus exists, so start with CA, CS, TNPSC and TET.

## Step 1: Check the syllabus (Ops, Tracks and Content coverage)

1. **Ops, Tracks:** open the exam, then each subject. Open the subject's `source_url` and compare the unit list with the official
   syllabus: no missing unit, no extra unit, same order (basic to advanced).
2. **Ops, Content coverage:** the table lists, per exam, topics, topics with lessons, topics with 3 or more published questions,
   items in review and live past-paper questions, sorted by biggest gap. Use it as your to-do list.
3. When a subject matches, use **Publish held topics** for that exam. It shows a dry-run count first. Tick the confirmation box
   only after you have compared the syllabus.

## Step 2: Check lessons (Review)

For a sample of at least 10 lessons per exam, and every lesson with dates, amounts, section numbers or statute names:

- Is every fact correct against the official source? (CA and CS: statute and section numbers, rates, limits. TNPSC: dates and
  government orders.)
- Is the lesson original text, not copied? Textbook references must say where it was written from.
- Does it match its topic and level (basic, core, advanced)?
- Spelling, plain English, no filler.

Then **Approve** (publishes) or **Needs changes** with a short reason, or **Reject**.

## Step 3: Check questions (Review, Question bank and Draft questions)

For each question in your sample (at least 20 per exam, plus all hard-difficulty ones):

- **The marked answer is correct** and the other options are wrong. Check against the official source or key.
- Exactly one best answer, no ambiguity, options not obviously silly.
- The **explanation** is correct and says why.
- Difficulty is reasonable. The topic tag is right.
- Images or tables (if any) load and are readable.

Actions: **Approve**, **Needs changes**, **Reject**, or **Edit** then approve. Items from the bulk "Publish questions" button stay labelled
"Practice set, not official" because no named reviewer approved them. Approving a question one by one records you as the reviewer.

**Reports of mistakes** (Correction log): learners can report a question. Open each report, **Confirm mistake** to send the question
back to review, or dismiss it with a reason. Two reports on an auto-published question send it back to the manual queue.

## Step 4: Check past papers (Ops, Papers and Paper questions)

1. **Papers sources** and **Paper coverage:** see which exams have official papers and which are missing.
2. **Paper questions:** filter **Auto-checked**. Open a few, compare with the official PDF and the official answer key (question
   text, options, answer, image). If they match, **Approve all auto-checked** (it repeats in chunks of 100 and shows progress).
3. A paper question with **no official answer key never auto-approves.** A person must find the official key or leave it.
4. UPSC Mains and other descriptive papers appear as read-only question papers, not as phone mocks.

## Step 5: Check mocks (Ops, Mocks)

- Duration, number of questions, sections, marks and **negative marking** must match the official pattern of that exam
  (for example TNPSC: 180 minutes, no negative marking; UPSC GS Paper I: 120 minutes, one third negative marking).
- A track goes live only with its syllabus **and one full verified mock**.

## Step 6: Exam alerts and exam changes

- **Exam changes to approve:** the watcher flagged an official page that changed. Open the official link, confirm the new date or
  rule, then **Approve and publish** or **Reject this change**.
- **Alerts waiting approval:** check the date, the exam name and the official link before **Publish**.

## Step 7: Watch the Automation log

**Ops, Automation log** lists every bulk step with who did it. After any bulk action, open the entry and spot-check three items.
**Undo** reverses a whole chunk. Do not leave bulk changes unchecked overnight.

## Quick acceptance checklist per exam (copy into your sheet)

| Check | Pass |
| --- | --- |
| Syllabus matches the official document, nothing missing | |
| 10 lessons checked, facts correct | |
| 20 questions checked, answers and explanations correct | |
| Correction log reviewed, no open confirmed mistakes | |
| Past papers approved only with the official key | |
| One full mock with the official pattern | |
| Content coverage shows no topic with fewer than 3 published questions | |
| Learner check (below) done | |

## Learner check on a real phone

Create a test learner for the exam and confirm: the Study Map shows only that exam's topics, a lesson opens, a Lit check passes and
Mey walks to the next lamp, practice and a mock run, and nothing from another exam appears. Record the date, the app version
and the result.

## Sign-off

An exam is **ready** only when every row above passes and an ADMIN signs it off. Until then keep the "Practice set, not official"
label. Report problems to the founder with the exam, the item id and a screenshot.
