import { createHmac } from "node:crypto";
import {
  AiAbuseBlockedError,
  AiBudgetExceededError,
  AiInputTooLargeError,
  AiUnavailableError,
  readBudgetLimits,
  type BudgetLimits,
} from "@heymey/ai-gateway";
import { DomainError, istDayKey } from "../../../shared/index.js";

/**
 * A stable pseudonym for a user in every AI table: an HMAC of the user id, 24 hex characters. The salt is a server
 * secret (`AI_SUBJECT_SALT`). The id cannot be read back from it, but the same user always maps to the same value, so
 * limits work and account erasure can find the rows.
 */
export function aiSubjectId(userId: string, salt: string): string {
  if (!salt) throw new Error("AI_SUBJECT_SALT is required to pseudonymise users");
  return createHmac("sha256", salt).update(userId).digest("hex").slice(0, 24);
}

export interface CounterKeyInfo {
  scope: "user" | "global";
  period: "day" | "month";
  unit: "tokens" | "cost" | "requests" | "once";
  subjectId: string;
}

/**
 * Keys look like `ai:u:<subject>:<2026-12-07|2026-12>:<tokens|cost|requests>[:...]` or `ai:g:<stamp>:<unit>`, and an
 * alert marker ends in `:alert:<percent>`. The table keeps the parts in columns so cleanup and erasure need no parsing.
 */
export function describeCounterKey(key: string): CounterKeyInfo {
  const parts = key.split(":");
  const user = parts[1] === "u";
  const subjectId = user ? (parts[2] ?? "") : "";
  const rest = parts.slice(user ? 3 : 2);
  const stamp = rest[0] ?? "";
  const unit = rest.includes("alert") ? "once" : rest[1] === "cost" ? "cost" : rest[1] === "requests" ? "requests" : "tokens";
  return { scope: user ? "user" : "global", period: stamp.length === 7 ? "month" : "day", unit, subjectId };
}

type Caps = Required<{ [K in keyof BudgetLimits]: number }>;

/**
 * Proposed defaults (the founder confirms them), used whenever the variable is unset or not a whole number. Production
 * is never uncapped: every cap has a finite value. Tokens are input plus output; cost is micro-USD (1_000_000 = $1).
 */
export const SAFE_BUDGET_DEFAULTS: Caps = {
  globalDailyTokens: 500_000,
  globalMonthlyTokens: 10_000_000,
  userDailyTokens: 30_000,
  userMonthlyTokens: 300_000,
  globalDailyCostMicroUsd: 2_000_000,
  globalMonthlyCostMicroUsd: 30_000_000,
  userDailyCostMicroUsd: 100_000,
  userMonthlyCostMicroUsd: 1_000_000,
};

export function safeBudgetLimits(env: Record<string, string | undefined>): Caps {
  const set = readBudgetLimits(env);
  const out = { ...SAFE_BUDGET_DEFAULTS };
  for (const k of Object.keys(out) as (keyof Caps)[]) {
    const v = set[k];
    if (typeof v === "number") out[k] = v;
  }
  return out;
}

export interface DoubtLimits {
  freePerMonth: number;
  proPerDay: number;
}
export const DEFAULT_DOUBT_LIMITS: DoubtLimits = { freePerMonth: 3, proPerDay: 30 };

export interface Allowance {
  period: "day" | "month";
  limit: number;
  /** IST day (2026-12-07) or IST month (2026-12) the count belongs to. */
  stamp: string;
}

/** Plan limit for AI doubt help: Free 3 a month, Pro 30 a day, counted on the IST calendar. */
export function doubtAllowance(pro: boolean, now: Date, limits: DoubtLimits = DEFAULT_DOUBT_LIMITS): Allowance {
  const day = istDayKey(now);
  return pro ? { period: "day", limit: limits.proPerDay, stamp: day } : { period: "month", limit: limits.freePerMonth, stamp: day.slice(0, 7) };
}

const IST_MS = 330 * 60_000;

/** Whole seconds until the next IST day or month begins (a plan limit) at `now`. */
export function secondsUntilAllowanceResets(period: "day" | "month", now: Date): number {
  const ist = new Date(now.getTime() + IST_MS);
  const next = period === "day" ? Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth(), ist.getUTCDate() + 1) : Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth() + 1, 1);
  return Math.max(1, Math.ceil((next - ist.getTime()) / 1000));
}

/** Whole seconds until the next UTC day or month begins (a token or cost budget) at `now`. */
function secondsUntilBudgetResets(period: "day" | "month", now: Date): number {
  const next = period === "day" ? Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() + 1) : Date.UTC(now.getUTCFullYear(), now.getUTCMonth() + 1, 1);
  return Math.max(1, Math.ceil((next - now.getTime()) / 1000));
}

/**
 * Gateway errors to API errors. A learner's own cap is AI_LIMIT_REACHED (with a wait); the shared budget, an open
 * circuit, no provider key and all-models-down are AI_BUSY (the app shows the written explanation instead); an abuse
 * block is AI_SLOW_DOWN with Retry-After; an oversize question is AI_TOO_LARGE. Anything else is not ours: null.
 */
export function aiErrorToDomainError(e: unknown, now: Date): DomainError | null {
  if (e instanceof AiBudgetExceededError) {
    return e.scope === "user"
      ? new DomainError("AI_LIMIT_REACHED", { period: e.period, retryAfterSeconds: secondsUntilBudgetResets(e.period, now) })
      : new DomainError("AI_BUSY", { reason: "budget" });
  }
  if (e instanceof AiAbuseBlockedError) return new DomainError("AI_SLOW_DOWN", { retryAfterSeconds: Math.max(1, Math.ceil(e.retryAfterMs / 1000)) });
  if (e instanceof AiInputTooLargeError) return new DomainError("AI_TOO_LARGE", { reason: e.reason });
  if (e instanceof AiUnavailableError) return new DomainError("AI_BUSY", { reason: e.reason });
  return null;
}
