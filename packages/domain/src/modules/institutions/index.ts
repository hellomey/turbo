/**
 * Public API of the `institutions` module (plan v2 Phase 8). Institutions, batches, invite codes, seat plans, seats
 * (learner consent) and consented progress. Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type SettingsPort } from "../../shared/index.js";
import * as svc from "./application/institutions-service.js";
import { PrismaInstitutionsStore } from "./infrastructure/prisma-institutions-store.js";
import { weeklyProgress } from "./infrastructure/prisma-progress.js";

export const InstitutionsModule = { name: "institutions" } as const;

export type { SeatCheckout, InstitutionType, InstitutionStatus, Caller, InstitutionsDeps, InstitutionsStore, InstitutionRow, BatchRow, InviteRow, PlanRow, SeatRow, SeatEnd, WeeklyProgress } from "./application/institutions-service.js";
export { generateBatchCode, istWeek } from "./application/institutions-service.js";
export { NOTICE_VERSION, currentNotice } from "./domain/notice.js";

export interface InstitutionsApi {
  // Desk. Every call re-checks the caller against the institution on the server.
  list(c: svc.Caller): ReturnType<typeof svc.listInstitutions>;
  get(c: svc.Caller, id: string): ReturnType<typeof svc.getInstitution>;
  create(c: svc.Caller, input: Parameters<typeof svc.createInstitution>[2]): ReturnType<typeof svc.createInstitution>;
  update(c: svc.Caller, id: string, patch: Parameters<typeof svc.updateInstitution>[3]): ReturnType<typeof svc.updateInstitution>;
  createBatch(c: svc.Caller, institutionId: string, input: Parameters<typeof svc.createBatch>[3]): ReturnType<typeof svc.createBatch>;
  updateBatch(c: svc.Caller, institutionId: string, batchId: string, patch: Parameters<typeof svc.updateBatch>[4]): ReturnType<typeof svc.updateBatch>;
  rotateInvite(c: svc.Caller, institutionId: string, batchId: string, expiresInDays?: number): ReturnType<typeof svc.rotateInvite>;
  createSeatPlan(c: svc.Caller, institutionId: string, input: Parameters<typeof svc.createSeatPlan>[3]): ReturnType<typeof svc.createSeatPlan>;
  cancelSeatPlan(c: svc.Caller, institutionId: string, planId: string): ReturnType<typeof svc.cancelSeatPlan>;
  addAdmin(c: svc.Caller, institutionId: string, email: string): ReturnType<typeof svc.addInstitutionAdmin>;
  removeAdmin(c: svc.Caller, institutionId: string, userId: string): ReturnType<typeof svc.removeInstitutionAdmin>;
  removeSeat(c: svc.Caller, institutionId: string, seatId: string): ReturnType<typeof svc.removeSeat>;
  progress(c: svc.Caller, institutionId: string, batchId: string): ReturnType<typeof svc.batchProgress>;
  exportProgress(c: svc.Caller, institutionId: string, batchId: string): ReturnType<typeof svc.exportBatchProgress>;
  // Learner
  preview(userId: string, code: string): ReturnType<typeof svc.previewCode>;
  join(userId: string, input: Parameters<typeof svc.join>[2]): ReturnType<typeof svc.join>;
  mine(userId: string): ReturnType<typeof svc.myInstitute>;
  leave(userId: string): ReturnType<typeof svc.leave>;
  /** Online purchase of a seat plan through Razorpay (INSTITUTION_ADMIN of this institution, or ADMIN). */
  checkoutSeatPlan(c: svc.Caller, institutionId: string, input: { seats: number; months: number }): ReturnType<typeof svc.checkoutSeatPlan>;
  /** Billing hooks for seat-plan orders (registered with billing.setSeatPlanHooks by the composition root). */
  activatePaidPlan(orderId: string): ReturnType<typeof svc.activatePaidPlan>;
  refundPaidPlan(orderId: string): Promise<void>;
  /** Account deletion hook: ends the seat and its Pro. */
  eraseLearner(userId: string): Promise<void>;
  /** Job: end seats whose plan ended or was cancelled. */
  sweep(opts: { limit: number }): ReturnType<typeof svc.sweep>;
}

export function createInstitutionsModule(
  deps: ({ prisma: PrismaClient } | { store: svc.InstitutionsStore }) &
    Omit<svc.InstitutionsDeps, "store" | "settings" | "randomCode" | "progress"> & { settings?: SettingsPort; randomCode?: () => string; progress?: svc.InstitutionsDeps["progress"] },
): InstitutionsApi {
  const prisma = "prisma" in deps ? deps.prisma : null;
  const d: svc.InstitutionsDeps = {
    store: "prisma" in deps ? new PrismaInstitutionsStore(deps.prisma) : deps.store,
    billing: deps.billing,
    people: deps.people,
    roles: deps.roles,
    tracks: deps.tracks,
    progress: deps.progress ?? { weekly: (ids, from, to) => (prisma ? weeklyProgress(prisma, ids, from, to) : Promise.resolve(new Map())) },
    audit: deps.audit,
    settings: deps.settings ?? codeDefaults,
    clock: deps.clock,
    randomCode: deps.randomCode ?? svc.generateBatchCode,
  };
  return {
    list: (c) => svc.listInstitutions(d, c),
    get: (c, id) => svc.getInstitution(d, c, id),
    create: (c, i) => svc.createInstitution(d, c, i),
    update: (c, id, p) => svc.updateInstitution(d, c, id, p),
    createBatch: (c, i, b) => svc.createBatch(d, c, i, b),
    updateBatch: (c, i, b, p) => svc.updateBatch(d, c, i, b, p),
    rotateInvite: (c, i, b, days) => svc.rotateInvite(d, c, i, b, days),
    createSeatPlan: (c, i, p) => svc.createSeatPlan(d, c, i, p),
    cancelSeatPlan: (c, i, p) => svc.cancelSeatPlan(d, c, i, p),
    addAdmin: (c, i, e) => svc.addInstitutionAdmin(d, c, i, e),
    removeAdmin: (c, i, u) => svc.removeInstitutionAdmin(d, c, i, u),
    removeSeat: (c, i, s) => svc.removeSeat(d, c, i, s),
    progress: (c, i, b) => svc.batchProgress(d, c, i, b),
    exportProgress: (c, i, b) => svc.exportBatchProgress(d, c, i, b),
    preview: (u, code) => svc.previewCode(d, u, code),
    join: (u, i) => svc.join(d, u, i),
    mine: (u) => svc.myInstitute(d, u),
    leave: (u) => svc.leave(d, u),
    checkoutSeatPlan: (c, i, input) => svc.checkoutSeatPlan(d, c, i, input),
    activatePaidPlan: (o) => svc.activatePaidPlan(d, o),
    refundPaidPlan: (o) => svc.refundPaidPlan(d, o),
    eraseLearner: (u) => svc.eraseLearner(d, u),
    sweep: (o) => svc.sweep(d, o),
  };
}
