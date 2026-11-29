/**
 * Feature flags and emergency switches (BOLT-0130). Money flags can never be changed from Desk: they need the founder
 * (CLAUDE.md section 3, billing.live). Turning an emergency switch on needs a reason. Every change is audited.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

/** Flags Desk shows even before anyone has set them, with what they do. */
export const KNOWN_FLAGS: Record<string, string> = {
  "billing.live": "Real payments through Razorpay and Play Billing. Founder only.",
  "store.enabled": "Shows the Store tab.",
  "games.clue_poker": "Clue Poker in the Play hub.",
  "games.squad_battles": "Squad Battles.",
  "ai.doubt_help": "AI doubt help in lessons.",
  "squads.chat": "Squad chat.",
  "expo.challenge": "Expo Challenge and sticker codes at the stall.",
};

export const KNOWN_SWITCHES: Record<string, string> = {
  pause_games: "Pause all games at once.",
  pause_store: "Pause the store at once.",
  games_practice_only: "Games run in practice mode only (no prizes).",
};

/** Flags that touch money. Desk shows them but never changes them. */
export function isLockedFlag(key: string): boolean {
  return /^(billing|payments|sparks|price|prices)(\.|$)/.test(key) || key.includes("money");
}

export interface FlagRow {
  key: string;
  enabled: boolean;
  updatedBy: string | null;
  updatedAt: Date | null;
}

export interface SwitchRow {
  key: string;
  on: boolean;
  reason: string | null;
  updatedBy: string | null;
  updatedAt: Date | null;
}

export interface FlagStore {
  flags(): Promise<FlagRow[]>;
  setFlag(key: string, enabled: boolean, by: string): Promise<void>;
  switches(): Promise<SwitchRow[]>;
  setSwitch(key: string, on: boolean, reason: string | null, by: string): Promise<void>;
}

export interface FlagDeps {
  store: FlagStore;
  audit: AuditApi;
}

export async function listFlags(d: FlagDeps) {
  const [flags, switches] = await Promise.all([d.store.flags(), d.store.switches()]);
  const byKey = new Map(flags.map((f) => [f.key, f]));
  const keys = [...new Set([...Object.keys(KNOWN_FLAGS), ...flags.map((f) => f.key)])].sort();
  const sw = new Map(switches.map((s) => [s.key, s]));
  return {
    flags: keys.map((key) => ({
      key,
      description: KNOWN_FLAGS[key] ?? "",
      enabled: byKey.get(key)?.enabled ?? false,
      locked: isLockedFlag(key),
      updatedBy: byKey.get(key)?.updatedBy ?? null,
      updatedAt: byKey.get(key)?.updatedAt ?? null,
    })),
    switches: Object.keys(KNOWN_SWITCHES).map((key) => ({
      key,
      description: KNOWN_SWITCHES[key] ?? "",
      on: sw.get(key)?.on ?? false,
      reason: sw.get(key)?.reason ?? null,
      updatedBy: sw.get(key)?.updatedBy ?? null,
      updatedAt: sw.get(key)?.updatedAt ?? null,
    })),
  };
}

export async function setFlag(d: FlagDeps, actor: Actor, key: string, enabled: boolean) {
  if (isLockedFlag(key)) throw new DomainError("FLAG_LOCKED");
  if (!/^[a-z0-9_.]{3,64}$/.test(key)) throw new DomainError("VALIDATION_FAILED", { field: "key" });
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  await d.store.setFlag(key, enabled, actor.userId);
  await d.audit.record({ actor, action: "flag.set", target: `flag:${key}`, after: { enabled } });
  return { key, enabled };
}

export async function setSwitch(d: FlagDeps, actor: Actor, key: string, on: boolean, reason: string | null) {
  if (!(key in KNOWN_SWITCHES)) throw new DomainError("NOT_FOUND");
  const why = reason?.trim() || null;
  if (on && (!why || why.length < 5)) throw new DomainError("VALIDATION_FAILED", { field: "reason" });
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  await d.store.setSwitch(key, on, why, actor.userId);
  await d.audit.record({ actor, action: "switch.set", target: `switch:${key}`, after: { on, reason: why } });
  return { key, on };
}
