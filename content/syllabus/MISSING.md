# Missing or partial syllabus sources (R29)

Checked on 2026-12-04 at 1 request per second with a generic crawler name. Nothing below was guessed or filled from
coaching sites. Retry owner: Thedal (search). Where a human download unblocks it, say so.

## Not reachable

| Exam | What is missing | Why | To unblock |
| --- | --- | --- | --- |
| UPSC Civil Services (upsc-cse) | Prelims GS Paper 1 and CSAT Paper 2 units, Mains Papers A and B, Essay, GS I to IV, the list of optional subjects and their syllabi | `upsc.gov.in` answers every automated request, including `robots.txt` and the notice PDFs, with HTTP 403 Access Denied. Not worked around. `upsconline.gov.in` and `dopt.gov.in` home pages carry no syllabus. | A person downloads the current Civil Services notice PDF into `content/raw/` (git-ignored), or the founder approves fetching through the papers service. |
| NDA, CDS, AFCAT (`nda`, `cds`, `afcat`) | all syllabi | NDA and CDS are on `upsc.gov.in` (403). AFCAT not attempted this round. | Same as above. |
| RRB NTPC, Group D, ALP (`rrb-ntpc`, `rrb-group-d`, `rrb-alp`) | all syllabi | `rrbcdg.gov.in`, `rrbchennai.gov.in` and `rrbahmedabad.gov.in` time out or refuse the connection from this client. `indianrailways.gov.in` is reachable but hosts no CEN syllabus. | Retry from another network, or a human saves the CEN notice PDFs. |
| SBI PO and Clerk, RBI Grade B and Assistant (`sbi-po`, `sbi-clerk`, `rbi-grade-b`, `rbi-assistant`) | sections and topics | Only the current-openings page was found; no information handout PDF was located on `sbi.co.in` or `rbi.org.in` this round. | Locate the handout URL and add it to `data-govt.mjs`. |

## Reached, but only partly captured

| Exam | Captured | Not captured |
| --- | --- | --- |
| CA (ICAI) | Foundation, Intermediate and Final, every paper, chapter level, from the ICAI syllabus PDFs. | ICAI changes inclusions and exclusions every year by Study Guidelines and Annual Finance Act notes; those are not applied. Reviewers must check the applicable attempt. |
| CS (ICSI) | Restructured CSEET (as `cs-foundation`), Executive Groups 1 and 2, Professional Group 1 Papers 1 to 3 and Group 2 Papers 5 and 6, chapter level, from ICSI Syllabus 2022 and the CSEET syllabus. Lessons the syllabus marks as deleted from the Executive Programme are left out and named in each subject's `notes`. | The 11 elective papers (Paper 4.1 to 4.6, 7.1 to 7.5) are at paper and part level only; their chapters are in the same PDF and are queued. The older CSEET format (Legal Aptitude, Logical Reasoning, Current Affairs) is superseded from June 2026 and is not written. ICSI's old `icsi.edu/media/...` links now return 404; the files were found through the site's new page API. The Executive and Professional syllabus has a "Syllabus 2027" exposure draft; it is a draft and is not used. |
| TNPSC | Group 1 prelims and mains Papers 2 to 4, Group 2 prelims and mains, Group 2A prelims and mains, Group 4 (SSLC) General Studies, Aptitude and Reasoning, Tamil units. Prelims General Studies is cluster level; mains and Group 4 General Studies are unit level only. | Group 1 mains Paper 1 and the Tamil Eligibility Tests (Tamil-script PDFs, legacy-font text is not machine readable). Group 2 and 2A Part C General Tamil unit titles (same reason). Tamil-script sub-topic detail inside Group 4 Part C. Group 3, 5A, 7, 8, CTSE and Group 1A to 1C, VI, VA rows exist in the catalogue; their syllabi were not extracted. VAO: TNPSC publishes no separate VAO syllabus (it is Group 4), so no VAO subject exists. |
| SSC | CGL (Tier 1 and Tier 2, Statistics), CHSL (Tier 1 and Tier 2), MTS and Havaldar, Constable GD, from the exam notices' indicative syllabi. Shared blocks are written once. | CPO, JE, Stenographer, Selection Post, CAPF. The static scheme PDFs `MTS.pdf` and `GD.pdf` do not exist (404); the notices were used instead. CHSL Tier 2 skill and typing tests are not syllabus topics and are not listed. |
| IBPS | PO prelims and mains, Clerk (CSA) prelims, from the information handouts. IBPS publishes sections and sample question types, not a chapter-wise syllabus, so topics are section level. | Clerk mains handout, IBPS RRB (Officer Scale and Office Assistant), IBPS SO. |
| CTET | Paper 1 and Paper 2, every subject, from the September 2026 Information Bulletin (Appendix I). | Class-wise detail ("refer to NCERT syllabus and textbooks") is outside the bulletin. |
| TN TET (TRB) | Paper 1 and Paper 2 Child Development and Pedagogy units; subject blocks at subject level from the 27 Oct 2026 revised syllabus PDFs. | Class-wise Language, Mathematics, Science, Social Science and EVS detail inside the two PDFs. |
| TRB PG Assistant, BT and SGT, Polytechnic, Special Teachers (`tn-trb-pg`, `tn-trb-bt`, `tn-trb-poly`) | nothing | The SGT and BT syllabus is a bilingual gazette in a legacy Tamil font (text unreadable). The PG Assistant syllabus is 15 per-subject PDFs listed on the TRB site and not yet fetched. |

## Not started this round (catalogue tracks with no official-source rewrite yet)

Other state PSCs (KPSC, Kerala PSC, APPSC, TGPSC, MPSC, UPPSC, BPSC, RPSC, WBPSC, MPPSC), judicial services, CMA, UGC NET, CSIR
NET, GATE, CAT, school boards (Samacheer Kalvi and others), JEE, NEET, CUET, CLAT, ACCA, study-abroad tests. They keep their earlier
draft outlines (`full-*.yaml`, `v2-*.yaml`) until their official documents are read. Boards and entrance exams also need the
guardian flow decisions in CLAUDE.md section 5 before they go live.

## Review notes

- Everything written here is `in_review`. Desk Review verifies each paper against its `source_url` before it reaches learners.
- The older outlines (`full-*`, `v2-*`) remain and overlap; see `README-r29.md` for the retirement statement in SQL 035.
- One site oddity worth a human look: the ICSI home page now serves a single-page app whose page text comes from `/api/pages/<slug>/`.
  The documents themselves are on `icsis3-console.icsi.edu:9002`. They were fetched over TLS with normal certificate checks.
