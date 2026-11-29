import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import { HealthResponse } from "./health.js";
import {
  DeleteAccountBody,
  DeleteAccountResponse,
  DeskTotpEnrollBody,
  DeskTotpEnrollResponse,
  DeskTotpVerifyBody,
  GuestSessionBody,
  OkResponse,
  OtpRequestBody,
  OtpRequestResponse,
  OtpVerifyBody,
  OtpVerifyResponse,
  RefreshBody,
  SessionGranted,
  TokenPair,
} from "./auth.js";
import { ConsentChoicesBody, ConsentNotice, ConsentState, Me, ProfileAnswers, UpdateMeBody } from "./users.js";
import { EligibilityCheckBody, EligibilityResult, ExamCode, ExamDetail, ExamList, UserExams, UserExamsBody } from "./exams.js";
import { GlossaryList, GlossaryQuery, Lesson, StudyMap } from "./study.js";
import { studyRoutes } from "./routes-study.js";
import { ExpoChallenge, ExpoChallengeResult, MyStickerCode, RedeemStickerCodeBody, StallStats, StickerCodeRedeemed, SubmitExpoChallengeBody } from "./expo.js";
import { gamesRoutes } from "./routes-games.js";
import {
  LessonForReview,
  QuestionForReview,
  ReportStatusBody,
  ReportStatusResult,
  ReviewDecisionBody,
  ReviewDecisionResult,
  ReviewQueuePage,
  ReviewQueueQuery,
  ReviewReportPage,
  ReviewReportQuery,
  ReviewSummary,
} from "./review.js";
import {
  SaveLessonBody,
  SaveQuestionBody,
  StudioCounts,
  StudioImportBody,
  StudioImportResult,
  StudioListQuery,
  StudioPage,
  StudioSaved,
  StudioSubmitBody,
  StudioTopics,
  StudioTopicsQuery,
} from "./studio.js";
import {
  DeskReplyBody,
  DeskTicket,
  MyTickets,
  MyTicketThread,
  OpenTicketBody,
  ReplyDeleted,
  RevealedEmail,
  SavedReplies,
  SavedReply,
  SaveReplyBody,
  SupportInbox,
  SupportInboxQuery,
  SupportSummary,
  TicketReplyBody,
  TicketUpdateBody,
  TicketUpdated,
} from "./support.js";
import { GrantStaffRoleBody, ResetStaffTotpBody, RevokeStaffRoleBody, StaffList, StaffRoleChanged, StaffTotpReset } from "./staff.js";
const uuidParam = (name: string) => z.object({ [name]: z.uuid() });

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const errors = { 400: err("Validation failed"), 429: err("Rate limited (see Retry-After)") };
const authErrors = { ...errors, 401: err("Not signed in"), 403: err("Not allowed") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];

/**
 * Every HTTP route the API exposes, with who may call it, whether it needs an Idempotency-Key and its
 * rate limits. The API enforces exactly this list (apps/api/src/platform) and a contract test fails if a
 * route here is missing from the API or vice versa. `pnpm codegen` turns it into openapi.json -> dart/hm_api.
 */
