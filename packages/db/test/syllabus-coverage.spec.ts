import { describe, expect, it } from "vitest";
import { loadSyllabi } from "../prisma/seed/catalog.js";
import { TRACKS } from "../prisma/seed/tracks.js";

describe("full syllabus coverage (r21 bolt B)", () => {
  it("gives every catalogue track at least one topic, tagged only to real exams", async () => {
    const perExam = new Map<string, number>();
    for (const s of await loadSyllabi()) {
      for (const subj of s.subjects) {
        for (const t of subj.topics) {
          for (const e of new Set([s.exam.code, ...(t.shared_with ?? [])])) perExam.set(e, (perExam.get(e) ?? 0) + 1);
        }
      }
    }
    const missing = TRACKS.map((t) => t.code).filter((c) => !perExam.get(c));
    expect(missing).toEqual([]);
    for (const code of ["tnpsc-group-4", "ssc-cgl", "jee", "neet-ug", "ca", "upsc-cse"]) expect(perExam.get(code)).toBeGreaterThan(15);
  });

  it("uses only the four levels and unique ids and codes", async () => {
    const ids = new Set<string>();
    const codes = new Set<string>();
    for (const s of await loadSyllabi()) {
      for (const subj of s.subjects) {
        for (const t of subj.topics) {
          expect(["basics", "core", "advanced", "practice", undefined], t.code).toContain(t.level);
          expect(ids.has(t.id), t.code).toBe(false);
          ids.add(t.id);
          codes.add(t.code);
        }
      }
    }
    expect(codes.size).toBe(ids.size);
  });
});
