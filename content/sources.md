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
| https://www.icai.org/post/syllabus-nset-fnd , /syllabus-nset-intermediate , /syllabus-nset-final | ICAI new-scheme syllabus index pages for Foundation, Intermediate, Final | 2026-12-04 | Page read; links to the per-paper PDFs below |
| https://resource.cdn.icai.org/92167bos-aps5079-fnd-p1.pdf to ...92170...-fnd-p4.pdf | CA Foundation Papers 1 to 4 | 2026-12-04 | PDF text extracted |
| https://resource.cdn.icai.org/92175bos-aps5086-int-p1.pdf to ...92182bos-aps5086-int-p6b.pdf (8 files) | CA Intermediate Papers 1 to 6 (3 and 6 in two sections) | 2026-12-04 | PDF text extracted |
| https://resource.cdn.icai.org/92183bos-aps5087-final-p1.pdf to ...92189bos-aps5087-final-p6.pdf (7 files) | CA Final Papers 1 to 6 (5 in two parts) | 2026-12-04 | PDF text extracted |
| https://icsis3-console.icsi.edu:9002/icsi-prod/media/cms_uploads/icsi-new-syllabus-2022-9a82f048.pdf | ICSI Syllabus 2022: Executive and Professional papers, groups, chapters | 2026-12-04 | PDF text extracted; found via https://www.icsi.edu/api/pages/new-syllabus-2022/ |
| https://icsis3-console.icsi.edu:9002/icsi-prod/media/cms_uploads/restructured-syllabus-cseet-with-cover-7018cfdc.pdf | Restructured CSEET syllabus (from June 2026), mapped to cs-foundation | 2026-12-04 | PDF text extracted |
| https://tnpsc.gov.in/English/syllabus.html and the PDFs 497, 498, 495, 469, CCSE_Gr_IIA_583, 496 under /static_pdf/syllabus/ | TNPSC Group 1, 2, 2A, 4 prelims and mains units | 2026-12-04 | Page and PDF text extracted |
| https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_cgl_2025.pdf , Notice_of_adv_chsl_2025.pdf , Notice_of_adv_mts_2025.pdf , Notice_of_CTGD_2026.pdf | SSC CGL, CHSL, MTS, GD indicative syllabi and scheme | 2026-12-04 | PDF text extracted |
| https://www.ibps.in/wp-content/uploads/IBPS-POMT-XVI-IH-Eng-2026.pdf , IBPS-MAIN-PO-MT-XV-IH-Eng-2026.pdf , CRP-CSA-PRE-XVI-IH-Eng-2026.pdf | IBPS PO prelims and mains, Clerk prelims sections and question types | 2026-12-04 | PDF text extracted |
| https://cdnbbsr.s3waas.gov.in/s3443dec3062d0286986e21dc0631734c9/uploads/2026/05/202605111250310617.pdf | CTET September 2026 Information Bulletin, Appendix I syllabus | 2026-12-04 | PDF text extracted |
| https://trb.tn.gov.in/admin/pdf/3161601139TET%20PAPER-I%20Syllabus.pdf , .../2476896235TET%20PAPER-II%20SYLLABUS.pdf | TN TET Paper 1 and Paper 2 revised syllabus | 2026-12-04 | PDF text extracted (Tamil script parts not used) |

Not reachable on 2026-12-02 (to retry, or fetch through the papers service): upsc.gov.in notification PDFs (HTTP 403 to
automated clients), the ICAI Foundation scheme page (404), ICSI Syllabus 2022 page (empty body), icmai.in syllabus PDFs
(404 or empty), and the Wayback Machine (blocked for this client). Syllabus outlines and exam patterns for those bodies
stay `draft` with `verifiedBy` NULL until staff check them against the current official notification in Desk.

Update 2026-12-04 (R29): the ICAI Foundation scheme page is reachable under `/post/syllabus-nset-fnd`; the ICSI syllabus PDFs are on
`icsis3-console.icsi.edu:9002` (old `icsi.edu/media/...` links return 404); `upsc.gov.in` still returns 403 and the RRB sites time
out. Full list of gaps: `content/syllabus/MISSING.md`.

R30 additions (retrieved 2026-12-04, 1 request per second, generic crawler name; syllabus text extracted with pdftotext, headings only; held until a reviewer publishes):

| Source URL | Title | Retrieved | Notes |
| --- | --- | --- | --- |
| https://tnpsc.gov.in/static_pdf/syllabus/499_Group-1A%20mains.pdf , 507_Group_1B%20mains.pdf , 6_General%20Studies%20-%20Paper%20II_Comb.pdf , ...Paper%20%20III_Comb.pdf , English%20Syllabus%20Group%20VA.pdf | TNPSC Group 1A, 1B, 1C mains and Group 5A General English syllabi | 2026-12-04 | unit titles; 1A/1B/1C prelims compared with the Group 1 file (title lines differ only) |
| https://cdnbbsr.s3waas.gov.in/s3d1a21da7bca4abff8b0b61b87597de73/uploads/2025/12/ (7 PDFs listed on https://cuet.nta.nic.in/cuetug-2026-syllabus/) | NTA CUET (UG) 2026 syllabus: General Test, English, Physics, Chemistry, Biology, Mathematics | 2026-12-04 | unit and chapter headings |
| https://www.ugcnetonline.in/syllabus-new.php (showPdf.php?p1=NTA_All_R_Syllabus/...) | UGC NET Paper 1, Commerce, Computer Science, Education, Economics | 2026-12-04 | named in the NTA information bulletin (June 2025, section 2.3) as the place to download syllabi |

Not reachable or not located in R30: see content/syllabus/MISSING.md (NEET UG and JEE Main answer 403; NMC, GATE, CSIR NET, CAT, CLAT syllabus documents not found; UPSC not contacted again).
