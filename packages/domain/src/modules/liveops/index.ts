/**
 * Public API of the `liveops` module. Events, seasons schedule, feature flags, emergency switch.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/index.js";
import * as flags from "./application/flags.js";
import { PrismaFlagStore } from "./infrastructure/prisma-flag-store.js";

export const LiveopsModule = { name: "liveops" } as const;

export type { FlagRow, FlagStore, SwitchRow } from "./application/flags.js";
export { isLockedFlag, KNOWN_FLAGS, KNOWN_SWITCHES } from "./application/flags.js";
export type { DayCount, DayUser, GrowthKey, GrowthSeries, GrowthSources } from "./application/growth.js";
export { composeGrowth, growthWindow } from "./application/growth.js";

export interface LiveopsApi {
  list(): ReturnType<typeof flags.listFlags>;
  setFlag(actor: Actor, key: string, enabled: boolean): Promise<{ key: string; enabled: boolean }>;
  setSwitch(actor: Actor, key: string, on: boolean, reason: string | null): Promise<{ key: string; on: boolean }>;
}

export function createLiveopsModule(deps: ({ prisma: PrismaClient } | { store: flags.FlagStore }) & { audit: AuditApi }): LiveopsApi {
  const d: flags.FlagDeps = { store: "store" in deps ? deps.store : new PrismaFlagStore(deps.prisma), audit: deps.audit };
  return {
    list: () => flags.listFlags(d),
    setFlag: (a, k, e) => flags.setFlag(d, a, k, e),
    setSwitch: (a, k, o, r) => flags.setSwitch(d, a, k, o, r),
  };
}
