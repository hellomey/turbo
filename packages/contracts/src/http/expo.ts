import { z } from "../zod.js";

/** Stall (CLAUDE.md section 8): the 10-question expo challenge and the one-per-user sticker code. BOLT-0112. */

export const ExpoChallenge = z
  .object({
    challengeId: z.uuid(),
    /** Never carries the correct answers; grading happens on submit. */
    questions: z.array(
      z.object({
        id: z.uuid(),
        stem: z.string(),
        options: z.array(z.object({ id: z.string(), text: z.string() })),
      }),
    ),
    secondsPerQuestion: z.number().int().positive(),
  })
  .openapi("ExpoChallenge");

export const SubmitExpoChallengeBody = z
  .object({
    answers: z
      .array(
        z.object({
          questionId: z.uuid(),
          /** null = no answer in time. */
          optionId: z.string().min(1).max(16).nullable(),
          ms: z.number().int().min(0).max(600_000),
        }),
      )
      .max(50),
    /** Times the app went to the background during the challenge (switching apps, e.g. to search). */
    leftApp: z.number().int().min(0).max(100).optional(),
  })
  .openapi("SubmitExpoChallengeBody");

/** Sticker codes look like HM-7KQX: 4 characters from an alphabet without 0, O, 1 or I. */
export const StickerCode = z.string().regex(/^HM-[2-9A-HJ-NP-Z]{4}$/).openapi("StickerCodeValue");

export const ExpoChallengeResult = z
  .object({
    score: z.number().int().min(0),
    total: z.number().int().min(0),
    results: z.array(
      z.object({ questionId: z.uuid(), correct: z.boolean(), correctOptionId: z.string(), explanation: z.string() }),
    ),
    stickerCode: StickerCode.nullable(),
    /** Why no sticker code came with this result; null when one did. `needs_post`: passed, now post about it (D-2026-11-30-10). */
    stickerWithheld: z.enum(["low_score", "left_app", "needs_post"]).nullable(),
    /** Right answers needed for a sticker. */
    passMark: z.number().int().min(0),
  })
  .openapi("ExpoChallengeResult");

export const MyStickerCode = z.object({ code: StickerCode.nullable(), redeemed: z.boolean() }).openapi("MyStickerCode");

export const RedeemStickerCodeBody = z
  /** Case and spaces are forgiven: " hm-7kqx " is read as HM-7KQX. */
  .object({ code: z.string().min(1).max(32) })
  .openapi("RedeemStickerCodeBody");

export const StickerCodeRedeemed = z
  /** `redeemed` is always true on success (a boolean rather than a literal, so the Dart client generates cleanly). */
  .object({ redeemed: z.boolean(), redeemedAt: z.iso.datetime() })
  .openapi("StickerCodeRedeemed");

/** Desk stall dashboard (BOLT-0122): live counts for the expo. Only real rows, never padded. */
export const StallStats = z
  .object({
    challengesStarted: z.number().int().min(0),
    challengesSubmitted: z.number().int().min(0),
    /** Submitted attempts that reached the pass mark. */
    challengesPassed: z.number().int().min(0),
    codesIssued: z.number().int().min(0),
    /** People who passed the challenge cleanly (checklist step 1, D-2026-11-30-10). */
    checklistChallengeDone: z.number().int().min(0),
    /** Of those, people who then posted about it (checklist step 2). */
    checklistPostDone: z.number().int().min(0),
    codesRedeemed: z.number().int().min(0),
    recentRedemptions: z.array(z.object({ code: StickerCode, redeemedAt: z.iso.datetime() })).max(20),
    /** This week's board: real users who opted in, by display name only. */
    leaderboard: z.array(z.object({ rank: z.number().int().min(1), displayName: z.string(), xp: z.number().int().min(0) })).max(50),
  })
  .openapi("StallStats");

/**
 * Stall checklist (D-2026-11-30-10): pass the challenge, then post about it on the feed. The sticker code is issued
 * on the server only when both steps are done.
 */
export const ExpoChecklistStep = z
  .object({ key: z.enum(["challenge", "post"]), done: z.boolean(), detail: z.string() })
  .openapi("ExpoChecklistStep");

export const ExpoChecklist = z
  .object({
    steps: z.array(ExpoChecklistStep),
    /** Best clean pass, when there is one. */
    challenge: z
      .object({ score: z.number().int().min(0), total: z.number().int().min(0), passMark: z.number().int().min(0) })
      .nullable(),
    /** The post that counts for step 2. */
    post: z.object({ id: z.uuid(), body: z.string(), createdAt: z.iso.datetime() }).nullable(),
    /** What "Share my result" posts, written by the server from the real score; null until the challenge is passed. */
    shareText: z.string().nullable(),
    /** Null until both steps are done. */
    stickerCode: StickerCode.nullable(),
    redeemed: z.boolean(),
  })
  .openapi("ExpoChecklist");

export const ShareExpoResultBody = z
  /** Optional own line under the server-written text. Same text rules as feed posts. */
  .object({ line: z.string().max(200).optional() })
  .strict()
  .openapi("ShareExpoResultBody");

/** Desk lookup before redeeming: both checklist items and the post, by display name only. */
export const StickerCodeLookup = z
  .object({
    code: StickerCode,
    redeemed: z.boolean(),
    redeemedAt: z.iso.datetime().nullable(),
    challengeDone: z.boolean(),
    challengeScore: z.object({ score: z.number().int().min(0), total: z.number().int().min(0) }).nullable(),
    postDone: z.boolean(),
    post: z.object({ displayName: z.string(), body: z.string(), createdAt: z.iso.datetime() }).nullable(),
  })
  .openapi("StickerCodeLookup");
