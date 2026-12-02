# Content sources

Every official document the content pipeline reads, with the date it was retrieved. Only allowed sources (CLAUDE.md
section 6). Raw copies live in `content/raw/` (git-ignored), never in git.

| Source | Used for | Retrieved | Read how |
| --- | --- | --- | --- |
| https://tnpsc.gov.in/english/syllabus.html | Index of TNPSC syllabus PDFs | 2026-12-02 | Page read |
| https://tnpsc.gov.in/static_pdf/syllabus/496_Group%20IV%20Syllabus.pdf | Group 4 units and question counts (code 496, dated 12.12.2024) | 2026-12-02 | PDF text extracted |
| https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf | Group 2 and 2A prelims units, counts and General English units (code 495, dated 12.12.2024) | 2026-12-02 | PDF text extracted |
| https://tnpsc.gov.in/static_pdf/syllabus/497_group%201%20preliminary%20syllabus.pdf | Group 1 prelims units and counts (code 497) | 2026-12-02 | PDF text extracted |
| https://www.trb.tn.gov.in/ | TN TET and TRB notices (revised TNTET syllabus listed 27 Oct 2026) | 2026-12-02 | Page read; syllabus PDF not yet extracted |
| https://ugcnet.nta.ac.in/ , https://csirnet.nta.ac.in/ | CBT mode; information bulletins listed | 2026-12-02 | Page read; bulletins not yet extracted |
| https://icmai.in/ (search result for the CMA Syllabus 2022 PDF) | CMA Foundation Paper 1 name and module weights | 2026-12-02 | Search summary only; PDF returned 404 |

Not reachable on 2026-12-02 (to retry, or fetch through the papers service): upsc.gov.in notification PDFs (HTTP 403 to
automated clients), the ICAI Foundation scheme page (404), ICSI Syllabus 2022 page (empty body), icmai.in syllabus PDFs
(404 or empty), and the Wayback Machine (blocked for this client). Syllabus outlines and exam patterns for those bodies
stay `draft` with `verifiedBy` NULL until staff check them against the current official notification in Desk.
