import { describe, expect, it } from "vitest";
import { createPapers, isOfficialPaperUrl, type PaperInput, type PaperRow, type PaperStore } from "../../src/modules/content/index.js";

const good: PaperInput = {
  examCode: "tnpsc-group-4",
  title: "Group 4 Services 2024 General Studies",
  year: 2024,
  kind: "question_paper",
  language: "both",
  sourceUrl: "https://www.tnpsc.gov.in/Document/qpapers/2024_group4.pdf",
  sourcePage: "https://www.tnpsc.gov.in/English/previous-questions.html",
  fileUrl: "https://res.cloudinary.com/dekitmlm7/raw/upload/v1/heymey/papers/abc.pdf",
  bytes: 1234,
  sha256: "a".repeat(64),
};

function setup() {
  const rows = new Map<string, PaperRow>();
  let n = 0;
  const store: PaperStore = {
    list: async (f) => [...rows.values()].filter((r) => !f.status || r.status === f.status),
    upsert: async (p, at) => {
      const old = [...rows.values()].find((r) => r.sourceUrl === p.sourceUrl);
      if (!old) {
        rows.set(`p${++n}`, { ...p, id: `p${n}`, status: "hidden", fetchedAt: at });
        return "created";
      }
      if (old.sha256 === p.sha256) return "unchanged";
      Object.assign(old, { fileUrl: p.fileUrl, sha256: p.sha256 });
      return "updated";
    },
    setStatus: async (id, s) => {
      const r = rows.get(id);
      if (!r) return false;
      r.status = s;
      return true;
    },
    counts: async () => ({ published: 0, hidden: rows.size }),
  };
  return createPapers({ store, audit: { record: async () => {}, recordIn: async () => {} } });
}

describe("Past papers (BOLT-0136)", () => {
  it("accepts only tnpsc.gov.in sources stored on Cloudinary", async () => {
    const p = setup();
    expect(isOfficialPaperUrl("https://www.tnpsc.gov.in/x.pdf")).toBe(true);
    expect(isOfficialPaperUrl("https://drive.google.com/file/d/1")).toBe(false);
    const r = await p.ingest([
      good,
      { ...good, sourceUrl: "https://www.tnpscjob.com/q.pdf" },
      { ...good, sourceUrl: "https://www.tnpsc.gov.in/b.pdf", fileUrl: "https://drive.google.com/x" },
    ]);
    expect(r).toMatchObject({ created: 1, refused: ["https://www.tnpscjob.com/q.pdf", "https://www.tnpsc.gov.in/b.pdf"] });
  });

  it("new papers start hidden; repeats are unchanged; a changed file is updated", async () => {
    const p = setup();
    await p.ingest([good]);
    expect(await p.published(null, null)).toEqual([]);
    expect((await p.ingest([good])).unchanged).toBe(1);
    expect((await p.ingest([{ ...good, sha256: "b".repeat(64) }])).updated).toBe(1);
    await p.setStatus({ userId: null, role: "OPS" }, "p1", "published");
    expect((await p.published(null, null)).map((x) => x.title)).toEqual([good.title]);
    await expect(p.setStatus({ userId: null, role: "OPS" }, "nope", "published")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});
