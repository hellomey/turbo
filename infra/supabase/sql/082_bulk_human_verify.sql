-- 082_bulk_human_verify: marks content as HUMAN VERIFIED in bulk, for every exam. Run it ONLY because you (the founder) have checked
-- the content in Desk. It does exactly what Desk's "Verify" does: the item becomes published and its reviewer is set. A question or lesson with a
-- reviewer shows without the "Practice set, not official" label, and Gold checks use it. Safe to run again.
--
-- STEP 0: put your own sign-in email in the line marked  <<< EDIT. The reviewer recorded on every item is that account (it must exist).
-- RUN IT IN THREE PASTES, in this order: (A) preview, (B) the verify transaction, (C) the check. Staging first if you have it; on production
-- take a fresh backup first (run the db-backup workflow).
--
-- What is NOT verified, even if you run this (listed in section A2 so you can fix them in Desk):
--   - a question with no correct answer, fewer than 2 options, an empty stem or an empty explanation
--   - a question with an open report ("received" or "triaged") from a learner
--   - anything already retired or still a draft
--   - a lesson with an empty body
-- Everything this file changes carries the note "bulk-082 was=<old status>", so the undo at the bottom can put exactly this batch back.

-- ===================== A. PREVIEW (read only) =====================
-- A1. Counts per exam (a shared topic counts under each exam that tests it, so the rows add up to more than the totals)
WITH eligible_q AS (
  SELECT q."id", q."topicId", q."status", v."reviewedBy"
  FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  WHERE q."status" IN ('in_review', 'published')
    AND (q."status" = 'in_review' OR v."reviewedBy" IS NULL)
    AND coalesce(array_length(v."correctOptionIds", 1), 0) >= 1
    AND jsonb_array_length(v."options") >= 2
    AND length(btrim(v."stem")) > 0 AND length(btrim(v."explanationMarkdown")) > 0
    AND NOT EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = q."id" AND r."status" IN ('received', 'triaged'))
), eligible_l AS (
  SELECT l."id", l."topicId" FROM "Lesson" l
  WHERE l."status" IN ('in_review', 'published') AND (l."status" = 'in_review' OR l."reviewedBy" IS NULL) AND length(btrim(l."bodyMarkdown")) > 0
)
SELECT x."examCode",
       count(DISTINCT eq."id") AS questions_to_verify,
       count(DISTINCT el."id") AS lessons_to_verify
FROM "TopicExamTag" x
LEFT JOIN eligible_q eq ON eq."topicId" = x."topicId"
LEFT JOIN eligible_l el ON el."topicId" = x."topicId"
GROUP BY x."examCode" ORDER BY x."examCode";

-- A2. Held back (these stay as they are): count per reason
SELECT reason, count(*) AS questions FROM (
  SELECT CASE
    WHEN coalesce(array_length(v."correctOptionIds", 1), 0) = 0 THEN 'no correct answer'
    WHEN jsonb_array_length(v."options") < 2 THEN 'fewer than 2 options'
    WHEN length(btrim(v."stem")) = 0 THEN 'empty stem'
    WHEN length(btrim(v."explanationMarkdown")) = 0 THEN 'empty explanation'
    WHEN EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = q."id" AND r."status" IN ('received', 'triaged')) THEN 'open learner report'
  END AS reason
  FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  WHERE q."status" IN ('in_review', 'published') AND (q."status" = 'in_review' OR v."reviewedBy" IS NULL)
) s WHERE reason IS NOT NULL GROUP BY reason ORDER BY reason;

-- ===================== B. VERIFY (one transaction) =====================
BEGIN;

CREATE TEMP TABLE _reviewer ON COMMIT DROP AS
  SELECT "id" FROM "User" WHERE "email" = lower(btrim('PUT-YOUR-SIGN-IN-EMAIL-HERE')); -- <<< EDIT (between the quotes)

DO $$
BEGIN
  IF (SELECT count(*) FROM _reviewer) <> 1 THEN
    RAISE EXCEPTION 'reviewer not found: edit the email on the line marked EDIT, then run section B again';
  END IF;
END $$;

