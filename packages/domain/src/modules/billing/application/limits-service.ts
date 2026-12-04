import { DomainError, istDayKey, type Clock, type SettingsPort } from "../../../shared/index.js";
import { buildLimits, limitReachedError, loadLimitPolicy, mistakesVisible, practiceDailyLimit, trackLimit, type LimitFeature, type LimitPolicy, type LimitUsage, type LimitsView } from "../domain/limits.js";

/** What the limits service reads. Adapters live in the API composition; tests pass fakes. */
export interface LimitsPorts {
  settings: SettingsPort;
  clock: Clock;
  isPro(userId: string): Promise<boolean>;
  level(userId: string): Promise<number>;
  usage(userId: string, now: Date): Promise<LimitUsage>;
  /** Postgres counter for AI doubt help. The AI doubt route is not built yet; this makes it ready. */
  aiDoubt?: AiDoubtCounter;
}

export interface AiDoubtCounter {
  used(userId: string, istDay: string): Promise<number>;
  /** Adds one if fewer than `limit` were used that IST day, in one atomic step. Returns the new count, or null at the limit. */
  tryTake(userId: string, istDay: string, limit: number): Promise<number | null>;
}

export interface LimitsService {
  forUser(userId: string): Promise<LimitsView>;
  /** Throws LIMIT_REACHED (with feature, limit, used, resetsAt, proFeature) when the learner is at the cap. */
  assertWithin(userId: string, feature: LimitFeature): Promise<void>;
  /** Most tracks (exams) this learner may follow. */
  trackCap(userId: string): Promise<number>;
  /** The Desk-set policy, for adapters that need one number (PYQ years, squad size). */
  policy(): Promise<LimitPolicy>;
  isPro(userId: string): Promise<boolean>;
  /** One AI doubt help question: counts it, or throws LIMIT_REACHED (3 a day free, 25 Pro). The route calls this before the AI gateway. */
  consumeAiDoubt(userId: string): Promise<{ used: number; limit: number; remaining: number }>;
  /** Port for `practice`: level-aware daily cap and the free mistakes cap. */
  practiceLimits(): { dailyLimit(userId: string, pro: boolean): Promise<number | null>; mistakesCap(userId: string, pro: boolean): Promise<number | null>; pyqFreeYears(): Promise<number>; statsFreeWeeks(): Promise<number> };
}

export function createLimitsService(p: LimitsPorts): LimitsService {
  const forUser = async (userId: string): Promise<LimitsView> => {
    const now = p.clock.now();
    const [policy, pro, level, usage] = await Promise.all([loadLimitPolicy(p.settings), p.isPro(userId), p.level(userId), p.usage(userId, now)]);
    return buildLimits({ policy, pro, level, now, usage });
  };
  return {
    forUser,
    trackCap: async (userId) => trackLimit(await loadLimitPolicy(p.settings), await p.isPro(userId)),
    policy: () => loadLimitPolicy(p.settings),
    async consumeAiDoubt(userId) {
      if (!p.aiDoubt) throw new DomainError("FEATURE_PAUSED", { feature: "ai_doubt" });
      const view = await forUser(userId);
      const cap = view.limits.find((l) => l.feature === "ai_doubt");
      const limit = cap?.limit ?? 0;
      const taken = await p.aiDoubt.tryTake(userId, istDayKey(p.clock.now()), limit);
      if (taken === null || !cap) throw limitReachedError({ ...(cap as NonNullable<typeof cap>), used: limit, remaining: 0, reached: true });
      return { used: taken, limit, remaining: Math.max(0, limit - taken) };
    },
    isPro: p.isPro,
    async assertWithin(userId, feature) {
      const hit = (await forUser(userId)).limits.find((l) => l.feature === feature);
      if (hit?.reached) throw limitReachedError(hit);
    },
    practiceLimits: () => ({
      dailyLimit: async (userId, pro) => practiceDailyLimit(await loadLimitPolicy(p.settings), await p.level(userId), pro),
      mistakesCap: async (_userId, pro) => mistakesVisible(await loadLimitPolicy(p.settings), pro),
      pyqFreeYears: async () => (await loadLimitPolicy(p.settings)).pyqFreeYears,
      statsFreeWeeks: async () => (await loadLimitPolicy(p.settings)).statsFreeWeeks,
    }),
  };
}
