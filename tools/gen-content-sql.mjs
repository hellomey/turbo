#!/usr/bin/env node
// Turns content/questions/*.yaml and content/lessons/*.yaml into SQL for the Supabase SQL editor
// (infra/supabase/sql/024_content/). Everything lands IN REVIEW: learners see nothing until a reviewer verifies it
// in Desk (Question bank > filter by exam > Verify, or the Review queue). Run: node tools/gen-content-sql.mjs
//
// - Topic ids are checked against infra/supabase/sql/016_seed_syllabus.sql. Old ids from the first TNPSC Group 4
//   syllabus (0199f5a0-...) are mapped onto the production syllabus (REMAP below).
// - Ids: a question's id is its YAML `id` when present, otherwise a stable UUID from its set and stem, so running the
//   generator again gives the same ids and the SQL stays idempotent (ON CONFLICT DO NOTHING never overwrites a
//   reviewer's work).
// - Every item is validated (4 distinct options, a marked answer among them, difficulty 1..5, explanation); invalid
//   items and duplicate stems are skipped and listed in the report.
import { createHash } from "node:crypto";
import { mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { createRequire } from "node:module";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const require = createRequire(join(root, "content", "package.json"));
const YAML = require("yaml");

// ONLY_QUESTIONS_PREFIX=r33 builds just the questions from content/questions/r33*.yaml into sql/<OUT_NAME> (no lessons),
// so a new batch ships as its own small set of files instead of regenerating all of 024_content.
const ONLY = process.env.ONLY_QUESTIONS_PREFIX ?? "";
const OUT = join(root, "infra", "supabase", "sql", process.env.OUT_NAME ?? "024_content");
const MAX_BYTES = 700_000; // keeps each file comfortably inside the Supabase SQL editor

// Old TNPSC Group 4 syllabus ids -> production syllabus (016) topics.
const REMAP = {
  "0199f5a0-0101-7000-8000-000000000101": "de1019f6-8e16-7948-8022-b9c5b12ec9c9", // Preamble
  "0199f5a0-0102-7000-8000-000000000102": "7beeb3a9-d3a2-7db8-8cd1-54df7a9c62c4", // Fundamental rights
  "0199f5a0-0103-7000-8000-000000000103": "7beeb3a9-d3a2-7db8-8cd1-54df7a9c62c4", // Directive principles
  "0199f5a0-0104-7000-8000-000000000104": "a084ee3d-bd34-71a5-8611-c5de77e9eaeb", // Parliament
  "0199f5a0-0105-7000-8000-000000000105": "60dfc9fd-7f5b-7bcc-8ff5-ccf6a3756872", // Local government
  "0199f5a0-0201-7000-8000-000000000201": "e6a278bb-2536-7ce7-84a8-78aab9ff7c92", // Indus Valley
  "0199f5a0-0202-7000-8000-000000000202": "51e2e79e-f213-7c4b-8a99-76c8a6f741e7", // Mauryas -> Ancient India
  "0199f5a0-0203-7000-8000-000000000203": "2751e944-8f8d-76f8-8728-d964bad20851", // Delhi Sultanate
  "0199f5a0-0204-7000-8000-000000000204": "417bea63-9f9a-705f-8d43-4b33356b47dc", // National movement
  "0199f5a0-0301-7000-8000-000000000301": "b67158d0-d3b3-7b61-811a-1e8813de3597", // Physical features
  "0199f5a0-0302-7000-8000-000000000302": "483fc958-f23d-7ff4-8a06-aec07cb68462", // Rivers
  "0199f5a0-0303-7000-8000-000000000303": "4ac3765f-88fc-7313-816c-4118f9caea73", // Monsoon
  "0199f5a0-0304-7000-8000-000000000304": "93fc2214-7ac6-726f-8f5f-925a11d895a5", // Geography of TN
  "0199f5a0-0401-7000-8000-000000000401": "1412a1a2-a07f-7245-8e71-6ae3e42197d4", // Planning
  "0199f5a0-0402-7000-8000-000000000402": "71f26cb2-a637-774e-8d95-e0aa5f2b57d6", // National income
  "0199f5a0-0403-7000-8000-000000000403": "1df37c49-40a8-7a49-896a-6d47618fb85e", // GST
  "0199f5a0-0501-7000-8000-000000000501": "2b8318d0-e90d-738e-830b-bd9764a508f9", // Human body
  "0199f5a0-0502-7000-8000-000000000502": "34db051a-0569-739a-8bf3-d11d894ee4d1", // Light
  "0199f5a0-0503-7000-8000-000000000503": "34db051a-0569-739a-8bf3-d11d894ee4d1", // Electricity
  "0199f5a0-0504-7000-8000-000000000504": "8bda9636-f938-7196-8803-ccb6f50b1c86", // Nutrition and health
  "0199f5a0-0601-7000-8000-000000000601": "0613ed56-0be2-75ee-8a2d-b79e7c3f68a2", // Percentage
  "0199f5a0-0602-7000-8000-000000000602": "3408fe2b-caa9-7037-89e1-72fbca40096a", // Ratio
  "0199f5a0-0603-7000-8000-000000000603": "4a525576-e13f-75e8-8b68-3a922f24de9d", // Interest
  "0199f5a0-0604-7000-8000-000000000604": "a6eac529-7aec-7a2c-881c-9278b76c9c6d", // Number series
  "0199f5a0-0605-7000-8000-000000000605": "72d981e9-65c3-7009-83de-12dd50fbfcc5", // Time and work
};

const SKIP_FILES = new Set(["expo-challenge.yaml"]); // the Expo Challenge has its own tables (Desk > Expo bank)

function uuidFrom(text) {
  const h = createHash("sha256").update(text).digest("hex");
  const variant = ((parseInt(h[16], 16) & 0x3) | 0x8).toString(16);
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-5${h.slice(13, 16)}-${variant}${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

const q = (s) => (s === null || s === undefined ? "NULL" : `'${String(s).replace(/'/g, "''")}'`);
const norm = (s) => String(s).toLowerCase().replace(/[^a-z0-9஀-௿]+/g, " ").trim();

// ---- the production syllabus
// 016 is the base syllabus; 040 and 049 add the R29 and R30 official-syllabus topics (same statement shapes).
const syllabus = ["016_seed_syllabus.sql", "040_r29_official_syllabus.sql", "049_r30_official_syllabus.sql", "071_r35_ugc_net_syllabus.sql"]
  .map((f) => readFileSync(join(root, "infra", "supabase", "sql", f), "utf8"))
  .join("\n");
const topics = new Map();
for (const m of syllabus.matchAll(/INSERT INTO "Topic" \("id","subjectId","code","name","order","level"(?:,"retiredAt")?\) VALUES \('([0-9a-f-]+)', \(SELECT "id" FROM "Subject" WHERE "code" = '([^']+)'\), '([^']+)'/g)) {
  topics.set(m[1], { subject: m[2], code: m[3], exams: new Set() });
}
for (const m of syllabus.matchAll(/INSERT INTO "TopicExamTag" \("topicId","examCode","priority"\) SELECT '([0-9a-f-]+)', e, 0 FROM unnest\(ARRAY\[([^\]]*)\]\)/g)) {
  for (const e of m[2].matchAll(/'([^']+)'/g)) topics.get(m[1])?.exams.add(e[1]);
}
const resolveTopic = (id) => {
  const t = REMAP[id] ?? id;
  return topics.has(t) ? t : null;
};

const report = { skipped: [], questions: 0, lessons: 0, perExam: {}, perFile: {} };
const seenStems = new Map();
const seenQuestionIds = new Set();

// ---- questions
const questionBlocks = []; // { file, sql }
for (const file of readdirSync(join(root, "content", "questions")).filter((f) => f.endsWith(".yaml")).sort()) {
  if (SKIP_FILES.has(file) || (ONLY && !file.startsWith(ONLY))) continue;
  const doc = YAML.parse(readFileSync(join(root, "content", "questions", file), "utf8"));
  const set = doc.set ?? file.replace(/\.yaml$/, "");
  const source = doc.source ?? {};
  const sourceId = uuidFrom(`heymey-source:${set}`);
  const citation = source.citation ?? `HeyMey original practice question (${set}, in review).`;
  const rows = [];
  for (const [i, item] of (doc.questions ?? []).entries()) {
    const where = `${file}#${i + 1}`;
    const topicId = resolveTopic(item.topic_id);
    const opts = item.options ?? [];
    const ids = opts.map((o) => String(o.id));
    const problems = [];
    if (!topicId) problems.push(`unknown topic ${item.topic_id}`);
    if (!item.stem || String(item.stem).trim().length < 10) problems.push("stem too short");
    if (opts.length !== 4) problems.push("needs exactly 4 options");
    if (new Set(ids).size !== ids.length) problems.push("duplicate option ids");
    if (new Set(opts.map((o) => String(o.text).trim().replace(/s+/g, " "))).size !== opts.length) problems.push("duplicate option text");
    if (opts.some((o) => !String(o.text ?? "").trim())) problems.push("empty option");
    if (!ids.includes(String(item.correct))) problems.push("answer is not one of the options");
    if (!Number.isInteger(item.difficulty) || item.difficulty < 1 || item.difficulty > 5) problems.push("difficulty must be 1..5");
    if (!item.explanation || String(item.explanation).trim().length < 8) problems.push("explanation missing");
    if (opts.some((o) => /\b(all|none) of the above\b/i.test(String(o.text)))) problems.push("'all/none of the above' option");
    const key = norm(item.stem ?? "");
    if (!problems.length && seenStems.has(key)) problems.push(`duplicate of ${seenStems.get(key)}`);
    if (problems.length) {
      report.skipped.push(`${where}: ${problems.join("; ")}`);
      continue;
    }
    seenStems.set(key, where);
    const id = item.id ?? uuidFrom(`heymey-question:${set}:${key}`);
    if (seenQuestionIds.has(id)) {
      report.skipped.push(`${where}: duplicate id ${id}`);
      continue;
    }
    seenQuestionIds.add(id);
    const options = opts.map((o) => ({ id: String(o.id), text: String(o.text).trim() }));
    rows.push({ id, topicId, difficulty: item.difficulty, stem: String(item.stem).trim(), options, correct: String(item.correct), explanation: String(item.explanation).trim() });
    for (const e of topics.get(topicId).exams) report.perExam[e] = (report.perExam[e] ?? 0) + 1;
  }
  report.perFile[file] = rows.length;
  report.questions += rows.length;
  if (!rows.length) continue;
  // One Source row per set, then questions and their first version, all in review.
  let sql = `-- ${file}: ${rows.length} questions (set ${set})\n`;
  sql += `INSERT INTO "Source" ("id","citation","url","kind","setName","createdAt") VALUES (${q(sourceId)}, ${q(citation)}, ${q(source.url ?? null)}, ${q(source.kind ?? "original")}, ${q(set)}, now()) ON CONFLICT DO NOTHING;\n`;
  for (let s = 0; s < rows.length; s += 100) {
    const chunk = rows.slice(s, s + 100);
    sql += `INSERT INTO "Question" ("id","topicId","kind","language","difficulty","currentVersion","status","createdAt")\nSELECT v.id::uuid, v.topic::uuid, 'single_choice'::"QuestionKind", 'en', v.diff, 1, 'in_review', now() FROM (VALUES\n`;
    sql += chunk.map((r) => `(${q(r.id)}, ${q(r.topicId)}, ${r.difficulty})`).join(",\n");
    sql += `\n) AS v(id, topic, diff) WHERE EXISTS (SELECT 1 FROM "Topic" t WHERE t."id" = v.topic::uuid)\nON CONFLICT DO NOTHING;\n`;
    sql += `INSERT INTO "QuestionVersion" ("id","questionId","version","stem","options","correctOptionIds","explanationMarkdown","sourceId","status","createdAt")\nSELECT v.vid::uuid, v.qid::uuid, 1, v.stem, v.opts::jsonb, ARRAY[v.ans], v.expl, ${q(sourceId)}::uuid, 'in_review', now() FROM (VALUES\n`;
    sql += chunk.map((r) => `(${q(uuidFrom(`heymey-qv:${r.id}:1`))}, ${q(r.id)}, ${q(r.stem)}, ${q(JSON.stringify(r.options))}, ${q(r.correct)}, ${q(r.explanation)})`).join(",\n");
    sql += `\n) AS v(vid, qid, stem, opts, ans, expl) WHERE EXISTS (SELECT 1 FROM "Question" x WHERE x."id" = v.qid::uuid)\nON CONFLICT DO NOTHING;\n`;
  }
  questionBlocks.push({ name: file.replace(/\.yaml$/, ""), sql });
}

// ---- lessons (one per topic; the first file in name order wins)
const lessonBlocks = [];
const lessonTopics = new Set();
for (const file of (ONLY ? [] : readdirSync(join(root, "content", "lessons"))).filter((f) => f.endsWith(".yaml")).sort()) {
  const doc = YAML.parse(readFileSync(join(root, "content", "lessons", file), "utf8"));
  const citation = doc.source_citation ?? doc.source?.citation ?? "HeyMey original lesson (in review).";
  const rows = [];
  for (const [i, l] of (doc.lessons ?? []).entries()) {
    const where = `${file}#${i + 1}`;
    const topicId = resolveTopic(l.topic_id);
    const problems = [];
    if (!topicId) problems.push(`unknown topic ${l.topic_id}`);
    if (!l.title || !l.body || String(l.body).trim().length < 200) problems.push("title and a body of 200+ characters are required");
    if (!problems.length && lessonTopics.has(topicId)) problems.push("topic already has a lesson");
    if (problems.length) {
      report.skipped.push(`${where}: ${problems.join("; ")}`);
      continue;
    }
    lessonTopics.add(topicId);
    const minutes = Number.isInteger(l.reading_minutes) && l.reading_minutes > 0 ? l.reading_minutes : 3;
    rows.push({ id: uuidFrom(`heymey-lesson:${topicId}:1`), topicId, title: String(l.title).trim(), body: String(l.body).trim(), minutes });
  }
  report.lessons += rows.length;
  if (!rows.length) continue;
  let sql = `-- ${file}: ${rows.length} lessons\n`;
  sql += `INSERT INTO "Lesson" ("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","createdAt","updatedAt")\nSELECT v.id::uuid, v.topic::uuid, 1, v.title, v.body, v.mins, ${q(citation)}, 'in_review', now(), now() FROM (VALUES\n`;
  sql += rows.map((r) => `(${q(r.id)}, ${q(r.topicId)}, ${q(r.title)}, ${q(r.body)}, ${r.minutes})`).join(",\n");
  sql += `\n) AS v(id, topic, title, body, mins) WHERE EXISTS (SELECT 1 FROM "Topic" t WHERE t."id" = v.topic::uuid)\nON CONFLICT DO NOTHING;\n`;
  lessonBlocks.push({ name: `lessons-${file.replace(/\.yaml$/, "")}`, sql });
}

// ---- write files: blocks packed into files under MAX_BYTES, each one transaction
rmSync(OUT, { recursive: true, force: true });
mkdirSync(OUT, { recursive: true });
const files = [];
let current = [];
let size = 0;
const flush = () => {
  if (!current.length) return;
  const n = String(files.length + 1).padStart(2, "0");
  const name = `${n}_${current[0].name}${current.length > 1 ? `_and_${current.length - 1}_more` : ""}.sql`;
  const body = `-- 024_content/${name}: HeyMey original content, IN REVIEW (learners see it only after a reviewer verifies it in Desk).\n-- Generated by tools/gen-content-sql.mjs from content/. Idempotent: safe to run again; never overwrites reviewed rows.\n-- Depends on 003 (tables) and 016 (syllabus topics).\n\nBEGIN;\n\n${current.map((b) => b.sql).join("\n")}\nCOMMIT;\n`;
  writeFileSync(join(OUT, name), body);
  files.push(name);
  current = [];
  size = 0;
};
for (const b of [...lessonBlocks, ...questionBlocks]) {
  const bytes = Buffer.byteLength(b.sql);
  if (size + bytes > MAX_BYTES) flush();
  current.push(b);
  size += bytes;
}
flush();

const exams = Object.entries(report.perExam).sort((a, b) => a[0].localeCompare(b[0]));
writeFileSync(
  join(OUT, "99_verify.sql"),
  `-- Run last. Counts what is waiting in review and what is published, per exam.\nSELECT x."examCode", count(DISTINCT q."id") FILTER (WHERE q."status" = 'in_review') AS in_review, count(DISTINCT q."id") FILTER (WHERE q."status" = 'published') AS published\nFROM "Question" q JOIN "TopicExamTag" x ON x."topicId" = q."topicId" GROUP BY x."examCode" ORDER BY x."examCode";\nSELECT count(*) FILTER (WHERE "status" = 'in_review') AS lessons_in_review, count(*) FILTER (WHERE "status" = 'published') AS lessons_published FROM "Lesson";\n`,
);
writeFileSync(
  join(OUT, "README.md"),
  `# 024_content: original questions and lessons (in review)\n\nGenerated by \`node tools/gen-content-sql.mjs\` from \`content/questions\` and \`content/lessons\`. Do not edit by hand.\n\n- ${report.questions} questions and ${report.lessons} lessons, all **in review**. Learners see nothing until a reviewer verifies it.\n- Run the files in name order in the Supabase SQL editor (each is one transaction and safe to run again), then \`99_verify.sql\`.\n- Then publish in Desk: **Review > Question bank**, filter by exam, check a sample, **Verify all**; lessons in **Review**.\n\nQuestions per exam (a question on a shared topic counts for every exam that tests it):\n\n| Exam | Questions |\n| --- | --- |\n${exams.map(([e, n]) => `| ${e} | ${n} |`).join("\n")}\n\nFiles: ${files.length} (+ 99_verify.sql).\n`,
);
writeFileSync(join(OUT, "..", "..", "..", "..", "content", "pipeline", "last-sql-report.json"), JSON.stringify({ ...report, files }, null, 1));
console.log(`questions ${report.questions}, lessons ${report.lessons}, skipped ${report.skipped.length}, files ${files.length}`);
if (report.skipped.length) console.log(report.skipped.slice(0, 40).join("\n"));
