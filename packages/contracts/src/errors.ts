import { z } from "./zod.js";

/**
 * Stable error codes (blueprint §37). The app switches on `code` and may show `message` directly,
 * so messages are simple English (blueprint §10.2). Codes are NEVER renamed or reused: add new ones.
 */
export const ERROR_CODES = {
  VALIDATION_FAILED: "Some details are not right. Please check and try again.",
  UNAUTHENTICATED: "Please sign in again.",
  FORBIDDEN: "You don't have access to this.",
  NOT_FOUND: "We couldn't find that.",
  RATE_LIMITED: "Too many tries. Please wait a little and try again.",
  IDEMPOTENCY_KEY_REQUIRED: "Something went wrong. Please try again.",
  IDEMPOTENCY_KEY_REUSED: "Something went wrong. Please try again.",
  IDEMPOTENT_RESPONSE_UNAVAILABLE: "This was already done. Please start again.",
  IDEMPOTENCY_IN_PROGRESS: "This is still being processed. Please wait a moment.",
  APP_UPDATE_REQUIRED: "Please update HeyMey to continue.",
  FEATURE_PAUSED: "This is paused for a short time. Please try later.",
  INTERNAL_ERROR: "Something went wrong. Please try again.",

  OTP_INVALID: "That code is not right. Please check your email and try again.",
  OTP_EXPIRED: "That code has expired. Please ask for a new one.",
  OTP_LOCKED: "Too many wrong tries. Please ask for a new code.",
  EMAIL_NOT_ALLOWED: "Please use a different email address.",
  UNDER_18: "HeyMey is for 18+. See you on your 18th birthday.",
  DESK_2FA_REQUIRED: "Enter the code from your authenticator app.",
  TOTP_INVALID: "That authenticator code is not right. Please try again.",
  TOTP_LOCKED: "Too many wrong authenticator codes. Please wait 15 minutes and sign in again.",
  CHALLENGE_EXPIRED: "Your sign-in took too long. Please start again.",
  DESK_NOT_ALLOWED: "HeyMey Desk is only for partners and staff. Please use the HeyMey app.",
  SESSION_REVOKED: "You were signed out. Please sign in again.",
  CONSENT_REQUIRED: "Please tick 'Run my HeyMey account' to continue. The other choices are optional.",
  EXAM_NOT_FOUND: "We couldn't find that exam.",
  LESSON_NOT_FOUND: "This lesson is not ready yet.",

  PRACTICE_DAILY_LIMIT: "You've used today's free questions. More open tomorrow at 12 AM.",
  AI_LIMIT_REACHED: "You've used your AI help for now.",
  AI_BUSY: "AI help is busy. Here is the written explanation.",
  GAMES_SLEEPING: "Games are sleeping now. They wake up at 5 AM. Study is open.",
  RANKED_DAILY_CAP: "You've played today's 10 ranked duels. Practice duels are open.",
  DUEL_NOT_FOUND: "We couldn't find that duel. Please start a new one.",
  DUEL_ALREADY_SUBMITTED: "This duel is already done. Start a new one.",
  DUEL_NO_QUESTIONS: "There are not enough questions for a duel in this exam yet.",

  // Phase 2: core study (INT-002, BOLT-0008). Added, never renamed.
  TOPIC_NOT_FOUND: "We couldn't find that topic.",
  QUESTION_NOT_FOUND: "We couldn't find that question.",
  CHECK_NOT_AVAILABLE: "This check is not open yet. Finish the step before it first.",
  CHECK_EXPIRED: "Time is up for this check. Please start a new one.",
  CHECK_ALREADY_SUBMITTED: "This check is already done.",
  GOLD_DAILY_LIMIT: "You've tried Gold for this lamp enough today. Try again tomorrow.",
  PRO_REQUIRED: "This is part of HeyMey Pro.",
  PRACTICE_SESSION_CLOSED: "This practice session has ended. Please start a new one.",
  MOCK_NOT_FOUND: "We couldn't find that mock.",
  MOCK_NOT_OPEN: "This mock opens at the scheduled time.",
  MOCK_CLOSED: "This mock is closed.",
  MOCK_MONTHLY_LIMIT: "You've used this month's free full mock. State Mock Sunday is free for everyone.",
  MOCK_DEADLINE_PASSED: "Time is up. Answers saved before the end time are kept.",
  MOCK_ALREADY_SUBMITTED: "This mock is already submitted.",
  PAPER_TYPE_NOT_SUPPORTED: "This type of paper is coming later.",
  RANK_NOT_READY: "The statewide rank is not ready yet. Please check later today.",
  PLAN_NOT_FOUND: "Set up your plan first.",
  REPORT_NOT_FOUND: "We couldn't find that report.",
  WEBHOOK_UNAUTHORIZED: "Not allowed.",
  WEBHOOK_REPLAYED: "Already received.",
  EXAM_CHANGE_ALREADY_REVIEWED: "This change was already reviewed.",
  ALREADY_REVIEWED: "Someone already reviewed this. Open the next item.",
  REVIEW_NOTE_REQUIRED: "Add a short note so the creator knows what to change.",
  ALERT_SOURCE_NOT_OFFICIAL: "Link the official page (tnpsc.gov.in or a Tamil Nadu or Government of India site).",
  SAME_PERSON_APPROVAL: "Someone else must approve this. You wrote it.",
  FLAG_LOCKED: "Money settings cannot be changed from Desk. Ask the founder.",
  PAPERS_SERVICE_NOT_SET_UP: "The papers service is not set up yet. Add PAPERS_SERVICE_URL and PAPERS_SERVICE_SECRET.",
  PAPERS_SERVICE_UNAVAILABLE: "The papers service did not answer. It may be waking up; try again in a minute.",
  SQUAD_NOT_FOUND: "We couldn't find that squad.",
  SQUAD_NOT_MEMBER: "Join this squad first.",
  SQUAD_FULL: "This squad is full. Try another one.",
  SQUAD_LIMIT: "You can be in up to 3 squads. Leave one to join another.",
  SQUAD_INVITE_ONLY: "This squad is invite only. Ask for the invite code.",
  SQUAD_MESSAGE_BLOCKED: "That message can't be sent.",
  SQUAD_RESTRICTED: "You can't do this right now because of a limit on your account. See Warnings and appeals.",
  NUDGE_TOO_SOON: "You nudged them recently. Try again later.",
  FOCUS_NOT_RUNNING: "This focus session already ended.",
  CASE_NOT_FOUND: "We couldn't find that report.",
  CASE_ALREADY_DECIDED: "Someone already decided this. Open the next one.",
  MODERATION_REASON_REQUIRED: "Pick the Community Guidelines reason the user will see.",
  APPEAL_EXISTS: "You already appealed this. We'll reply soon.",
  APPEAL_SAME_MODERATOR: "Another moderator must decide this appeal.",
  TICKET_NOT_FOUND: "We couldn't find that help request.",
  STUDIO_INVALID: "Some fields need fixing before this can be saved.",
  STUDIO_NOT_DRAFT: "Only drafts can be edited or sent for review.",
  REVIEW_SOURCE_MISSING: "This item has no source or no marked answer, so it cannot be verified.",
  SYNC_ACTION_TOO_OLD: "Saved as study history. Rings only change for the last 7 days.",

  // BOLT-0112 stall: expo challenge + sticker codes
  EXPO_CHALLENGE_NOT_FOUND: "We couldn't find that challenge. Please start a new one.",
  EXPO_CHALLENGE_EXPIRED: "Time is up for this challenge. Please start a new one.",
  EXPO_CHALLENGE_ALREADY_SUBMITTED: "This challenge is already done.",
  EXPO_CHALLENGE_UNAVAILABLE: "The challenge is not ready yet. Please try again soon.",
  STICKER_CODE_NOT_FOUND: "This sticker code is not valid.",
  STICKER_CODE_ALREADY_REDEEMED: "This sticker code was already used.",
  ROLE_NOT_ALLOWED: "That role cannot be given from Desk.",
  USER_NOT_FOUND: "We couldn't find that account.",
  LAST_ADMIN: "Desk needs at least one Admin. Give someone else Admin first.",

  FIREWALL_VIOLATION: "This action is not allowed.",
  GUEST_NOT_ALLOWED: "Sign in with your email to use this.",
  PURCHASE_NOT_VERIFIED: "We couldn't confirm this payment yet. If money was taken, we will add your purchase or refund you.",
  SPENDING_LIMIT_REACHED: "This is over the spending limit you set.",
} as const;

export type ErrorCode = keyof typeof ERROR_CODES;

const codes = Object.keys(ERROR_CODES) as [ErrorCode, ...ErrorCode[]];

export const ErrorEnvelope = z
  .object({
    error: z.object({
      code: z.enum(codes),
      message: z.string(),
      details: z.record(z.string(), z.unknown()).optional(),
    }),
  })
  .openapi("ErrorEnvelope");
export type ErrorEnvelope = z.infer<typeof ErrorEnvelope>;
