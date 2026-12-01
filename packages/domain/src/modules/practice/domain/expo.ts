/** Stall rules (CLAUDE.md section 8, BOLT-0112). Pure. */

export const EXPO_CONFIG = {
  /** Content set loaded by packages/db/prisma/seed/aptitude-content.ts (Source.setName). */
  setName: "expo-challenge-1",
  questionCount: 10,
  secondsPerQuestion: 20,
  ttlMs: 15 * 60_000,
  /** Attempts at a fresh random code before giving up (32^4 = 1,048,576 codes). */
  codeAttempts: 8,
  /** Share of right answers needed for a sticker code: 6 of 10 (founder rule, 2026-11-29). */
  passShare: 0.6,
  /** Leaving the app more often than this during the challenge withholds the sticker. */
  leftAppAllowed: 1,
  /** Checklist step 2 (D-2026-11-30-10): a post of one of these kinds, made after the pass, this long or longer. */
  postKinds: ["milestone", "study_log", "text", "doubt", "question"] as const,
  postMinChars: 20,
  /** The user's own line under the server-written share text. */
  shareLineMax: 200,
} as const;

export interface ExpoAttempt {
  id: string;
  score: number;
  total: number;
  /** null on attempts from before the column existed: never counted as clean. */
  leftApp: number | null;
  /** Screenshots or recordings reported during the attempt (release 2.1); null on older attempts. */
  screenCaptures: number | null;
  submittedAt: Date;
}

/** A pass that counts for the sticker: pass mark reached, app left at most `leftAppAllowed` times, no screen capture. */
export function isCleanPass(a: Pick<ExpoAttempt, "score" | "total" | "leftApp"> & { screenCaptures?: number | null }): boolean {
  return (
    a.total > 0 &&
    a.score >= passMarkFor(a.total) &&
    a.leftApp !== null &&
    a.leftApp <= EXPO_CONFIG.leftAppAllowed &&
    (a.screenCaptures ?? 0) === 0
  );
}

/** The set drawn for a learner of `examCode` (Desk fills it); null when there is no exam. */
export function expoSetFor(examCode: string | null): string | null {
  return examCode ? `expo-challenge-${examCode}` : null;
}

/** Step 1 of the checklist. `since` is the first clean pass (posts after it count); `best` is the best clean score. */
export function challengeStep(attempts: readonly ExpoAttempt[]): { since: Date; best: ExpoAttempt } | null {
  const clean = attempts.filter(isCleanPass);
  if (!clean.length) return null;
  const since = new Date(Math.min(...clean.map((a) => a.submittedAt.getTime())));
  const best = clean.reduce((b, a) => (a.score * b.total > b.score * a.total ? a : b));
  return { since, best };
}

/** The server-written share text. Only the real score and the user's own exam choice go in. */
export function composeShareText(score: number, total: number, examName: string | null, line?: string | null): string {
  const head = `I scored ${score}/${total} in the HeyMey Expo Challenge at CODISSIA.`;
  const exam = examName ? ` Preparing for ${examName}.` : "";
  const own = line?.trim() ? `\n\n${line.trim()}` : "";
  return `${head}${exam}${own}`;
}

/** No 0, O, 1 or I: staff read these aloud from a phone screen. */
export const STICKER_ALPHABET = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
const CODE_RE = /^HM-[2-9A-HJ-NP-Z]{4}$/;

export const STICKER_REDEEM_ROLES = ["OPS", "ADMIN", "SUPPORT_AGENT"] as const;

export type StickerReason = "expo_challenge" | "first_lamp";

/** `randomInt(maxExclusive)` must be a CSPRNG in apps (node:crypto). */
export function newStickerCode(randomInt: (maxExclusive: number) => number): string {
  let s = "HM-";
  for (let i = 0; i < 4; i++) s += STICKER_ALPHABET[randomInt(STICKER_ALPHABET.length)];
  return s;
}

/** " hm-7kqx " -> "HM-7KQX"; anything not in the code format -> null. */
export function normalizeStickerCode(raw: string): string | null {
  const s = raw.trim().toUpperCase();
  return CODE_RE.test(s) ? s : null;
}

export function canRedeemStickerCodes(roles: readonly string[]): boolean {
  return roles.some((r) => (STICKER_REDEEM_ROLES as readonly string[]).includes(r));
}

export interface ExpoKey {
  correctOptionIds: readonly string[];
  explanationMarkdown: string;
}

export interface ExpoGraded {
  score: number;
  total: number;
  results: { questionId: string; correct: boolean; correctOptionId: string; explanation: string }[];
}

/** One result per challenge question, in challenge order. Missing, null or foreign answers are wrong. */
export function gradeExpo(
  questionIds: readonly string[],
  keys: ReadonlyMap<string, ExpoKey>,
  answers: readonly { questionId: string; optionId: string | null }[],
): ExpoGraded {
  const chosen = new Map(answers.map((a) => [a.questionId, a.optionId]));
  const results = questionIds.flatMap((questionId) => {
    const key = keys.get(questionId);
    if (!key) return [];
    const correctOptionId = key.correctOptionIds[0] ?? "";
    const pick = chosen.get(questionId) ?? null;
    return [{ questionId, correct: pick !== null && pick === correctOptionId, correctOptionId, explanation: key.explanationMarkdown }];
  });
  return { score: results.filter((r) => r.correct).length, total: results.length, results };
}

/** Right answers needed for a sticker code when `total` questions were served. */
export function passMarkFor(total: number): number {
  return Math.ceil(total * EXPO_CONFIG.passShare);
}
