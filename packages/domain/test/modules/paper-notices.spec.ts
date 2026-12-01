import { describe, expect, it } from "vitest";
import { ingestNotices, type ExamAlertsDeps } from "../../src/modules/exams/application/exam-alerts.js";

function deps() {
  const rows = new Map<string, { watchUrl: string; title: string | null; diffSummary: string | null }>();
  const d = {
    clock: { now: () => new Date("2026-12-01T00:00:00Z") },
    repo: {
      insertChange: async (i: { watchUuid: string; changeId: string; watchUrl: string; title: string | null; diffSummary: string | null }) => {
        const k = `${i.watchUuid}|${i.changeId}`;
        if (rows.has(k)) return "duplicate" as const;
        rows.set(k, i);
        return "created" as const;
      },
    },
  } as unknown as ExamAlertsDeps;
  return { d, rows };
}

const notice = { kind: "notification" as const, examCode: "ssc-cgl", title: "Notice of CGL 2026", sourcePage: "https://ssc.gov.in/notices", pdfUrl: "https://ssc.gov.in/a.pdf", dates: ["2026-12-30"] };

describe("ingestNotices", () => {
  it("queues official notices as pending changes, once", async () => {
    const { d, rows } = deps();
    expect(await ingestNotices(d, [notice])).toEqual({ created: 1, duplicates: 0, refused: [] });
    expect(await ingestNotices(d, [notice])).toEqual({ created: 0, duplicates: 1, refused: [] });
    const row = [...rows.values()][0]!;
    expect(row.watchUrl).toBe("https://ssc.gov.in/a.pdf");
    expect(row.diffSummary).toContain("2026-12-30");
  });
  it("refuses a host that is not an official exam body", async () => {
    const { d, rows } = deps();
    const bad = { ...notice, pdfUrl: "https://coaching.example.com/a.pdf" };
    expect((await ingestNotices(d, [bad])).refused).toEqual(["https://coaching.example.com/a.pdf"]);
    expect(rows.size).toBe(0);
  });
  it("says when the exam is not recognised", async () => {
    const { d, rows } = deps();
    await ingestNotices(d, [{ ...notice, examCode: null, dates: [] }]);
    expect([...rows.values()][0]!.diffSummary).toContain("pick it when you approve");
  });
});
