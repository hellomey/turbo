import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import { DeskTrack, DeskTrackList, DeskTrackPatch } from "./exams.js";
import {
  CommentBody,
  CommentPage,
  CreatePostBody,
  Deleted,
  FeedPage,
  FeedPost,
  PostComment,
  PublicProfile,
  ReportedResult,
  ReportPostBody,
  SearchResult,
  SharePostBody,
  ToggleBody,
} from "./feed.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const postId = z.object({ postId: z.uuid() });
const notFound = { 404: err("POST_NOT_FOUND") };

/** The learners' feed (plan v2 Phase 2). */
export const feedRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/feed", tags: ["feed"], operationId: "getFeed",
    auth: "user", idempotent: false, security: bearer,
    summary: "For you (my exam track) or Mates (people I follow and me), newest first.",
    responses: { 200: { description: "Posts", ...json(FeedPage) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/posts", tags: ["feed"], operationId: "createPost",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 3600),
    summary: "Write a post, a doubt or a question. No phone numbers, emails or off-app handles.",
    request: { headers: idempotency, body: json(CreatePostBody) },
    responses: { 200: { description: "Posted", ...json(FeedPost) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/posts/share", tags: ["feed"], operationId: "sharePost",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 3600),
    summary: "Share a real study moment (a session, a lamp, a mock score) after the learner taps Share.",
    request: { headers: idempotency, body: json(SharePostBody) },
    responses: { 200: { description: "Posted", ...json(FeedPost) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/posts/{postId}", tags: ["feed"], operationId: "getPost",
    auth: "user", idempotent: false, security: bearer,
    request: { params: postId },
    responses: { 200: { description: "Post", ...json(FeedPost) }, ...authErrors, ...notFound },
  },
  {
    method: "delete", path: "/v1/posts/{postId}", tags: ["feed"], operationId: "deletePost",
    auth: "user", idempotent: true, security: bearer,
    request: { headers: idempotency, params: postId },
    responses: { 200: { description: "Deleted", ...json(Deleted) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/posts/{postId}/like", tags: ["feed"], operationId: "likePost",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(300, 3600),
    request: { headers: idempotency, params: postId, body: json(ToggleBody) },
    responses: { 200: { description: "Post", ...json(FeedPost) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/posts/{postId}/save", tags: ["feed"], operationId: "savePost",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(300, 3600),
    request: { headers: idempotency, params: postId, body: json(ToggleBody) },
    responses: { 200: { description: "Post", ...json(FeedPost) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/posts/{postId}/repost", tags: ["feed"], operationId: "repost",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 3600),
    request: { headers: idempotency, params: postId },
    responses: { 200: { description: "Reposted", ...json(FeedPost) }, ...authErrors, ...notFound },
  },
  {
    method: "get", path: "/v1/me/saved-posts", tags: ["feed"], operationId: "mySavedPosts",
    auth: "user", idempotent: false, security: bearer,
    responses: { 200: { description: "Saved posts", ...json(FeedPage) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/posts/{postId}/comments", tags: ["feed"], operationId: "listComments",
    auth: "user", idempotent: false, security: bearer,
    request: { params: postId },
    responses: { 200: { description: "Comments, oldest first", ...json(CommentPage) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/posts/{postId}/comments", tags: ["feed"], operationId: "addComment",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(120, 3600),
    request: { headers: idempotency, params: postId, body: json(CommentBody) },
    responses: { 200: { description: "Comment", ...json(PostComment) }, ...authErrors, ...notFound },
  },
  {
    method: "delete", path: "/v1/comments/{commentId}", tags: ["feed"], operationId: "deleteComment",
    auth: "user", idempotent: true, security: bearer,
    request: { headers: idempotency, params: z.object({ commentId: z.uuid() }) },
    responses: { 200: { description: "Deleted", ...json(Deleted) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/posts/report", tags: ["feed"], operationId: "reportPost",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 3600),
    summary: "Report a post or comment to Desk Moderation.",
    request: { headers: idempotency, body: json(ReportPostBody) },
    responses: { 200: { description: "Reported", ...json(ReportedResult) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/people/{userId}/follow", tags: ["feed"], operationId: "followPerson",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(200, 3600),
    request: { headers: idempotency, params: z.object({ userId: z.uuid() }), body: json(ToggleBody) },
    responses: { 200: { description: "Profile", ...json(PublicProfile) }, ...authErrors, 404: err("USER_NOT_FOUND") },
  },
  {
    method: "get", path: "/v1/people/{userId}", tags: ["feed"], operationId: "getPublicProfile",
    auth: "user", idempotent: false, security: bearer,
    summary: "A learner's public profile: display name, avatar, exam, counts and recent posts.",
    request: { params: z.object({ userId: z.uuid() }) },
    responses: { 200: { description: "Profile", ...json(PublicProfile) }, ...authErrors, 404: err("USER_NOT_FOUND") },
  },
  {
    method: "get", path: "/v1/search", tags: ["feed"], operationId: "search",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Find learners by display name.",
    responses: { 200: { description: "Results", ...json(SearchResult) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/tracks", tags: ["exams", "desk"], operationId: "listDeskTracks",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Desk Tracks (plan v2): every exam in the catalogue with its review state. Role OPS or ADMIN.",
    responses: { 200: { description: "Tracks", ...json(DeskTrackList) }, ...authErrors },
  },
  {
    method: "patch", path: "/v1/desk/tracks/{code}", tags: ["exams", "desk"], operationId: "updateDeskTrack",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(240, 600),
    summary: "Publish or hide an exam, mark it verified, set its pattern and notification link. Audited.",
    request: { headers: idempotency, params: z.object({ code: z.string().regex(/^[a-z0-9-]{2,40}$/) }), body: json(DeskTrackPatch) },
    responses: { 200: { description: "Updated", ...json(DeskTrack) }, ...authErrors, 404: err("EXAM_NOT_FOUND") },
  },
];