export const routes: HmRoute[] = [
  // ---------------------------------------------------------------- platform
  {
    method: "get", path: "/v1/health", tags: ["platform"], operationId: "getHealth",
    auth: "public", idempotent: false,
    summary: "Liveness + dependency checks",
    responses: { 200: { description: "Healthy", ...json(HealthResponse) }, 503: { description: "Degraded", ...json(HealthResponse) } },
  },

  // ---------------------------------------------------------------- auth (§38)
  {
    method: "post", path: "/v1/auth/otp/request", tags: ["auth"], operationId: "requestOtp",
    auth: "optional", idempotent: true,
    rateLimit: [{ scope: "ip", limit: 10, windowSeconds: 3600 }],
    summary: "Send a 6-digit code. Always 200: never reveals whether the email has an account.",
    request: { headers: idempotency, body: json(OtpRequestBody) },
    responses: { 200: { description: "Queued", ...json(OtpRequestResponse) }, ...errors },
  },
  {
    method: "post", path: "/v1/auth/otp/verify", tags: ["auth"], operationId: "verifyOtp",
    auth: "optional", idempotent: true, sensitiveResponse: true,
    rateLimit: [{ scope: "ip", limit: 30, windowSeconds: 3600 }],
    summary:
      "Exchange email + code for a session bound to this device (or a Desk 2FA challenge). With a guest token it keeps the guest progress (see guestProgress).",
    request: { headers: idempotency, body: json(OtpVerifyBody) },
    responses: { 200: { description: "Signed in, or second factor needed", ...json(OtpVerifyResponse) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/auth/guest", tags: ["auth"], operationId: "startGuestSession",
    auth: "public", idempotent: true, sensitiveResponse: true,
    rateLimit: [{ scope: "ip", limit: 60, windowSeconds: 3600 }],
    summary: "Try HeyMey without an email (18+ only). Guest sessions last 30 days; sign in with email to keep progress.",
    request: { headers: idempotency, body: json(GuestSessionBody) },
    responses: { 200: { description: "Guest signed in", ...json(TokenPair) }, ...errors, 422: err("Under 18 (UNDER_18)") },
  },
  {
    method: "post", path: "/v1/auth/refresh", tags: ["auth"], operationId: "refreshSession",
    auth: "public", idempotent: true, sensitiveResponse: true,
    rateLimit: [{ scope: "ip", limit: 120, windowSeconds: 3600 }],
    summary: "Rotate the refresh token. Re-using an old one revokes the whole session family.",
    request: { headers: idempotency, body: json(RefreshBody) },
    responses: { 200: { description: "New pair", ...json(TokenPair) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/auth/logout", tags: ["auth"], operationId: "logout",
    auth: "user", idempotent: true, security: bearer,
    summary: "End this session.",
    request: { headers: idempotency },
    responses: { 200: { description: "Signed out", ...json(OkResponse) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/auth/logout-all", tags: ["auth"], operationId: "logoutAll",
    auth: "user", idempotent: true, security: bearer,
    summary: "Log out of all devices.",
    request: { headers: idempotency },
    responses: { 200: { description: "All sessions ended", ...json(OkResponse) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/auth/desk/totp/enroll", tags: ["auth", "desk"], operationId: "enrollDeskTotp",
    auth: "public", idempotent: true, sensitiveResponse: true,
    rateLimit: [{ scope: "ip", limit: 10, windowSeconds: 3600 }],
    summary: "First Desk sign-in: create the authenticator secret for this staff/partner account.",
    request: { headers: idempotency, body: json(DeskTotpEnrollBody) },
    responses: { 200: { description: "Scan this", ...json(DeskTotpEnrollResponse) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/auth/desk/totp/verify", tags: ["auth", "desk"], operationId: "verifyDeskTotp",
    auth: "public", idempotent: true, sensitiveResponse: true,
    rateLimit: [{ scope: "ip", limit: 20, windowSeconds: 3600 }],
    summary: "Complete Desk sign-in with the authenticator code.",
    request: { headers: idempotency, body: json(DeskTotpVerifyBody) },
    responses: { 200: { description: "Desk session", ...json(SessionGranted) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/auth/delete-account", tags: ["auth"], operationId: "deleteAccount",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 5, windowSeconds: 3600 }],
    summary: "Confirm account deletion with a `delete_account` code. 7-day grace period (§38.7).",
    request: { headers: idempotency, body: json(DeleteAccountBody) },
    responses: { 200: { description: "Scheduled", ...json(DeleteAccountResponse) }, ...authErrors },
  },

  // ---------------------------------------------------------------- users (§16, §23, §30)
  {
    method: "get", path: "/v1/me", tags: ["users"], operationId: "getMe",
    auth: "user", idempotent: false, security: bearer,
    responses: { 200: { description: "The signed-in user", ...json(Me) }, ...authErrors },
  },
  {
    method: "patch", path: "/v1/me", tags: ["users"], operationId: "updateMe",
    auth: "user", idempotent: true, security: bearer,
    request: { headers: idempotency, body: json(UpdateMeBody) },
    responses: { 200: { description: "Updated", ...json(Me) }, ...authErrors },
  },
  {
    method: "put", path: "/v1/me/profile", tags: ["users"], operationId: "putProfile",
    auth: "user", idempotent: true, security: bearer,
    summary: "Save the onboarding eligibility answers. Under 18 is refused (UNDER_18).",
    request: { headers: idempotency, body: json(ProfileAnswers) },
    responses: { 200: { description: "Saved", ...json(Me) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/consents/notice", tags: ["users"], operationId: "getConsentNotice",
    auth: "public", idempotent: false,
    summary: "The current DPDP notice: purposes, which are required, nothing pre-ticked.",
    responses: { 200: { description: "Notice", ...json(ConsentNotice) } },
  },
  {
    method: "get", path: "/v1/me/consents", tags: ["users"], operationId: "getMyConsents",
    auth: "user", idempotent: false, security: bearer,
    responses: { 200: { description: "Latest choice per purpose", ...json(ConsentState) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/me/consents", tags: ["users"], operationId: "recordConsents",
    auth: "user", idempotent: true, security: bearer,
    request: { headers: idempotency, body: json(ConsentChoicesBody) },
    responses: { 200: { description: "Recorded", ...json(ConsentState) }, ...authErrors },
  },

  // ---------------------------------------------------------------- exams (§19.1)
  {
    method: "get", path: "/v1/exams", tags: ["exams"], operationId: "listExams",
    auth: "public", idempotent: false,
    responses: { 200: { description: "Published exams", ...json(ExamList) } },
  },
  {
    method: "get", path: "/v1/exams/{code}", tags: ["exams"], operationId: "getExam",
    auth: "public", idempotent: false,
    request: { params: z.object({ code: ExamCode }) },
    responses: { 200: { description: "Exam page", ...json(ExamDetail) }, 404: err("No such exam") },
  },
  {
    method: "post", path: "/v1/eligibility/check", tags: ["exams"], operationId: "checkEligibility",
    auth: "public", idempotent: false,
    rateLimit: [{ scope: "ip", limit: 60, windowSeconds: 600 }],
    summary: "Eligibility Checker. A pure computation: nothing is stored. Under 18 returns UNDER_18.",
    request: { body: json(EligibilityCheckBody) },
    responses: { 200: { description: "Result", ...json(EligibilityResult) }, 422: err("Under 18"), ...errors },
  },
  {
    method: "get", path: "/v1/me/exams", tags: ["exams"], operationId: "getMyExams",
    auth: "user", idempotent: false, security: bearer,
    responses: { 200: { description: "Main exam + up to 2 more", ...json(UserExams) }, ...authErrors },
  },
  {
    method: "put", path: "/v1/me/exams", tags: ["exams"], operationId: "putMyExams",
    auth: "user", idempotent: true, security: bearer,
    request: { headers: idempotency, body: json(UserExamsBody) },
    responses: { 200: { description: "Saved", ...json(UserExams) }, ...authErrors },
  },

  // ---------------------------------------------------------------- study map + lessons (§5.1, §10.6)
  {
    method: "get", path: "/v1/exams/{code}/study-map", tags: ["syllabus"], operationId: "getStudyMap",
    auth: "optional", idempotent: false,
    request: { params: z.object({ code: ExamCode }) },
    responses: { 200: { description: "Subjects and lamps", ...json(StudyMap) }, 404: err("No such exam") },
  },
  {
    method: "get", path: "/v1/topics/{topicId}/lesson", tags: ["content"], operationId: "getLesson",
    auth: "optional", idempotent: false,
    request: { params: z.object({ topicId: z.uuid() }) },
    responses: { 200: { description: "Published lesson", ...json(Lesson) }, 404: err("No lesson yet") },
  },
  {
    method: "get", path: "/v1/glossary", tags: ["syllabus"], operationId: "searchGlossary",
    auth: "public", idempotent: false,
    request: { query: GlossaryQuery },
    responses: { 200: { description: "Tap-to-see meanings", ...json(GlossaryList) } },
  },

  // ---------------------------------------------------------------- Phase 2 core study (BOLT-0008)
  ...studyRoutes,

  // ---------------------------------------------------------------- stall: expo challenge + sticker codes (BOLT-0112)
  {
    method: "get", path: "/v1/expo/challenge", tags: ["expo"], operationId: "startExpoChallenge",
    auth: "user", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 30, windowSeconds: 3600 }],
    summary: "Start a 10-question stall challenge (guests allowed). Answers are never sent; the challenge expires in 15 minutes.",
    responses: { 200: { description: "Challenge", ...json(ExpoChallenge) }, 503: err("No questions yet"), ...authErrors },
  },
  {
    method: "post", path: "/v1/expo/challenge/{challengeId}/submit", tags: ["expo"], operationId: "submitExpoChallenge",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 30, windowSeconds: 3600 }],
    summary: "Grade once on the server. Finishing (any score) earns the user's sticker code.",
    request: { params: z.object({ challengeId: z.uuid() }), headers: idempotency, body: json(SubmitExpoChallengeBody) },
    responses: {
      200: { description: "Result", ...json(ExpoChallengeResult) },
      404: err("No such challenge"), 409: err("Already submitted or expired"), ...authErrors,
    },
  },
  {
    method: "get", path: "/v1/me/sticker-code", tags: ["expo"], operationId: "getMyStickerCode",
    auth: "user", idempotent: false, security: bearer,
    summary: "My sticker code, earned by passing the expo challenge without leaving the app. One per person. null until earned.",
    responses: { 200: { description: "Code", ...json(MyStickerCode) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/admin/staff", tags: ["roles", "desk"], operationId: "listStaff",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.",
    responses: { 200: { description: "Staff", ...json(StaffList) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/admin/staff/grant", tags: ["roles", "desk"], operationId: "grantStaffRole",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 60, windowSeconds: 600 }],
    summary: "Admin Desk: give a Desk role by email. Creates the account if it has never signed in. Role ADMIN. Audited.",
    request: { headers: idempotency, body: json(GrantStaffRoleBody) },
    responses: { 200: { description: "Given (changed=false if already held)", ...json(StaffRoleChanged) }, 404: err("USER_NOT_FOUND"), 422: err("ROLE_NOT_ALLOWED"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/admin/staff/revoke", tags: ["roles", "desk"], operationId: "revokeStaffRole",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 60, windowSeconds: 600 }],
    summary: "Admin Desk: take a Desk role away. The last Admin cannot be removed. Role ADMIN. Audited.",
    request: { headers: idempotency, body: json(RevokeStaffRoleBody) },
    responses: { 200: { description: "Removed (changed=false if not held)", ...json(StaffRoleChanged) }, 409: err("LAST_ADMIN"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/admin/staff/reset-authenticator", tags: ["roles", "desk"], operationId: "resetStaffAuthenticator",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 20, windowSeconds: 600 }],
    summary: "Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.",
    request: { headers: idempotency, body: json(ResetStaffTotpBody) },
    responses: { 200: { description: "Reset", ...json(StaffTotpReset) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/review/summary", tags: ["content", "desk"], operationId: "reviewSummary",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Review Desk counts. Role REVIEWER or ADMIN.",
    responses: { 200: { description: "Counts", ...json(ReviewSummary) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/review/queue", tags: ["content", "desk"], operationId: "reviewQueue",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.",
    request: { query: ReviewQueueQuery },
    responses: { 200: { description: "Queue", ...json(ReviewQueuePage) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/review/questions/{questionId}", tags: ["content", "desk"], operationId: "questionForReview",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 600, windowSeconds: 600 }],
    summary: "One question with its marked answer and source. Role REVIEWER or ADMIN.",
    request: { params: uuidParam("questionId") },
    responses: { 200: { description: "Question", ...json(QuestionForReview) }, 404: err("QUESTION_NOT_FOUND"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/review/lessons/{lessonId}", tags: ["content", "desk"], operationId: "lessonForReview",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 600, windowSeconds: 600 }],
    summary: "One lesson with its source. Role REVIEWER or ADMIN.",
    request: { params: uuidParam("lessonId") },
    responses: { 200: { description: "Lesson", ...json(LessonForReview) }, 404: err("LESSON_NOT_FOUND"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/review/decisions", tags: ["content", "desk"], operationId: "reviewDecide",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 600, windowSeconds: 600 }],
    summary: "Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.",
    request: { headers: idempotency, body: json(ReviewDecisionBody) },
    responses: { 200: { description: "Decided", ...json(ReviewDecisionResult) }, 404: err("NOT_FOUND"), 409: err("ALREADY_REVIEWED"), 422: err("REVIEW_NOTE_REQUIRED"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/review/reports", tags: ["content", "desk"], operationId: "reviewReports",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.",
    request: { query: ReviewReportQuery },
    responses: { 200: { description: "Reports", ...json(ReviewReportPage) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/review/reports/{reportId}/status", tags: ["content", "desk"], operationId: "setReportStatus",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.",
    request: { params: uuidParam("reportId"), headers: idempotency, body: json(ReportStatusBody) },
    responses: { 200: { description: "Updated", ...json(ReportStatusResult) }, 404: err("NOT_FOUND"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/studio/summary", tags: ["content", "desk"], operationId: "studioSummary",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.",
    responses: { 200: { description: "Counts", ...json(StudioCounts) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/studio/items", tags: ["content", "desk"], operationId: "studioItems",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "My questions and lessons, newest first. Role CREATOR or ADMIN.",
    request: { query: StudioListQuery },
    responses: { 200: { description: "Items", ...json(StudioPage) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/studio/topics", tags: ["content", "desk"], operationId: "studioTopics",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.",
    request: { query: StudioTopicsQuery },
    responses: { 200: { description: "Topics", ...json(StudioTopics) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/studio/questions/{questionId}", tags: ["content", "desk"], operationId: "studioQuestion",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 600, windowSeconds: 600 }],
    summary: "One of my questions for editing. Role CREATOR or ADMIN.",
    request: { params: uuidParam("questionId") },
    responses: { 200: { description: "Question", ...json(QuestionForReview) }, 404: err("QUESTION_NOT_FOUND"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/studio/lessons/{lessonId}", tags: ["content", "desk"], operationId: "studioLesson",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 600, windowSeconds: 600 }],
    summary: "One of my lessons for editing. Role CREATOR or ADMIN.",
    request: { params: uuidParam("lessonId") },
    responses: { 200: { description: "Lesson", ...json(LessonForReview) }, 404: err("LESSON_NOT_FOUND"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/studio/questions", tags: ["content", "desk"], operationId: "studioSaveQuestion",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.",
    request: { headers: idempotency, body: json(SaveQuestionBody) },
    responses: { 200: { description: "Saved", ...json(StudioSaved) }, 409: err("STUDIO_NOT_DRAFT"), 422: err("STUDIO_INVALID"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/studio/lessons", tags: ["content", "desk"], operationId: "studioSaveLesson",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.",
    request: { headers: idempotency, body: json(SaveLessonBody) },
    responses: { 200: { description: "Saved", ...json(StudioSaved) }, 409: err("STUDIO_NOT_DRAFT"), 422: err("STUDIO_INVALID"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/studio/submit", tags: ["content", "desk"], operationId: "studioSubmit",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Send a draft for review. Role CREATOR or ADMIN. Audited.",
    request: { headers: idempotency, body: json(StudioSubmitBody) },
    responses: { 200: { description: "Sent", ...json(StudioSaved) }, 409: err("STUDIO_NOT_DRAFT"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/studio/import", tags: ["content", "desk"], operationId: "studioImport",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 20, windowSeconds: 600 }],
    summary: "Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.",
    request: { headers: idempotency, body: json(StudioImportBody) },
    responses: { 200: { description: "Imported", ...json(StudioImportResult) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/support/tickets", tags: ["support"], operationId: "openTicket",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 10, windowSeconds: 600 }],
    summary: "Ask for help. Billing requests start at high priority. Never include card details.",
    request: { headers: idempotency, body: json(OpenTicketBody) },
    responses: { 200: { description: "Opened", ...json(MyTicketThread) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/support/tickets", tags: ["support"], operationId: "myTickets",
    auth: "user", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "My help requests, newest first.",
    responses: { 200: { description: "Tickets", ...json(MyTickets) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/support/tickets/{ticketId}", tags: ["support"], operationId: "myTicket",
    auth: "user", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "One of my help requests with replies (internal notes are never included).",
    request: { params: uuidParam("ticketId") },
    responses: { 200: { description: "Thread", ...json(MyTicketThread) }, 404: err("TICKET_NOT_FOUND"), ...authErrors },
  },
  {
    method: "post", path: "/v1/support/tickets/{ticketId}/replies", tags: ["support"], operationId: "replyToMyTicket",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 30, windowSeconds: 600 }],
    summary: "Reply to my help request. Reopens a solved request.",
    request: { params: uuidParam("ticketId"), headers: idempotency, body: json(TicketReplyBody) },
    responses: { 200: { description: "Thread", ...json(MyTicketThread) }, 404: err("TICKET_NOT_FOUND"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/support/summary", tags: ["support", "desk"], operationId: "supportSummary",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Support counts and median first reply this week. Role SUPPORT_AGENT or ADMIN.",
    responses: { 200: { description: "Counts", ...json(SupportSummary) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/support/tickets", tags: ["support", "desk"], operationId: "supportInbox",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Support inbox. Role SUPPORT_AGENT or ADMIN.",
    request: { query: SupportInboxQuery },
    responses: { 200: { description: "Inbox", ...json(SupportInbox) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/support/tickets/{ticketId}", tags: ["support", "desk"], operationId: "supportTicket",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 600, windowSeconds: 600 }],
    summary: "One ticket with internal notes; the user's email is masked. Role SUPPORT_AGENT or ADMIN.",
    request: { params: uuidParam("ticketId") },
    responses: { 200: { description: "Ticket", ...json(DeskTicket) }, 404: err("TICKET_NOT_FOUND"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/support/tickets/{ticketId}/reveal-email", tags: ["support", "desk"], operationId: "supportRevealEmail",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 60, windowSeconds: 600 }],
    summary: "Show the user's email to the agent. Audited. Role SUPPORT_AGENT or ADMIN.",
    request: { params: uuidParam("ticketId"), headers: idempotency },
    responses: { 200: { description: "Email", ...json(RevealedEmail) }, 404: err("TICKET_NOT_FOUND"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/support/tickets/{ticketId}/replies", tags: ["support", "desk"], operationId: "supportReply",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Reply to the user, or add an internal note. Can solve the ticket. Audited. Role SUPPORT_AGENT or ADMIN.",
    request: { params: uuidParam("ticketId"), headers: idempotency, body: json(DeskReplyBody) },
    responses: { 200: { description: "Ticket", ...json(DeskTicket) }, 404: err("TICKET_NOT_FOUND"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/support/tickets/update", tags: ["support", "desk"], operationId: "supportUpdate",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "Assign, unassign, set status or priority on one or more tickets. Audited. Role SUPPORT_AGENT or ADMIN.",
    request: { headers: idempotency, body: json(TicketUpdateBody) },
    responses: { 200: { description: "Updated", ...json(TicketUpdated) }, 404: err("TICKET_NOT_FOUND"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/support/saved-replies", tags: ["support", "desk"], operationId: "savedReplies",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 300, windowSeconds: 600 }],
    summary: "Saved replies, most used first. Role SUPPORT_AGENT or ADMIN.",
    responses: { 200: { description: "Replies", ...json(SavedReplies) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/support/saved-replies", tags: ["support", "desk"], operationId: "saveSavedReply",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "Create or edit a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.",
    request: { headers: idempotency, body: json(SaveReplyBody) },
    responses: { 200: { description: "Saved", ...json(SavedReply) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/support/saved-replies/{replyId}/delete", tags: ["support", "desk"], operationId: "deleteSavedReply",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "Delete a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.",
    request: { params: uuidParam("replyId"), headers: idempotency },
    responses: { 200: { description: "Deleted", ...json(ReplyDeleted) }, 404: err("NOT_FOUND"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/stall", tags: ["expo", "desk"], operationId: "getStallStats",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.",
    responses: { 200: { description: "Counts", ...json(StallStats) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/sticker-codes/redeem", tags: ["expo", "desk"], operationId: "redeemStickerCode",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.",
    request: { headers: idempotency, body: json(RedeemStickerCodeBody) },
    responses: {
      200: { description: "Give a sticker", ...json(StickerCodeRedeemed) },
      404: err("STICKER_CODE_NOT_FOUND"), 409: err("STICKER_CODE_ALREADY_REDEEMED"), ...authErrors,
    },
  },

  // ---------------------------------------------------------------- games (BOLT-0115)
  ...gamesRoutes,
];
