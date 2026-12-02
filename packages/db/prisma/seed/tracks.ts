// Exam catalogue for plan v2 (D-2026-11-30-01): every exam HeyMey covers, grouped by category.
// Only facts that are easy to check are stored here: the exam's name, who conducts it, its official website, and
// whether most learners are under 18. Exam patterns are filled ONLY where they are stable and well known; everything
// else is null until Ops copies it from the current official notification in Desk (Tracks). No eligibility rules
// here: those are entered per notification and human-checked. Idempotent upserts by code. Safe for production:
// existing TNPSC rows keep their pattern and status; this seeder never touches eligibility rules or content.
import type { PrismaClient } from "@heymey/db";

type Category = "school" | "entrance" | "university" | "government" | "professional" | "others";

interface Track {
  code: string;
  name: string;
  category: Category;
  conductingBody: string;
  level: "state" | "central";
  minQualification: "sslc" | "hsc" | "iti" | "diploma" | "degree" | "pg";
  audience: "adult" | "minor";
  officialUrl: string;
  /** The body's official notifications page (checked live on 2026-12-02). Exam details still come from each notification. */
  notificationUrl?: string;
  description: string;
  pattern?: { mode: "omr" | "cbt"; questions: number; minutes: number; negative: boolean };
}

const VERIFY = "Exam details on HeyMey are being checked against the official notification; always confirm on the official website.";

