// Plan v2 Phase 3: syllabus outlines for the Wave 2 exams, written ONCE here and shared across exams.
// Outlines follow the subject areas in each body's official scheme of examination (links in the YAML). They are
// topic NAMES only (no questions, no copied text). review_status stays "draft" until the content team checks them
// against the current notification. Topic ids are stable (derived from the topic code), UUIDv7-shaped.
//
// Writes content/syllabus/v2-*.yaml (for local/staging seeding) and infra/supabase/sql/09_syllabus_v2.sql
// (for production, run in the Supabase SQL editor). Run: node tools/gen-syllabi-v2.mjs
import { createHash } from "node:crypto";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";

const SSC = ["ssc-cgl", "ssc-chsl", "ssc-mts", "ssc-gd"];
const BANK = ["ibps-po", "ibps-clerk", "sbi-po", "rbi-grade-b"];
const RAIL = ["rrb-ntpc", "rrb-group-d", "rrb-alp"];
const ALL_GOVT = [...SSC, ...BANK, ...RAIL, "upsc-cse", "cds"];
// TNPSC Group 4, 2 and 2A share the "Aptitude and Mental Ability" unit (tnpsc.gov.in scheme of examination).
const TNPSC_APT = ["tnpsc-group-4", "tnpsc-group-2", "tnpsc-group-2a"];

/** Subject areas. `exams` = every exam whose official syllabus lists the area. */
const AREAS = [
  {
    file: "v2-reasoning", owner: "ssc-cgl", source: "https://ssc.gov.in/",
    subject: { code: "reasoning", name: "Reasoning" },
    exams: [...SSC, ...BANK, ...RAIL, "placements", "cat"],
    topics: [
      "Analogies", "Classification (odd one out)", "Number and letter series", "Coding and decoding",
      "Blood relations", "Direction sense", "Order and ranking", "Syllogism", "Venn diagrams",
      "Statements and conclusions", "Seating arrangement", "Puzzles", "Inequalities", "Input and output",
      "Mirror and water images", "Paper folding and cutting", "Embedded figures", "Calendar and clock",
    ],
    extra: { "Coding and decoding": TNPSC_APT, Puzzles: TNPSC_APT },
  },
  {
    file: "v2-quant", owner: "ssc-cgl", source: "https://ssc.gov.in/",
    subject: { code: "quant", name: "Quantitative Aptitude" },
    exams: [...SSC, ...BANK, ...RAIL, "placements", "cat", "cds"],
    topics: [
      "Number system", "Simplification and approximation", "HCF and LCM", "Percentage", "Ratio and proportion",
      "Average", "Profit, loss and discount", "Simple and compound interest", "Time and work", "Pipes and cisterns",
      "Time, speed and distance", "Boats and streams", "Mixtures and alligation", "Algebra", "Quadratic equations",
      "Geometry", "Mensuration", "Trigonometry", "Heights and distances", "Statistics", "Probability",
      "Permutations and combinations", "Data interpretation",
    ],
    // Topics in the TNPSC aptitude unit not already covered by the TNPSC seed map (content/syllabus/tnpsc-group-4.yaml).
    extra: { "Simplification and approximation": TNPSC_APT, "HCF and LCM": TNPSC_APT, Mensuration: TNPSC_APT },
  },
  {
    file: "v2-english", owner: "ssc-cgl", source: "https://ssc.gov.in/",
    subject: { code: "english", name: "English Language" },
    exams: [...SSC, ...BANK, "cds", "clat", "cat", "ielts", "language-learning"],
    topics: [
      "Reading comprehension", "Vocabulary: synonyms and antonyms", "One-word substitution", "Idioms and phrases",
      "Spelling", "Error spotting", "Sentence improvement", "Fill in the blanks", "Cloze test",
      "Para jumbles", "Active and passive voice", "Direct and indirect speech",
    ],
  },
  {
    file: "v2-general-studies", owner: "upsc-cse", source: "https://upsc.gov.in/",
    subject: { code: "general-studies", name: "General Studies" },
    exams: [...ALL_GOVT, "nda", "ctet", "judicial-services"],
    topics: [
      "Ancient India", "Medieval India", "Modern India", "Indian national movement", "Art and culture",
      "World history", "Physical geography", "Indian geography", "World geography", "Indian Constitution",
      "Union and state government", "Panchayati Raj and local bodies", "Rights issues and public policy",
      "Indian economy basics", "Budget, taxes and banking", "Planning and growth", "Physics in daily life",
      "Chemistry in daily life", "Biology and health", "Science and technology developments",
    ],
  },
  {
    file: "v2-environment", owner: "upsc-cse", source: "https://upsc.gov.in/",
    subject: { code: "environment", name: "Environment and Ecology" },
    exams: ["upsc-cse", "rbi-grade-b", "cds", "ctet"],
    topics: ["Ecology and ecosystems", "Biodiversity and conservation", "Climate change", "Pollution", "Environmental laws and bodies"],
  },
  {
    file: "v2-current-affairs", owner: "upsc-cse", source: "https://pib.gov.in/",
    subject: { code: "current-affairs", name: "Current Affairs" },
    exams: [...ALL_GOVT, "clat", "nda"],
    topics: ["National events", "International events", "Government schemes", "Awards and honours", "Sports", "Books and authors", "Important days", "Appointments"],
  },
  {
    file: "v2-csat", owner: "upsc-cse", source: "https://upsc.gov.in/",
    subject: { code: "csat", name: "CSAT (Civil Services Aptitude)" },
    exams: ["upsc-cse"],
    topics: ["Comprehension", "Interpersonal and communication skills", "Logical reasoning and analytical ability", "Decision making and problem solving", "General mental ability", "Basic numeracy", "Data interpretation (Class X level)"],
  },
  {
    file: "v2-banking", owner: "ibps-po", source: "https://www.ibps.in/",
    subject: { code: "banking-awareness", name: "Banking and Financial Awareness" },
    exams: BANK,
    topics: ["History and structure of Indian banking", "RBI and monetary policy", "Types of accounts and loans", "Digital payments", "Financial inclusion schemes", "Insurance and capital markets", "Banking terms and abbreviations"],
  },
  {
    file: "v2-computer", owner: "ibps-po", source: "https://www.ibps.in/",
    subject: { code: "computer-awareness", name: "Computer Awareness" },
    exams: ["ibps-clerk", "sbi-po", "rrb-ntpc", "placements"],
    topics: ["Computer basics and hardware", "Operating systems", "MS Office", "Internet and networking", "Computer security"],
  },
  {
    file: "v2-pedagogy", owner: "ctet", source: "https://ctet.nic.in/",
    subject: { code: "pedagogy", name: "Child Development and Pedagogy" },
    exams: ["ctet"],
    topics: ["Concept of development and learning", "Principles of child development", "Influence of heredity and environment", "Piaget, Kohlberg and Vygotsky", "Inclusive education and children with special needs", "Learning and pedagogy", "Assessment and evaluation"],
  },
  {
    file: "v2-ctet-subjects", owner: "ctet", source: "https://ctet.nic.in/",
    subject: { code: "ctet-content", name: "Teaching Subjects" },
    exams: ["ctet"],
    topics: ["Language I: comprehension and pedagogy", "Language II: comprehension and pedagogy", "Mathematics content and pedagogy", "Environmental studies content and pedagogy", "Science content and pedagogy", "Social studies content and pedagogy"],
  },
];

