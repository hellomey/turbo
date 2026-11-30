/**
 * Public API of the `focus` module (Study Timer, BOLT-0134): server-timed focus sessions, subject stats, daily planner.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import * as svc from "./application/focus-service.js";
import { PrismaFocusStore } from "./infrastructure/prisma-focus-store.js";

export const FocusModule = { name: "focus" } as const;

export type { FocusStore, SessionRow, TaskRow } from "./application/focus-service.js";
export { istDay, istRange, MAX_SESSION_MINUTES } from "./application/focus-service.js";
export { rankBoard, type RankBoard, type RankEntry, type RankPerson } from "./application/rankings.js";

export interface FocusApi {
  start(userId: string, input: { subject: string; mode: "pomodoro" | "stopwatch"; plannedMinutes: number }): Promise<svc.SessionRow>;
  finish(userId: string, id: string, report: { focusSeconds: number; breakSeconds: number; interruptions: number; completed: boolean }): ReturnType<typeof svc.finish>;
  current(userId: string): Promise<svc.SessionRow | null>;
  stats(userId: string, unit: "day" | "week" | "month"): ReturnType<typeof svc.stats>;
  tasks(userId: string, day: string | null): Promise<svc.TaskRow[]>;
  addTask(userId: string, t: { day?: string | null; title: string; subject?: string | null; plannedMinutes?: number | null }): Promise<svc.TaskRow>;
  setTask(userId: string, id: string, patch: { done?: boolean; title?: string }): Promise<svc.TaskRow>;
  deleteTask(userId: string, id: string): Promise<{ deleted: boolean }>;
  setGoal(userId: string, minutes: number): Promise<{ dailyGoalMinutes: number }>;
  weeklyTotals(userIds: string[]): Promise<Map<string, number>>;
  /** Finished focus seconds per user in the current IST week or month (for rankings). */
  periodTotals(userIds: string[], period: "week" | "month"): ReturnType<typeof svc.periodTotals>;
  studyingNow(userIds: string[]): Promise<Map<string, { subject: string; startedAt: Date }>>;
}

export function createFocusModule(deps: ({ prisma: PrismaClient } | { store: svc.FocusStore }) & { now?: () => Date }): FocusApi {
  const d: svc.FocusDeps = { store: "store" in deps ? deps.store : new PrismaFocusStore(deps.prisma), now: deps.now ?? (() => new Date()) };
  return {
    start: (u, i) => svc.start(d, u, i),
    finish: (u, id, r) => svc.finish(d, u, id, r),
    current: (u) => svc.current(d, u),
    stats: (u, unit) => svc.stats(d, u, unit),
    tasks: (u, day) => svc.tasks(d, u, day),
    addTask: (u, t) => svc.addTask(d, u, t),
    setTask: (u, id, p) => svc.setTask(d, u, id, p),
    deleteTask: (u, id) => svc.deleteTask(d, u, id),
    setGoal: (u, m) => svc.setGoal(d, u, m),
    weeklyTotals: (ids) => svc.weeklyTotals(d, ids),
    periodTotals: (ids, p) => svc.periodTotals(d, ids, p),
    studyingNow: (ids) => svc.studyingNow(d, ids),
  };
}
export * from "./infrastructure/growth-reads.js";
