/**
 * Public API of the `feed` module (plan v2 Phase 2). Export use cases and types only.
 */
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type SettingsPort } from "../../shared/index.js";
import * as svc from "./application/feed-service.js";
import { PrismaFeedStore } from "./infrastructure/prisma-feed-store.js";

export const FeedModule = { name: "feed" } as const;

export type { FeedDeps, FeedStore, Person, PostKind, PostRow, CommentRow } from "./application/feed-service.js";
export { textProblem, USER_POST_KINDS } from "./application/feed-service.js";

export interface FeedApi {
  feed(viewer: string, q: { tab: "for_you" | "mates"; cursor?: string | null; limit: number }): ReturnType<typeof svc.feed>;
  create(userId: string, input: { kind: string; body: string }): ReturnType<typeof svc.createPost>;
  share(userId: string, input: { kind: "study_log" | "milestone" | "mock_score"; body: string }): ReturnType<typeof svc.shareActivity>;
  /** A server-written milestone post (e.g. the stall result) with a longer limit for the user's optional own line. */
  shareComposed(userId: string, body: string): ReturnType<typeof svc.shareActivity>;
  /** Stall checklist (D-2026-11-30-10): each user's newest qualifying post since a time. */
  latestPostsSince(
    pairs: readonly { userId: string; since: Date }[],
    rule: { kinds: readonly svc.PostKind[]; minChars: number },
  ): ReturnType<typeof svc.latestPostsSince>;
  get(viewer: string, postId: string): ReturnType<typeof svc.getPost>;
  remove(userId: string, postId: string): Promise<{ deleted: boolean }>;
  like(userId: string, postId: string, on: boolean): ReturnType<typeof svc.setLike>;
  save(userId: string, postId: string, on: boolean): ReturnType<typeof svc.setSave>;
  repost(userId: string, postId: string): ReturnType<typeof svc.repost>;
  saved(userId: string, q: { cursor?: string | null; limit: number }): ReturnType<typeof svc.saved>;
  comments(viewer: string, postId: string, q: { cursor?: string | null; limit: number }): ReturnType<typeof svc.comments>;
  comment(userId: string, postId: string, body: string): ReturnType<typeof svc.addComment>;
  removeComment(userId: string, commentId: string): Promise<{ deleted: boolean }>;
  report(userId: string, target: { kind: "post" | "post_comment"; id: string }, reason: string, note: string | null): ReturnType<typeof svc.report>;
  follow(userId: string, targetId: string, on: boolean): ReturnType<typeof svc.setFollow>;
  profile(viewer: string, userId: string): ReturnType<typeof svc.profile>;
  search(viewer: string, q: string): ReturnType<typeof svc.search>;
  /** Desk (MODERATOR, ADMIN): newest posts, read-only, with whether a moderator hid each. */
  deskRecent(q: { cursor?: string | null; limit: number }): ReturnType<typeof svc.deskRecent>;
  /** Desk: trusted snapshot and author for a moderator hide. */
  moderationTarget(kind: "post" | "post_comment", id: string): ReturnType<typeof svc.moderationTarget>;
}

export function createFeedModule(
  deps: ({ prisma: PrismaClient } | { store: svc.FeedStore }) & Omit<svc.FeedDeps, "store" | "now" | "settings"> & { now?: () => Date; settings?: SettingsPort },
): FeedApi {
  const d: svc.FeedDeps = {
    store: "prisma" in deps ? new PrismaFeedStore(deps.prisma) : deps.store,
    people: deps.people,
    moderation: deps.moderation,
    now: deps.now ?? (() => new Date()),
    settings: deps.settings ?? codeDefaults,
  };
  return {
    feed: (v, q) => svc.feed(d, v, q),
    create: (u, i) => svc.createPost(d, u, i),
    share: (u, i) => svc.shareActivity(d, u, i),
    shareComposed: (u, body) => svc.shareActivity(d, u, { kind: "milestone", body }, 500),
    latestPostsSince: (pairs, rule) => svc.latestPostsSince(d, pairs, rule),
    get: (v, id) => svc.getPost(d, v, id),
    remove: (u, id) => svc.deletePost(d, u, id),
    like: (u, id, on) => svc.setLike(d, u, id, on),
    save: (u, id, on) => svc.setSave(d, u, id, on),
    repost: (u, id) => svc.repost(d, u, id),
    saved: (u, q) => svc.saved(d, u, q),
    comments: (v, id, q) => svc.comments(d, v, id, q),
    comment: (u, id, b) => svc.addComment(d, u, id, b),
    removeComment: (u, id) => svc.deleteComment(d, u, id),
    report: (u, t, r, n) => svc.report(d, u, t, r, n),
    follow: (u, t, on) => svc.setFollow(d, u, t, on),
    profile: (v, u) => svc.profile(d, v, u),
    search: (v, q) => svc.search(d, v, q),
    deskRecent: (q) => svc.deskRecent(d, q),
    moderationTarget: (k, id) => svc.moderationTarget(d, k, id),
  };
}
export * from "./infrastructure/growth-reads.js";
