/**
 * The linear learning path (R22). Topics are ordered by subject, then level (basics first), then order. Inside one
 * subject a topic opens only when every earlier topic is Lit. Pure: callers pass the Lit set.
 */
export interface PathTopic {
  id: string;
  code: string;
  name: string;
  order: number;
  level: "basics" | "core" | "advanced" | "practice";
  subjectCode: string;
  subjectName: string;
  subjectOrder: number;
}

export type PathStatus = "done" | "current" | "locked";

export interface PathItem {
  topicId: string;
  name: string;
  subjectCode: string;
  subjectName: string;
  status: PathStatus;
  blockedBy: { topicId: string; name: string } | null;
}

const LEVEL_RANK = { basics: 0, core: 1, advanced: 2, practice: 3 } as const;

export function pathOrder(a: PathTopic, b: PathTopic): number {
  return (
    a.subjectOrder - b.subjectOrder ||
    a.subjectCode.localeCompare(b.subjectCode) ||
    LEVEL_RANK[a.level] - LEVEL_RANK[b.level] ||
    a.order - b.order ||
    a.code.localeCompare(b.code)
  );
}

export function learningPathOf(topics: readonly PathTopic[], lit: ReadonlySet<string>): { items: PathItem[] } {
  const sorted = [...topics].sort(pathOrder);
  const blocker = new Map<string, { topicId: string; name: string } | null>(); // per subject: first unlit topic so far
  const items: PathItem[] = [];
  for (const t of sorted) {
    const first = blocker.get(t.subjectCode) ?? null;
    const isLit = lit.has(t.id);
    let status: PathStatus;
    let blockedBy: PathItem["blockedBy"] = null;
    if (isLit) status = "done";
    else if (first === null) status = "current";
    else {
      status = "locked";
      blockedBy = first;
    }
    if (!isLit && first === null) blocker.set(t.subjectCode, { topicId: t.id, name: t.name });
    items.push({ topicId: t.id, name: t.name, subjectCode: t.subjectCode, subjectName: t.subjectName, status, blockedBy });
  }
  return { items };
}