/** A stable UUIDv7-shaped id from the topic code (version nibble 7, variant 8). Never changes for a code. */
function topicId(code) {
  const h = createHash("sha256").update(`heymey-topic:${code}`).digest("hex");
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-7${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

const slug = (s) => s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");

// Existing topic codes must not collide.
const existing = new Set();
for (const f of readdirSync(new URL("../content/syllabus/", import.meta.url))) {
  if (f.startsWith("v2-")) continue;
  for (const m of readFileSync(new URL(`../content/syllabus/${f}`, import.meta.url), "utf8").matchAll(/code: ([a-z0-9.-]+)/g)) existing.add(m[1]);
}

const q = (s) => `'${String(s).replace(/'/g, "''")}'`;
const sql = [
  "-- Plan v2 syllabus outlines (generated by tools/gen-syllabi-v2.mjs; edit that file, not this one).",
  "-- Run after 08_exam_tracks.sql. Safe to run again (upserts by code; exam tags are added, never removed).",
  "",
];

for (const a of AREAS) {
  const lines = [
    `# ${a.subject.name}: syllabus outline (plan v2, generated by tools/gen-syllabi-v2.mjs). Draft until the content`,
    `# team checks it against the current official notification. Topic names only.`,
    "exam:",
    `  code: ${a.owner}`,
    `  official_syllabus_url: ${a.source}`,
    "review_status: draft",
    "",
    "subjects:",
    `  - code: ${a.subject.code}`,
    `    name: ${a.subject.name}`,
    "    topics:",
  ];
  sql.push(
    `INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), ${q(a.subject.code)}, ${q(a.subject.name)}, 50)`,
    `ON CONFLICT ("code") DO UPDATE SET "name" = EXCLUDED."name";`,
  );
  a.topics.forEach((name, i) => {
    const code = `${a.subject.code}.${slug(name)}`;
    if (existing.has(code)) throw new Error(`topic code ${code} already exists`);
    const id = topicId(code);
    const tags = [...new Set([...a.exams, ...((a.extra ?? {})[name] ?? [])])];
    const shared = tags.filter((e) => e !== a.owner);
    lines.push(`      - id: ${id}`, `        code: ${code}`, `        name: "${name.replace(/"/g, '\\"')}"`);
    if (shared.length) lines.push(`        shared_with: [${shared.join(", ")}]`);
    lines.push(`        source: "${a.source}"`);
    sql.push(
      `INSERT INTO "Topic" ("id","subjectId","code","name","order") VALUES (${q(id)}, (SELECT "id" FROM "Subject" WHERE "code" = ${q(a.subject.code)}), ${q(code)}, ${q(name)}, ${i + 1})`,
      `ON CONFLICT ("id") DO UPDATE SET "name" = EXCLUDED."name", "order" = EXCLUDED."order";`,
      `INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT ${q(id)}, e, 0 FROM unnest(ARRAY[${tags.map(q).join(",")}]) AS e ON CONFLICT DO NOTHING;`,
    );
  });
  writeFileSync(new URL(`../content/syllabus/${a.file}.yaml`, import.meta.url), `${lines.join("\n")}\n`);
  sql.push("");
}
writeFileSync(new URL("../infra/supabase/sql/09_syllabus_v2.sql", import.meta.url), sql.join("\n"));
console.log(`${AREAS.length} subject areas, ${AREAS.reduce((n, a) => n + a.topics.length, 0)} topics`);
