import type { PrismaClient } from "@heymey/db";
import type { PaperInput, PaperRow, PaperStore } from "../application/past-papers.js";

const select = {
  id: true,
  examCode: true,
  title: true,
  year: true,
  kind: true,
  language: true,
  sourceUrl: true,
  sourcePage: true,
  fileUrl: true,
  bytes: true,
  sha256: true,
  status: true,
  fetchedAt: true,
} as const;

export class PrismaPaperStore implements PaperStore {
  constructor(private readonly prisma: PrismaClient) {}

  list(f: { status: string | null; examCode: string | null; year: number | null }, limit: number): Promise<PaperRow[]> {
    return this.prisma.pastPaper.findMany({
      where: {
        ...(f.status ? { status: f.status } : {}),
        ...(f.examCode ? { examCode: f.examCode } : {}),
        ...(f.year ? { year: f.year } : {}),
      },
      orderBy: [{ year: { sort: "desc", nulls: "last" } }, { examCode: "asc" }, { title: "asc" }],
      take: limit,
      select,
    });
  }

  async upsert(p: PaperInput, at: Date) {
    const existing = await this.prisma.pastPaper.findUnique({ where: { sourceUrl: p.sourceUrl }, select: { sha256: true } });
    if (!existing) {
      await this.prisma.pastPaper.create({ data: { ...p, status: "hidden", fetchedAt: at } });
      return "created" as const;
    }
    if (existing.sha256 === p.sha256) return "unchanged" as const;
    await this.prisma.pastPaper.update({
      where: { sourceUrl: p.sourceUrl },
      data: { fileUrl: p.fileUrl, bytes: p.bytes, sha256: p.sha256, title: p.title, fetchedAt: at },
    });
    return "updated" as const;
  }

  async setStatus(id: string, status: "hidden" | "published") {
    const r = await this.prisma.pastPaper.updateMany({ where: { id }, data: { status } });
    return r.count > 0;
  }

  async counts() {
    const [published, hidden] = await Promise.all([
      this.prisma.pastPaper.count({ where: { status: "published" } }),
      this.prisma.pastPaper.count({ where: { status: "hidden" } }),
    ]);
    return { published, hidden };
  }
}
