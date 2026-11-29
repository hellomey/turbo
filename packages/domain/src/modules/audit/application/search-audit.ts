import type { PrismaClient } from "@heymey/db";

/** Admin Desk audit log (BOLT-0130). Read-only: the log is append-only and nothing here can change it. */
export interface AuditFilter {
  action?: string | undefined;
  actorId?: string | undefined;
  target?: string | undefined;
  from?: Date | undefined;
  to?: Date | undefined;
  /** Rows with id below this (newest first paging). */
  beforeId?: bigint | undefined;
  limit: number;
}

export interface AuditRow {
  id: bigint;
  at: Date;
  actorId: string | null;
  actorRole: string;
  action: string;
  target: string | null;
  before: unknown;
  after: unknown;
}

export async function searchAudit(prisma: PrismaClient, f: AuditFilter): Promise<{ items: AuditRow[]; nextBeforeId: bigint | null }> {
  const rows = await prisma.auditLog.findMany({
    where: {
      ...(f.action ? { action: { startsWith: f.action } } : {}),
      ...(f.actorId ? { actorId: f.actorId } : {}),
      ...(f.target ? { target: { startsWith: f.target } } : {}),
      ...(f.from || f.to ? { at: { ...(f.from ? { gte: f.from } : {}), ...(f.to ? { lte: f.to } : {}) } } : {}),
      ...(f.beforeId ? { id: { lt: f.beforeId } } : {}),
    },
    orderBy: { id: "desc" },
    take: f.limit + 1,
    select: { id: true, at: true, actorId: true, actorRole: true, action: true, target: true, before: true, after: true },
  });
  const items = rows.slice(0, f.limit);
  return { items, nextBeforeId: rows.length > f.limit ? (items.at(-1)?.id ?? null) : null };
}