-- Pick the batch once, so every table below changes the same items (and the undo can find exactly them).
CREATE TEMP TABLE _q ON COMMIT DROP AS
  SELECT q."id", q."status" AS was
  FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  WHERE q."status" IN ('in_review', 'published') AND (q."status" = 'in_review' OR v."reviewedBy" IS NULL)
    AND coalesce(array_length(v."correctOptionIds", 1), 0) >= 1
    AND jsonb_array_length(v."options") >= 2
    AND length(btrim(v."stem")) > 0 AND length(btrim(v."explanationMarkdown")) > 0
    AND NOT EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = q."id" AND r."status" IN ('received', 'triaged'))
    AND (q."reviewNote" IS NULL OR q."reviewNote" NOT LIKE 'bulk-082%');

CREATE TEMP TABLE _l ON COMMIT DROP AS
  SELECT l."id", l."status" AS was FROM "Lesson" l
  WHERE l."status" IN ('in_review', 'published') AND (l."status" = 'in_review' OR l."reviewedBy" IS NULL)
    AND length(btrim(l."bodyMarkdown")) > 0 AND (l."reviewNote" IS NULL OR l."reviewNote" NOT LIKE 'bulk-082%');

UPDATE "QuestionVersion" v
SET "status" = 'published', "reviewedBy" = (SELECT "id" FROM _reviewer), "publishedAt" = coalesce(v."publishedAt", now())
FROM "Question" q JOIN _q ON _q."id" = q."id"
WHERE v."questionId" = q."id" AND v."version" = q."currentVersion";

UPDATE "Question" q
SET "reviewNote" = 'bulk-082 was=' || _q.was || coalesce(' | ' || q."reviewNote", ''), "status" = 'published'
FROM _q WHERE _q."id" = q."id";

UPDATE "Lesson" l
SET "reviewNote" = 'bulk-082 was=' || _l.was || coalesce(' | ' || l."reviewNote", ''),
    "status" = 'published', "reviewedBy" = (SELECT "id" FROM _reviewer), "publishedAt" = coalesce(l."publishedAt", now()), "updatedAt" = now()
FROM _l WHERE _l."id" = l."id";

COMMIT;

-- ===================== C. CHECK =====================
SELECT (SELECT count(*) FROM "Question" WHERE "reviewNote" LIKE 'bulk-082%') AS questions_verified_by_082,
       (SELECT count(*) FROM "Lesson" WHERE "reviewNote" LIKE 'bulk-082%') AS lessons_verified_by_082,
       (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
         WHERE q."status" = 'published' AND v."reviewedBy" IS NULL) AS questions_still_labelled_unofficial,
       (SELECT count(*) FROM "Lesson" WHERE "status" = 'published' AND "reviewedBy" IS NULL) AS lessons_still_unverified;

-- ===================== UNDO (remove the leading dashes and run) =====================
-- Puts exactly this batch back to what it was (in review, or published but unverified) and clears the reviewer.
-- BEGIN;
-- UPDATE "QuestionVersion" v SET "reviewedBy" = NULL, "status" = CASE WHEN q."reviewNote" LIKE 'bulk-082 was=in_review%' THEN 'in_review' ELSE 'published' END,
--        "publishedAt" = CASE WHEN q."reviewNote" LIKE 'bulk-082 was=in_review%' THEN NULL ELSE v."publishedAt" END
--   FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."reviewNote" LIKE 'bulk-082%';
-- UPDATE "Question" SET "status" = CASE WHEN "reviewNote" LIKE 'bulk-082 was=in_review%' THEN 'in_review' ELSE 'published' END,
--        "reviewNote" = nullif(regexp_replace("reviewNote", '^bulk-082 was=\w+( \| )?', ''), '') WHERE "reviewNote" LIKE 'bulk-082%';
-- UPDATE "Lesson" SET "reviewedBy" = NULL, "status" = CASE WHEN "reviewNote" LIKE 'bulk-082 was=in_review%' THEN 'in_review' ELSE 'published' END,
--        "publishedAt" = CASE WHEN "reviewNote" LIKE 'bulk-082 was=in_review%' THEN NULL ELSE "publishedAt" END, "updatedAt" = now(),
--        "reviewNote" = nullif(regexp_replace("reviewNote", '^bulk-082 was=\w+( \| )?', ''), '') WHERE "reviewNote" LIKE 'bulk-082%';
-- COMMIT;
