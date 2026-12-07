import { createHash } from "node:crypto";
import { AiAbuseBlockedError } from "../errors.js";
import type { Clock } from "./types.js";

export type AbuseSignalKind = "rate" | "burst" | "repeat" | "failure_ratio" | "cadence" | "manual";

export interface AbuseSignal {
  subjectId: string;
  kind: AbuseSignalKind;
  action: "throttle" | "block";
  /** Epoch ms when the throttle or block ends. */
  until: number;
}

/** Notified when a signal fires (alerting, Desk review). Never receives prompt text. */
export interface AbuseSignalPort {
  emit(signal: AbuseSignal): void | Promise<void>;
}

export interface AbuseConfig {
  windowMs: number;
  maxPerWindow: number;
  burstWindowMs: number;
  maxBurst: number;
  /** Same prompt hash this many times inside the window. */
  repeatThreshold: number;
  failureMinSamples: number;
  failureRatio: number;
  cadenceMinSamples: number;
  /** Coefficient of variation of the gaps below this looks like a script. */
  cadenceMaxCv: number;
  /** Throttles last until the window frees up; blocks last this long. */
  blockMs: number;
  maxSubjects: number;
}

export const DEFAULT_ABUSE_CONFIG: AbuseConfig = {
  windowMs: 60_000,
  maxPerWindow: 20,
  burstWindowMs: 5_000,
  maxBurst: 5,
  repeatThreshold: 4,
  failureMinSamples: 10,
  failureRatio: 0.8,
  cadenceMinSamples: 8,
  cadenceMaxCv: 0.05,
  blockMs: 5 * 60_000,
  maxSubjects: 10_000,
};

/** Stable hash of the normalised prompt. The text itself is never stored or logged. */
export function hashPrompt(text: string): string {
  return createHash("sha256").update(text.trim().toLowerCase().replace(/\s+/g, " ")).digest("hex").slice(0, 16);
}

interface State {
  times: number[];
  hashes: { t: number; h: string }[];
  outcomes: boolean[];
  blockedUntil: number;
  blockKind: AbuseSignalKind;
}

const KEEP = 30;

export function createAbuseDetector(deps: { clock: Clock; config?: Partial<AbuseConfig>; signals?: AbuseSignalPort }) {
  const clock = deps.clock;
  const cfg = { ...DEFAULT_ABUSE_CONFIG, ...deps.config };
  const subjects = new Map<string, State>();

  function stateOf(id: string): State {
    let s = subjects.get(id);
    if (!s) {
      s = { times: [], hashes: [], outcomes: [], blockedUntil: 0, blockKind: "manual" };
      subjects.set(id, s);
      if (subjects.size > cfg.maxSubjects) subjects.delete(subjects.keys().next().value as string);
    }
    return s;
  }

  async function fire(subjectId: string, s: State, kind: AbuseSignalKind, action: "throttle" | "block", until: number): Promise<never> {
    s.blockedUntil = until;
    s.blockKind = kind;
    try {
      await deps.signals?.emit({ subjectId, kind, action, until });
    } catch {
      /* the signal sink cannot break enforcement */
    }
    throw new AiAbuseBlockedError(kind, Math.max(0, until - clock.now()));
  }

  function looksAutomated(times: number[]): boolean {
    if (times.length < cfg.cadenceMinSamples) return false;
    const recent = times.slice(-cfg.cadenceMinSamples);
    const gaps = recent.slice(1).map((t, i) => t - (recent[i] as number));
    const mean = gaps.reduce((a, b) => a + b, 0) / gaps.length;
    if (mean <= 0) return false;
    const variance = gaps.reduce((a, g) => a + (g - mean) ** 2, 0) / gaps.length;
    return Math.sqrt(variance) / mean < cfg.cadenceMaxCv;
  }

  return {
    /** Call before a request. Throws AiAbuseBlockedError when the caller is throttled or blocked. */
    async check(subjectId: string | undefined, promptHash: string): Promise<void> {
      const id = subjectId ?? "anon";
      const s = stateOf(id);
      const now = clock.now();
      if (s.blockedUntil > now) throw new AiAbuseBlockedError(s.blockKind, s.blockedUntil - now);

      s.times = s.times.filter((t) => now - t < cfg.windowMs).slice(-KEEP);
      s.hashes = s.hashes.filter((x) => now - x.t < cfg.windowMs).slice(-KEEP);
      s.times.push(now);
      s.hashes.push({ t: now, h: promptHash });

      const burst = s.times.filter((t) => now - t < cfg.burstWindowMs).length;
      if (burst > cfg.maxBurst) await fire(id, s, "burst", "throttle", now + cfg.burstWindowMs);
      if (s.times.length > cfg.maxPerWindow) await fire(id, s, "rate", "throttle", (s.times[0] as number) + cfg.windowMs);
      if (s.hashes.filter((x) => x.h === promptHash).length >= cfg.repeatThreshold) {
        await fire(id, s, "repeat", "block", now + cfg.blockMs);
      }
      if (looksAutomated(s.times)) await fire(id, s, "cadence", "block", now + cfg.blockMs);
    },

    /** Call after a request settles. A very high failure ratio blocks the subject. */
    async recordOutcome(subjectId: string | undefined, ok: boolean): Promise<void> {
      const id = subjectId ?? "anon";
      const s = stateOf(id);
      s.outcomes.push(ok);
      if (s.outcomes.length > cfg.failureMinSamples * 2) s.outcomes.shift();
      if (s.outcomes.length < cfg.failureMinSamples) return;
      const failed = s.outcomes.filter((o) => !o).length;
      if (failed / s.outcomes.length >= cfg.failureRatio) {
        s.outcomes = [];
        try {
          await fire(id, s, "failure_ratio", "block", clock.now() + cfg.blockMs);
        } catch {
          /* fire always throws the typed error; here the block just takes effect for the next check */
        }
      }
    },

    /** Operator or Desk can block a subject directly. */
    async block(subjectId: string, ms: number): Promise<void> {
      const s = stateOf(subjectId);
      const until = clock.now() + ms;
      s.blockedUntil = until;
      s.blockKind = "manual";
      await deps.signals?.emit({ subjectId, kind: "manual", action: "block", until });
    },

    isBlocked(subjectId: string): boolean {
      return (subjects.get(subjectId)?.blockedUntil ?? 0) > clock.now();
    },
  };
}
export type AbuseDetector = ReturnType<typeof createAbuseDetector>;