export const TRACKS: Track[] = [
  // ---------------------------------------------------------------- school (under 18: guardian consent first)
  { code: "school-primary", name: "Primary School (Class 1-5)", category: "school", conductingBody: "State boards and CBSE", level: "state", minQualification: "sslc", audience: "minor", officialUrl: "https://ncert.nic.in/", description: "Reading, maths and environmental studies for Classes 1 to 5." },
  { code: "school-middle", name: "Middle School (Class 6-8)", category: "school", conductingBody: "State boards and CBSE", level: "state", minQualification: "sslc", audience: "minor", officialUrl: "https://ncert.nic.in/", description: "Maths, science, social science and languages for Classes 6 to 8." },
  { code: "school-board-10", name: "Class 9-10 (Board Exams)", category: "school", conductingBody: "State boards and CBSE", level: "state", minQualification: "sslc", audience: "minor", officialUrl: "https://ncert.nic.in/", description: "Board exam preparation for Classes 9 and 10." },
  { code: "school-12-science", name: "Class 11-12 (Science)", category: "school", conductingBody: "State boards and CBSE", level: "state", minQualification: "sslc", audience: "minor", officialUrl: "https://ncert.nic.in/", description: "Physics, chemistry, maths and biology for Classes 11 and 12." },
  { code: "school-12-commerce", name: "Class 11-12 (Commerce and all streams)", category: "school", conductingBody: "State boards and CBSE", level: "state", minQualification: "sslc", audience: "minor", officialUrl: "https://ncert.nic.in/", description: "Accountancy, business studies and economics for Classes 11 and 12." },
  { code: "school-12-arts", name: "Class 11-12 (Arts and Humanities)", category: "school", conductingBody: "State boards and CBSE", level: "state", minQualification: "sslc", audience: "minor", officialUrl: "https://ncert.nic.in/", description: "History, political science, geography and more for Classes 11 and 12." },

  // ---------------------------------------------------------------- entrance
  { code: "jee", name: "JEE Main and Advanced", category: "entrance", conductingBody: "NTA / IITs", level: "central", minQualification: "hsc", audience: "minor", officialUrl: "https://jeemain.nta.nic.in/", description: "Engineering entrance for NITs, IIITs and the IITs." },
  { code: "neet-ug", name: "NEET UG", category: "entrance", conductingBody: "NTA", level: "central", minQualification: "hsc", audience: "minor", officialUrl: "https://neet.nta.nic.in/", description: "Medical entrance for MBBS, BDS and allied courses." },
  { code: "jee-repeater", name: "JEE Dropper (Repeater)", category: "entrance", conductingBody: "NTA / IITs", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://jeemain.nta.nic.in/", description: "A focused second attempt at JEE after Class 12." },
  { code: "neet-repeater", name: "NEET Dropper (Repeater)", category: "entrance", conductingBody: "NTA", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://neet.nta.nic.in/", description: "A focused second attempt at NEET UG after Class 12." },
  { code: "cuet-ug", name: "CUET UG", category: "entrance", conductingBody: "NTA", level: "central", minQualification: "hsc", audience: "minor", officialUrl: "https://cuet.nta.nic.in/", description: "Common entrance for central and participating universities." },
  { code: "clat", name: "CLAT (Law Entrance)", category: "entrance", conductingBody: "Consortium of NLUs", level: "central", minQualification: "hsc", audience: "minor", officialUrl: "https://consortiumofnlus.ac.in/", description: "Entrance to the National Law Universities." },
  { code: "nda", name: "NDA (Defence Entrance)", category: "entrance", conductingBody: "UPSC", level: "central", minQualification: "hsc", audience: "minor", officialUrl: "https://upsc.gov.in/", description: "National Defence Academy and Naval Academy entrance." },

  // ---------------------------------------------------------------- university
  { code: "ug-college", name: "Undergraduate (College and Diploma)", category: "university", conductingBody: "Universities", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.ugc.gov.in/", description: "Semester exams and core subjects for degree and diploma students." },
  { code: "pg-masters", name: "Postgraduate (Masters and PhD)", category: "university", conductingBody: "Universities", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.ugc.gov.in/", description: "Masters coursework and PhD entrance preparation." },
  { code: "gate", name: "GATE (M.Tech and PSU)", category: "university", conductingBody: "IISc and IITs", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://gate2026.iitg.ac.in/", description: "Graduate Aptitude Test in Engineering for M.Tech admissions and PSU jobs." },
  { code: "cat", name: "CAT (MBA Entrance)", category: "university", conductingBody: "IIMs", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://iimcat.ac.in/", description: "Common Admission Test for the IIMs and other B-schools." },
  { code: "placements", name: "Placements (Coding Interviews)", category: "university", conductingBody: "Self-paced", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.ugc.gov.in/", description: "Aptitude, coding and interview preparation for campus placements." },

  // ---------------------------------------------------------------- government
  { code: "upsc-cse", name: "UPSC Civil Services (IAS)", category: "government", conductingBody: "UPSC", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://upsc.gov.in/", description: "Civil Services Examination: Prelims, Mains and Personality Test.", pattern: { mode: "omr", questions: 100, minutes: 120, negative: true } },
  { code: "ssc-cgl", name: "SSC CGL", category: "government", conductingBody: "SSC", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://ssc.gov.in/", description: "Combined Graduate Level exam for central government Group B and C posts.", pattern: { mode: "cbt", questions: 100, minutes: 60, negative: true } },
  { code: "ssc-gd", name: "SSC GD Constable", category: "government", conductingBody: "SSC", level: "central", minQualification: "sslc", audience: "adult", officialUrl: "https://ssc.gov.in/", description: "Constable (General Duty) in the central armed police forces." },
  { code: "ibps-po", name: "Banking: IBPS PO", category: "government", conductingBody: "IBPS", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.ibps.in/", description: "Probationary Officers in public sector banks.", pattern: { mode: "cbt", questions: 100, minutes: 60, negative: true } },
  { code: "ibps-clerk", name: "Banking: IBPS Clerk", category: "government", conductingBody: "IBPS", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.ibps.in/", description: "Clerical cadre in public sector banks." },
  { code: "sbi-po", name: "Banking: SBI PO and Clerk", category: "government", conductingBody: "SBI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://sbi.co.in/web/careers", description: "Probationary Officers and Junior Associates at State Bank of India." },
  { code: "rbi-grade-b", name: "Banking: RBI Grade B and Assistant", category: "government", conductingBody: "RBI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://opportunities.rbi.org.in/", description: "Officers and Assistants at the Reserve Bank of India." },
  { code: "rrb-ntpc", name: "Railway: RRB NTPC", category: "government", conductingBody: "RRB", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://indianrailways.gov.in/", description: "Non-Technical Popular Categories in Indian Railways." },
  { code: "rrb-group-d", name: "Railway: RRB Group D", category: "government", conductingBody: "RRB", level: "central", minQualification: "sslc", audience: "adult", officialUrl: "https://indianrailways.gov.in/", description: "Level 1 posts in Indian Railways." },
  { code: "rrb-alp", name: "Railway: RRB ALP and Technician", category: "government", conductingBody: "RRB", level: "central", minQualification: "iti", audience: "adult", officialUrl: "https://indianrailways.gov.in/", description: "Assistant Loco Pilot and Technician posts in Indian Railways." },
  { code: "tnpsc-group-1", name: "TNPSC Group 1", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", description: "Combined Civil Services Examination - I for Tamil Nadu's senior posts." },
  { code: "cds", name: "CDS and AFCAT (Defence Officers)", category: "government", conductingBody: "UPSC / IAF", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://upsc.gov.in/", description: "Combined Defence Services and Air Force Common Admission Test." },
  { code: "ctet", name: "CTET and State TET", category: "government", conductingBody: "CBSE / State TRBs", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://ctet.nic.in/", description: "Teacher eligibility tests for primary and upper primary teachers.", pattern: { mode: "omr", questions: 150, minutes: 150, negative: false } },
  { code: "judicial-services", name: "Judicial Services (PCS-J)", category: "government", conductingBody: "State High Courts / PSCs", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://ecourts.gov.in/", description: "Civil Judge (Junior Division) exams conducted by states." },
  // R24 (founder, 2026-12-02): TNPSC groups, TN teacher exams, and the major state civil services.
  { code: "tnpsc-group-3", name: "TNPSC Group 3", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "sslc", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", notificationUrl: "https://www.tnpsc.gov.in/English/Notification.aspx", description: "Combined Civil Services Examination - III, including Group 3A posts." },
  { code: "tnpsc-group-5a", name: "TNPSC Group 5A", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", notificationUrl: "https://www.tnpsc.gov.in/English/Notification.aspx", description: "Combined Civil Services Examination - V A for posts in the Secretariat." },
  { code: "tnpsc-group-7", name: "TNPSC Group 7", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", notificationUrl: "https://www.tnpsc.gov.in/English/Notification.aspx", description: "Group VII-A and VII-B services, such as Executive Officer posts in the HR and CE department." },
  { code: "tnpsc-group-8", name: "TNPSC Group 8", category: "government", conductingBody: "TNPSC", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tnpsc.gov.in/", notificationUrl: "https://www.tnpsc.gov.in/English/Notification.aspx", description: "Group VIII services, such as Executive Officer Grade IV in the HR and CE department." },
  { code: "tn-tet", name: "TN TET (Tamil Nadu Teacher Eligibility Test)", category: "government", conductingBody: "TRB Tamil Nadu", level: "state", minQualification: "hsc", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", notificationUrl: "https://www.trb.tn.gov.in/", description: "Teacher Eligibility Test for Tamil Nadu, Paper I (Classes 1 to 5) and Paper II (Classes 6 to 8)." },
  { code: "trb-pg", name: "TN TRB PG Assistant", category: "government", conductingBody: "TRB Tamil Nadu", level: "state", minQualification: "pg", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", notificationUrl: "https://www.trb.tn.gov.in/", description: "Recruitment of Post Graduate Assistants for Tamil Nadu government higher secondary schools." },
  { code: "trb-bt", name: "TN TRB BT Assistant", category: "government", conductingBody: "TRB Tamil Nadu", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", notificationUrl: "https://www.trb.tn.gov.in/", description: "Recruitment of Graduate (BT) Assistants for Tamil Nadu government schools." },
  { code: "trb-poly", name: "TN TRB Polytechnic Lecturer", category: "government", conductingBody: "TRB Tamil Nadu", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.trb.tn.gov.in/", notificationUrl: "https://www.trb.tn.gov.in/", description: "Recruitment of lecturers for Tamil Nadu government polytechnic colleges." },
  { code: "kpsc", name: "Karnataka PSC (KAS)", category: "government", conductingBody: "Karnataka Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://kpsc.kar.nic.in/", notificationUrl: "https://kpsc.kar.nic.in/", description: "Karnataka Administrative Service and other state civil services." },
  { code: "keralapsc", name: "Kerala PSC (KAS and LDC)", category: "government", conductingBody: "Kerala Public Service Commission", level: "state", minQualification: "sslc", audience: "adult", officialUrl: "https://www.keralapsc.gov.in/", notificationUrl: "https://www.keralapsc.gov.in/", description: "Kerala Administrative Service and Kerala PSC recruitment exams." },
  { code: "appsc", name: "APPSC Group 1 and 2", category: "government", conductingBody: "Andhra Pradesh Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://psc.ap.gov.in/", notificationUrl: "https://psc.ap.gov.in/", description: "Group 1 and Group 2 services of Andhra Pradesh." },
  { code: "tspsc", name: "TGPSC (TSPSC) Group 1 and 2", category: "government", conductingBody: "Telangana Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.tspsc.gov.in/", notificationUrl: "https://www.tspsc.gov.in/", description: "Group 1 and Group 2 services of Telangana." },
  { code: "mpsc", name: "MPSC Rajyaseva", category: "government", conductingBody: "Maharashtra Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://mpsc.gov.in/", notificationUrl: "https://mpsc.gov.in/", description: "Maharashtra State Services (Rajyaseva) and other MPSC exams." },
  { code: "uppsc", name: "UPPSC PCS", category: "government", conductingBody: "Uttar Pradesh Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://uppsc.up.nic.in/", notificationUrl: "https://uppsc.up.nic.in/", description: "Combined State / Upper Subordinate Services of Uttar Pradesh." },
  { code: "bpsc", name: "BPSC CCE", category: "government", conductingBody: "Bihar Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://www.bpsc.bih.nic.in/", notificationUrl: "https://www.bpsc.bih.nic.in/", description: "Combined Competitive Examination of Bihar." },
  { code: "rpsc", name: "RPSC RAS", category: "government", conductingBody: "Rajasthan Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://rpsc.rajasthan.gov.in/", notificationUrl: "https://rpsc.rajasthan.gov.in/", description: "Rajasthan State and Subordinate Services Combined Competitive Examination." },
  { code: "wbpsc", name: "WBPSC WBCS", category: "government", conductingBody: "West Bengal Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://wbpsc.gov.in/", notificationUrl: "https://wbpsc.gov.in/", description: "West Bengal Civil Service (Executive) and other services." },
  { code: "mppsc", name: "MPPSC State Service", category: "government", conductingBody: "Madhya Pradesh Public Service Commission", level: "state", minQualification: "degree", audience: "adult", officialUrl: "https://mppsc.mp.gov.in/", notificationUrl: "https://mppsc.mp.gov.in/", description: "State Service Examination of Madhya Pradesh." },

  // ---------------------------------------------------------------- professional
  { code: "ca", name: "CA (Chartered Accountancy)", category: "professional", conductingBody: "ICAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icai.org/", description: "Foundation, Intermediate and Final levels of Chartered Accountancy." },
  { code: "cs", name: "CS (Company Secretary)", category: "professional", conductingBody: "ICSI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icsi.edu/", description: "CSEET, Executive and Professional programmes." },
  // Stage tracks (R22): each ICAI / ICSI level is its own track with its own syllabus. "ca" and "cs" above stay for learners who already follow them.
  { code: "ca-foundation", name: "CA Foundation", category: "professional", conductingBody: "ICAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icai.org/", description: "The entry level of Chartered Accountancy: accounting, business laws, quantitative aptitude and business economics." },
  { code: "ca-inter", name: "CA Intermediate", category: "professional", conductingBody: "ICAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icai.org/", description: "The second level of Chartered Accountancy, in two groups of three papers." },
  { code: "ca-final", name: "CA Final", category: "professional", conductingBody: "ICAI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.icai.org/", description: "The last level of Chartered Accountancy, in two groups of papers." },
  { code: "cs-foundation", name: "CS Foundation (CSEET)", category: "professional", conductingBody: "ICSI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icsi.edu/", description: "The Company Secretary Executive Entrance Test, the entry level of the CS course." },
  { code: "cs-executive", name: "CS Executive", category: "professional", conductingBody: "ICSI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.icsi.edu/", description: "The Executive programme of the Company Secretary course, in two modules." },
  { code: "cs-professional", name: "CS Professional", category: "professional", conductingBody: "ICSI", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://www.icsi.edu/", description: "The Professional programme of the Company Secretary course, in three modules." },
  { code: "cma", name: "CMA (Cost and Management Accountancy)", category: "professional", conductingBody: "ICMAI", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://icmai.in/", description: "Foundation, Intermediate and Final levels of CMA." },
  { code: "acca", name: "ACCA and US CPA", category: "professional", conductingBody: "ACCA / AICPA", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://www.accaglobal.com/", description: "Global accounting qualifications." },
  { code: "ugc-net", name: "UGC NET and CSIR NET (JRF)", category: "professional", conductingBody: "NTA", level: "central", minQualification: "pg", audience: "adult", officialUrl: "https://ugcnet.nta.ac.in/", description: "Eligibility for Assistant Professor and Junior Research Fellowship." },
  { code: "neet-pg", name: "NEET-PG, INI-CET and FMGE", category: "professional", conductingBody: "NBEMS / AIIMS", level: "central", minQualification: "degree", audience: "adult", officialUrl: "https://natboard.edu.in/", description: "Postgraduate medical entrance and the foreign medical graduate exam." },

  // ---------------------------------------------------------------- others
  { code: "ielts", name: "IELTS, GRE and GMAT (Study Abroad)", category: "others", conductingBody: "IDP / British Council / ETS / GMAC", level: "central", minQualification: "hsc", audience: "adult", officialUrl: "https://ielts.org/", description: "English and graduate admission tests for studying abroad." },
  { code: "language-learning", name: "Language Learning", category: "others", conductingBody: "Self-paced", level: "central", minQualification: "sslc", audience: "adult", officialUrl: "https://www.education.gov.in/", description: "Spoken and written English and other languages, at your pace." },
  { code: "self-study", name: "Self-study (Skills and Certifications)", category: "others", conductingBody: "Self-paced", level: "central", minQualification: "sslc", audience: "adult", officialUrl: "https://www.skillindiadigital.gov.in/", description: "Skills and certifications you set your own goals for." },
];

/** Category and order for exams that already exist (TNPSC and SSC from the first catalogue). Pattern untouched. */
const EXISTING: Record<string, { category: Category; audience: "adult" | "minor" }> = {
  "tnpsc-group-4": { category: "government", audience: "adult" },
  "tnpsc-group-2": { category: "government", audience: "adult" },
  "tnpsc-group-2a": { category: "government", audience: "adult" },
  "ssc-chsl": { category: "government", audience: "adult" },
  "ssc-mts": { category: "government", audience: "adult" },
};

export const seeder = {
  name: "tracks",
  async run(prisma: PrismaClient): Promise<string> {
    let created = 0;
    let updated = 0;
    for (const [i, t] of TRACKS.entries()) {
      const meta = {
        name: t.name,
        category: t.category,
        audience: t.audience,
        sortOrder: i + 1,
        conductingBody: t.conductingBody,
        level: t.level,
        minQualification: t.minQualification,
        officialUrl: t.officialUrl,
      };
      const existing = await prisma.exam.findUnique({ where: { code: t.code }, select: { id: true } });
      if (existing) {
        // Only the catalogue fields: a pattern or status Ops already checked is never overwritten.
        await prisma.exam.update({ where: { code: t.code }, data: meta });
        updated++;
        continue;
      }
      await prisma.exam.create({
        data: {
          code: t.code,
          ...meta,
          fullPrep: false,
          description: `${t.description} ${VERIFY}`,
          stages: [],
          patternMode: t.pattern?.mode ?? "cbt",
          patternQuestions: t.pattern?.questions ?? null,
          patternMinutes: t.pattern?.minutes ?? null,
          negativeMarking: t.pattern?.negative ?? false,
          notificationUrl: null,
          status: "published",
          sourceUrl: t.officialUrl,
        },
      });
      created++;
    }
    for (const [code, m] of Object.entries(EXISTING)) {
      await prisma.exam.updateMany({ where: { code }, data: m });
    }
    return `${created} exams added, ${updated} updated (catalogue fields only)`;
  },
};
