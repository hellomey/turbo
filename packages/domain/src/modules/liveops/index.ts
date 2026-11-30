/**
 * Public API of the `liveops` module. Events, seasons schedule, feature flags, emergency switch, runtime settings.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "../audit/index.js";
import { systemClock, type Actor, type Clock } from "../../shared/index.js";
import * as flags from "./application/flags.js";
import * as settings from "./application/settings.js";
import { PrismaFlagStore } from "./infrastructure/prisma-flag-store.js";
import { PrismaSettingStore } from "./infrastructure/prisma-setting-store.js";

export const LiveopsModule = { name: "liveops" } as const;

export type { FlagRow, FlagStore, SwitchRow } from "./application/flags.js";
export { isLockedFlag, KNOWN_FLAGS, KNOWN_SWITCHES } from "./application/flags.js";
export type { DayCount, DayUser, GrowthKey, GrowthSeries, GrowthSources } from "./application/growth.js";
export { composeGrowth, growthWindow } from "./application/growth.js";
export type { SettingDef, SettingRow, SettingStore } from "./application/settings.js";
export { createSettingsReader, KNOWN_SETTINGS } from "./application/settings.js";

export interface LiveopsApi {
  list(): ReturnType<typeof flags.listFlags>;
  setFlag(actor: Actor, key: string, enabled: boolean): Promise<{ key: string; enabled: boolean }>;
  setSwitch(actor: Actor, key: string, on: boolean, reason: string | null): Promise<{ key: string; on: boolean }>;
  settings(): ReturnType<typeof settings.listSettings>;
  setSetting(actor: Actor, key: string, value: unknown): ReturnType<typeof settings.setSetting>;
}

export function createLiveopsModule(
  deps: ({ prisma: PrismaClient } | { store: flags.FlagStore; settingsStore?: settings.SettingStore }) & {
    audit: AuditApi;
    clock?: Clock;
    /** Called after a setting changes, so this instance's reader drops its cache at once. */
    onSettingChange?: () => void;
  },
): LiveopsApi {
  const d: flags.FlagDeps = { store: "store" in deps ? deps.store : new PrismaFlagStore(deps.prisma), audit: deps.audit };
  const s: settings.SettingDeps = {
    store: "prisma" in deps ? new PrismaSettingStore(deps.prisma) : (deps.settingsStore ?? { all: async () => [], set: async () => {} }),
    audit: deps.audit,
    clock: deps.clock ?? systemClock,
    onChange: deps.onSettingChange,
  };
  return {
    list: () => flags.listFlags(d),
    setFlag: (a, k, e) => flags.setFlag(d, a, k, e),
    setSwitch: (a, k, o, r) => flags.setSwitch(d, a, k, o, r),
    settings: () => settings.listSettings(s),
    setSetting: (a, k, v) => settings.setSetting(s, a, k, v),
  };
}

/** The settings reader other modules get through the SettingsPort (shared), wired by the composition root. */
export function createSettingsReaderFor(deps: { prisma: PrismaClient; clock: Clock }) {
  return settings.createSettingsReader({ store: new PrismaSettingStore(deps.prisma), clock: deps.clock });
}
