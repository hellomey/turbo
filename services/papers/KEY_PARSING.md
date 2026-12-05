# Answer keys: reading and pairing

Answers are only ever read from an official key and never guessed. If a key or a pairing is not clear, the file is flagged
and left for a person. Code: `app/keyparse.py` (reading), `app/pairing.py` (which key belongs to which paper),
`app/jobs.py` (`run_parse`, `run_map`, `rekey`).

## Layouts read

A key PDF is turned into text (text layer, ruled tables, and OCR lines for scanned pages). A line counts only when the
whole line is key entries; headers, footers, page numbers, dates and notes are dropped.

| Layout | Example text |
| --- | --- |
| pairs, any separator, any number per line | `1 A`, `2. (b)`, `3) C`, `Q.4: d`, `Question 5 - (a)`, `6D`, `8-C` |
| several columns per row (row-major) | `1 A 26 C 51 B 76 D` |
| grid: numbers on one line, answers on the next | `Q.No 1 2 3 4 5 6` then `Ans B A D C A B` |
| digit answers 1-4 (5 = E) mapped to A-D | `12. 3` (only when the key has no letter answers, the question numbers run in a regular order, and they cover at least 70% of 1..max) |
| series in columns | `Q.No A B C D` then `1 B C A D` (one section per series) |
| series, part, section, paper headers | `Series B`, `Set-C`, `Part II`, `Paper 2` start a new section |
| numbering that restarts at 1 after five answers | starts a new section |
| cancelled, dropped, grace, multi-answer | `Q`, `*`, `ANNULLED`, `CANCELLED`, `DELETED`, `BONUS`, `ALL`, `A/B`, `A,C` are counted and never stored as an answer |

A number that gets two different answers inside one section is left out (and a third mention does not bring it back).
Two readings of the same PDF (text layer vs OCR vs tables) that disagree on more than 5% of shared numbers are not trusted.

The layouts above are modelled on the formats official bodies use. They were not checked against live PDFs in this
change: the build sandbox could not reach the official hosts (see "What is not done"). The tests use short synthetic
excerpts of question numbers and letters only.

## Flags on a key file (`PaperFile.flags`, set by the `parse` job)

| Flag | Meaning |
| --- | --- |
| `key_unreadable` | fewer than 5 clear answers, too many conflicts, digit answers with poor coverage, or two readings disagree. Nothing is stored for the key. |
| `key_reason:few_answers`, `key_reason:conflicts`, `key_reason:low_coverage` | why (shown together with `key_unreadable`) |
| `key_readings_disagree` | text layer, tables or OCR gave different answers |
| `key_has_cancelled` | some entries were cancelled/grace/multi and have no answer on purpose |
| `key_partial` | a long section answers under 90% of 1..max: some numbers are missing |
| `key_digits` | answers were digits mapped to letters |
| `key_series:AB..`, `key_series_columns` | the key has several series; the sections are in that order |
| `key_from_tables` | read from ruled tables because the plain text gave nothing |

## Pairing a paper with its key (`pairing.choose_key`)

Candidates are keys of the same exam code, the paper's year or no year at all, that have parsed answers. Then:

1. A key that states a different series, paper number, shift or date than the paper is dropped.
2. A key with no year needs a strong name match (score 0.5) and sets `key_year_unconfirmed`.
3. One key left and one paper (a Tamil and an English copy count once): paired, `key_paired_by_exam_and_year_only`.
4. One clear best key (lead of 0.15, or the only `final_key` among close ones, and a real name or attribute match): paired.
5. Several close keys that give identical answers where they overlap: paired with the fullest one, `key_paired_equivalent_keys`.
6. Anything else: `ambiguous_key`. No keys: `no_key`. Never paired when two keys could give different answers.

Series: when the key has several series and the paper's title names one of them, that series is used. If the paper does
not name a series, only numbers on which every series agrees get an answer (`key_series_unresolved` on the paper).

Why papers were stuck (found by reading the code, not yet re-measured on production): the old pairing needed the same
year on both files and a name match of 0.5 on file names only, so a key with no year or a different spelling gave
`no_key`; Tamil and English copies of one paper counted as two papers, which turned a single key into `ambiguous_key`; and
every unreadable key made its papers `no_key`.

## Re-queueing stuck files (`rekey`)

`POST /internal/jobs/rekey?limit=300&force=false` (same secrets as the other jobs: `x-heymey-jobs-secret` or
`x-heymey-papers-secret`). It parses nothing itself; it queues jobs the normal tick runs:

* scanned files stored while Tesseract was missing (`ocr_unavailable`): OCR, then parse;
* key files flagged `key_unreadable`: parse again (OCR first if the file is a scan with no OCR text yet), then map their papers;
* papers flagged `no_key` or `ambiguous_key`: map again.

Idempotent: job keys carry `PARSER_VERSION` (`app/keyparse.py`), so a second call queues nothing until the rules change.
Bump `PARSER_VERSION` after changing the reading or pairing rules and call it once. `force=true` adds today's date to
the keys to re-run anyway. Only drafts still `pending` get answers; reviewed drafts are not touched.

Trigger: run it once after deploying this change, with `curl -X POST -H "x-heymey-papers-secret: $SECRET"
"$URL/internal/jobs/rekey"`, then let the usual tick (pg_cron every 10 minutes, or the daily Action) work the queue.
To make it automatic, add one line before the tick loop in `.github/workflows/papers-daily.yml` (owned outside this
service, not changed here): `curl -fsS --max-time 60 -X POST -H "x-heymey-papers-secret: $SECRET" "$URL/internal/jobs/rekey"`.
It is cheap and does nothing when nothing is stuck. A Desk button only needs to call the same route with the service secret.

Check with `GET /internal/pipeline/status` (job and file counts) or the `PaperFile` flags above.

## What is not done

* Not verified on real official PDFs (hosts were blocked in the build sandbox). Run `python -m app.cli parse-key FILE.pdf` on a
  few real keys from each source and compare with the PDF before relying on a new layout.
* Hindi-only answer letters, keys that are images with no OCR text, and keys where answers sit in a column apart from numbers
  (numbers and answers extracted as two separate blocks) are not read: they stay `key_unreadable`.
* A key for several series with a paper that does not say its series gets answers only where all series agree.
* A key year that is wrong by one (a 2022 exam with a key dated 2023) is not paired.
