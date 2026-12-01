import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** The learners' feed (plan v2 Phase 2). Display names and built-in avatars only. */
export const PostAuthor = z
  .object({ id: z.uuid(), displayName: z.string(), avatarId: z.int().nullable(), avatarSeed: z.string().nullable().optional(), avatarStyle: z.string().nullable().optional() })
  .openapi("PostAuthor");

const PostCore = z.object({
  id: z.uuid(),
  kind: z.enum(["text", "doubt", "question", "study_log", "milestone", "mock_score", "repost"]),
  body: z.string(),
  imageUrl: z.string().nullable(),
  trackCode: z.string().nullable(),
  author: PostAuthor,
  likeCount: z.int(),
  commentCount: z.int(),
  repostCount: z.int(),
  likedByMe: z.boolean(),
  savedByMe: z.boolean(),
  repostedByMe: z.boolean(),
  isMine: z.boolean(),
  createdAt: z.iso.datetime(),
});

export const FeedPost = PostCore.extend({ repostOf: PostCore.nullable() }).openapi("FeedPost");

export const FeedQuery = z.object({
  tab: z.enum(["for_you", "mates"]).default("for_you"),
  cursor: z.string().max(200).optional(),
  limit: z.coerce.number().int().min(1).max(30).default(15),
});

export const PageQuery = z.object({
  cursor: z.string().max(200).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

export const FeedPage = z
  .object({ items: z.array(FeedPost), nextCursor: z.string().nullable() })
  .openapi("FeedPage");

export const CreatePostBody = z
  .object({ kind: z.enum(["text", "doubt", "question"]), body: z.string().min(1).max(1500) })
  .strict()
  .openapi("CreatePostBody");

export const SharePostBody = z
  .object({ kind: z.enum(["study_log", "milestone", "mock_score"]), body: z.string().min(1).max(280) })
  .strict()
  .openapi("SharePostBody");

export const ToggleBody = z.object({ on: z.boolean() }).strict().openapi("ToggleBody");

export const PostComment = z
  .object({ id: z.uuid(), body: z.string(), author: PostAuthor, isMine: z.boolean(), createdAt: z.iso.datetime() })
  .openapi("PostComment");

export const CommentPage = z
  .object({ items: z.array(PostComment), nextCursor: z.string().nullable() })
  .openapi("CommentPage");

export const CommentBody = z.object({ body: z.string().min(1).max(600) }).strict().openapi("CommentBody");

export const ReportPostBody = z
  .object({
    targetKind: z.enum(["post", "post_comment"]),
    targetId: z.uuid(),
    reason: z.enum(["harassment", "spam", "hate", "self_harm", "cheating", "other"]),
    note: z.string().max(500).optional(),
  })
  .strict()
  .openapi("ReportPostBody");

export const PublicProfile = z
  .object({
    id: z.uuid(),
    displayName: z.string(),
    avatarId: z.int().nullable(),
    avatarSeed: z.string().nullable().optional(),
    avatarStyle: z.string().nullable().optional(),
    trackCode: z.string().nullable(),
    followers: z.int(),
    following: z.int(),
    posts: z.int(),
    followedByMe: z.boolean(),
    isMe: z.boolean(),
    recentPosts: z.array(FeedPost),
  })
  .openapi("PublicProfile");

export const SearchQuery = z.object({ q: z.string().max(60) });

export const SearchResult = z
  .object({ people: z.array(PostAuthor) })
  .openapi("SearchResult");

export const Deleted = z.object({ deleted: z.boolean() }).openapi("Deleted");
export const ReportedResult = z.object({ reported: z.boolean(), caseId: z.uuid() }).openapi("ReportedResult");

// ------------------------------------------------------------------ Desk (plan v2 Phase 4)

export const DeskFeedQuery = z.object({
  cursor: z.string().max(200).nullish(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

export const DeskFeedPost = z
  .object({
    id: z.uuid(),
    kind: z.string(),
    body: z.string(),
    trackCode: z.string().nullable(),
    authorName: z.string(),
    likeCount: z.int(),
    commentCount: z.int(),
    hidden: z.boolean(),
    createdAt: z.iso.datetime(),
  })
  .openapi("DeskFeedPost");

export const DeskFeedPage = z
  .object({ items: z.array(DeskFeedPost), nextCursor: z.string().nullable(), guidelines: z.array(z.string()) })
  .openapi("DeskFeedPage");

export const DeskFeedHideBody = z
  .object({
    targetKind: z.enum(["post", "post_comment"]),
    targetId: z.uuid(),
    reasonShown: z.string().min(1).max(300),
    internalNote: z.string().max(2000).nullish(),
  })
  .strict()
  .openapi("DeskFeedHideBody");

export const DeskFeedHidden = z
  .object({ caseId: z.uuid(), status: z.string() })
  .openapi("DeskFeedHidden");

export const DeskGrowthSeries = z
  .object({
    key: z.enum(["signups", "activeLearners", "posts", "comments", "focusMinutes", "proPurchases"]),
    label: z.string(),
    points: z.array(z.int()),
    total: z.int(),
    totalKind: z.enum(["sum", "peak"]),
  })
  .openapi("DeskGrowthSeries");

export const DeskGrowth = z
  .object({ days: z.array(z.string()), series: z.array(DeskGrowthSeries), generatedAt: z.iso.datetime() })
  .openapi("DeskGrowth");
