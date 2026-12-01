import { DomainError } from "../../../shared/errors.js";
import type { SettingsPort } from "../../../shared/settings.js";

/**
 * The learners' feed (plan v2 §4 Today): For you and Mates. Real posts by real learners only, display names only.
 * Every post and comment passes the same safety rules as squad chat, and reports go to Desk Moderation.
 */
export type PostKind = "text" | "doubt" | "question" | "study_log" | "milestone" | "mock_score" | "repost";
export const USER_POST_KINDS = ["text", "doubt", "question"] as const;

export interface PostRow {
  id: string;
  authorId: string;
  trackCode: string | null;
  kind: PostKind;
  body: string;
  imageUrl: string | null;
  repostOfId: string | null;
  likeCount: number;
  commentCount: number;
  repostCount: number;
  hiddenAt: Date | null;
  createdAt: Date;
}

export interface CommentRow {
  id: string;
  postId: string;
  authorId: string;
  body: string;
  hiddenAt: Date | null;
  createdAt: Date;
}

export interface Cursor {
  at: Date;
  id: string;
}

export interface FeedStore {
  create(p: Omit<PostRow, "id" | "likeCount" | "commentCount" | "repostCount" | "hiddenAt">): Promise<PostRow>;
  get(id: string): Promise<PostRow | null>;
  hide(id: string, at: Date): Promise<void>;
  /** Visible posts, newest first, before the cursor. `authors` limits to those people; `track` puts nothing first, it filters. */
  page(f: { authors: string[] | null; track: string | null; before: Cursor | null; limit: number }): Promise<PostRow[]>;
  byIds(ids: string[]): Promise<PostRow[]>;
  /** Not hidden posts of these kinds by these authors created at or after `since`, newest first. */
  authorPostsSince(authorIds: string[], since: Date, kinds: readonly string[]): Promise<PostRow[]>;
  like(postId: string, userId: string): Promise<boolean>;
  unlike(postId: string, userId: string): Promise<boolean>;
  save(postId: string, userId: string): Promise<boolean>;
  unsave(postId: string, userId: string): Promise<boolean>;
  likedBy(userId: string, postIds: string[]): Promise<Set<string>>;
  savedBy(userId: string, postIds: string[]): Promise<Set<string>>;
  repostedBy(userId: string, postIds: string[]): Promise<Set<string>>;
  saved(userId: string, before: Cursor | null, limit: number): Promise<PostRow[]>;
  addComment(c: { postId: string; authorId: string; body: string; createdAt: Date }): Promise<CommentRow>;
  comments(postId: string, after: Cursor | null, limit: number): Promise<CommentRow[]>;
  comment(id: string): Promise<CommentRow | null>;
  hideComment(id: string, at: Date): Promise<void>;
  follow(followerId: string, followeeId: string): Promise<boolean>;
  unfollow(followerId: string, followeeId: string): Promise<boolean>;
  following(userId: string): Promise<string[]>;
  isFollowing(followerId: string, followeeId: string): Promise<boolean>;
  followCounts(userId: string): Promise<{ followers: number; following: number; posts: number }>;
}

export interface Person {
  id: string;
  displayName: string;
  avatarId: number | null;
  avatarSeed?: string | null;
  avatarStyle?: string | null;
}

export interface FeedDeps {
  store: FeedStore;
  people: {
    people(ids: string[]): Promise<Map<string, Person>>;
    search(q: string, limit: number): Promise<Person[]>;
    trackOf(userId: string): Promise<string | null>;
  };
  moderation: {
    activeRestrictions(userId: string): Promise<{ kind: string }[]>;
    actionedTargets(kind: string, ids: string[]): Promise<Set<string>>;
    fileReport(input: {
      targetKind: string;
      targetId: string;
      targetUserId: string | null;
      snapshot: string;
      context: unknown;
      squadName: string | null;
      reporterId: string | null;
      reason: string;
      note: string | null;
      autoFlagged: boolean;
    }): Promise<{ caseId: string; isNew: boolean }>;
  };
  now: () => Date;
  settings: SettingsPort;
}

const MAX_POST = 1500;
const MAX_COMMENT = 600;

/** What blocks a post or comment, or null. Same spirit as squad chat: no phone numbers, emails or off-app handles. */
export function textProblem(body: string, max: number): string | null {
  const b = body.trim();
  if (b.length === 0) return "Write something first.";
  if (b.length > max) return `Keep it under ${max} characters.`;
  const digits = b.replace(/[\s\-().+]/g, "");
  if (/\d{10,}/.test(digits) || /(\+?91)?[6-9]\d{9}/.test(digits)) return "Phone numbers are not allowed.";
  if (/[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}/i.test(b)) return "Email addresses are not allowed.";
  if (/\b(telegram|whatsapp)\b/i.test(b) || /(t\.me|wa\.me|chat\.whatsapp)/i.test(b)) {
    return "Please keep conversations inside HeyMey.";
  }
  return null;
}

async function assertCanPost(d: FeedDeps, userId: string) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend" || l.kind === "mute")) throw new DomainError("FEED_RESTRICTED");
}

/** A suspended account cannot act on others (likes, follows): those reach other people as notifications and counts. */
async function assertNotSuspended(d: FeedDeps, userId: string) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend")) throw new DomainError("FEED_RESTRICTED");
}

function check(body: string, max: number) {
  const problem = textProblem(body, max);
  if (problem) throw new DomainError("VALIDATION_FAILED", { field: "body", reason: problem });
}

export function encodeCursor(c: Cursor): string {
  return Buffer.from(`${c.at.toISOString()}|${c.id}`).toString("base64url");
}

export function decodeCursor(s: string | null | undefined): Cursor | null {
  if (!s) return null;
  const [at, id] = Buffer.from(s, "base64url").toString("utf8").split("|");
  const date = new Date(at ?? "");
  if (!id || Number.isNaN(date.getTime())) throw new DomainError("VALIDATION_FAILED", { field: "cursor" });
  return { at: date, id };
}

/** Posts as the app shows them: author, counts, my like/save/repost, and the original for a repost. */
async function present(d: FeedDeps, viewer: string, rows: PostRow[]) {
  const originals = await d.store.byIds([...new Set(rows.map((r) => r.repostOfId).filter((x): x is string => !!x))]);
  const all = [...rows, ...originals];
  const ids = all.map((r) => r.id);
  const [people, liked, saved, reposted, actioned] = await Promise.all([
    d.people.people([...new Set(all.map((r) => r.authorId))]),
    d.store.likedBy(viewer, ids),
    d.store.savedBy(viewer, ids),
    d.store.repostedBy(viewer, ids),
    d.moderation.actionedTargets("post", ids),
  ]);
  const one = (r: PostRow) => {
    const a = people.get(r.authorId);
    return {
      id: r.id,
      kind: r.kind,
      body: r.body,
      imageUrl: r.imageUrl,
      trackCode: r.trackCode,
      author: { id: r.authorId, displayName: a?.displayName ?? "Learner", avatarId: a?.avatarId ?? null, avatarSeed: a?.avatarSeed ?? null, avatarStyle: a?.avatarStyle ?? null },
      likeCount: r.likeCount,
      commentCount: r.commentCount,
      repostCount: r.repostCount,
      likedByMe: liked.has(r.id),
      savedByMe: saved.has(r.id),
      repostedByMe: reposted.has(r.id),
      isMine: r.authorId === viewer,
      createdAt: r.createdAt.toISOString(),
    };
  };
  const byId = new Map(originals.map((o) => [o.id, o]));
  return rows
    .filter((r) => !actioned.has(r.id) && people.has(r.authorId))
    .map((r) => {
      const orig = r.repostOfId ? byId.get(r.repostOfId) : undefined;
      return { ...one(r), repostOf: orig && !orig.hiddenAt && !actioned.has(orig.id) ? one(orig) : null };
    })
    .filter((p) => p.kind !== "repost" || p.repostOf !== null);
}

export async function feed(d: FeedDeps, viewer: string, q: { tab: "for_you" | "mates"; cursor?: string | null; limit: number }) {
  const before = decodeCursor(q.cursor);
  let rows: PostRow[];
  if (q.tab === "mates") {
    const following = await d.store.following(viewer);
    rows = await d.store.page({ authors: [viewer, ...following], track: null, before, limit: q.limit + 1 });
  } else {
    // For you: newest posts from learners on my exam track; everyone's posts when I have no track yet.
    const track = await d.people.trackOf(viewer);
    rows = await d.store.page({ authors: null, track, before, limit: q.limit + 1 });
    if (rows.length === 0 && !before && track) rows = await d.store.page({ authors: null, track: null, before: null, limit: q.limit + 1 });
  }
  const page = rows.slice(0, q.limit);
  const last = page.at(-1);
  return {
    items: await present(d, viewer, page),
    nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null,
  };
}

export async function createPost(d: FeedDeps, userId: string, input: { kind: string; body: string }) {
  if (!(USER_POST_KINDS as readonly string[]).includes(input.kind)) throw new DomainError("VALIDATION_FAILED", { field: "kind" });
  check(input.body, await d.settings.int("feed.post_max_length", MAX_POST));
  await assertCanPost(d, userId);
  const row = await d.store.create({
    authorId: userId,
    trackCode: await d.people.trackOf(userId),
    kind: input.kind as PostKind,
    body: input.body.trim(),
    imageUrl: null,
    repostOfId: null,
    createdAt: d.now(),
  });
  return (await present(d, userId, [row]))[0];
}

/**
 * A post written by the system from a real event (lamp lit, mock submitted, study session). Opt-in by the user from
 * the result screen: nothing is posted on anyone's behalf without a tap.
 */
export async function shareActivity(
  d: FeedDeps,
  userId: string,
  input: { kind: "study_log" | "milestone" | "mock_score"; body: string },
  max = 280,
) {
  check(input.body, max);
  await assertCanPost(d, userId);
  const row = await d.store.create({
    authorId: userId,
    trackCode: await d.people.trackOf(userId),
    kind: input.kind,
    body: input.body.trim(),
    imageUrl: null,
    repostOfId: null,
    createdAt: d.now(),
  });
  return (await present(d, userId, [row]))[0];
}

async function visible(d: FeedDeps, postId: string) {
  const p = await d.store.get(postId);
  if (!p || p.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  if ((await d.moderation.actionedTargets("post", [p.id])).has(p.id)) throw new DomainError("POST_NOT_FOUND");
  return p;
}

export async function getPost(d: FeedDeps, viewer: string, postId: string) {
  const p = await visible(d, postId);
  return (await present(d, viewer, [p]))[0] ?? (() => { throw new DomainError("POST_NOT_FOUND"); })();
}

export async function deletePost(d: FeedDeps, userId: string, postId: string) {
  const p = await d.store.get(postId);
  if (!p || p.hiddenAt || p.authorId !== userId) throw new DomainError("POST_NOT_FOUND");
  await d.store.hide(postId, d.now());
  return { deleted: true };
}

export async function setLike(d: FeedDeps, userId: string, postId: string, on: boolean) {
  await visible(d, postId);
  if (on) await assertNotSuspended(d, userId);
  if (on) await d.store.like(postId, userId);
  else await d.store.unlike(postId, userId);
  return getPost(d, userId, postId);
}

export async function setSave(d: FeedDeps, userId: string, postId: string, on: boolean) {
  await visible(d, postId);
  if (on) await d.store.save(postId, userId);
  else await d.store.unsave(postId, userId);
  return getPost(d, userId, postId);
}

/** Reposting a repost shares the original. One repost per person per post. */
export async function repost(d: FeedDeps, userId: string, postId: string) {
  const target = await visible(d, postId);
  const originalId = target.repostOfId ?? target.id;
  const original = await visible(d, originalId);
  if ((await d.store.repostedBy(userId, [original.id])).has(original.id)) return getPost(d, userId, original.id);
  await assertCanPost(d, userId);
  const row = await d.store.create({
    authorId: userId,
    trackCode: await d.people.trackOf(userId),
    kind: "repost",
    body: "",
    imageUrl: null,
    repostOfId: original.id,
    createdAt: d.now(),
  });
  return (await present(d, userId, [row]))[0];
}

export async function saved(d: FeedDeps, userId: string, q: { cursor?: string | null; limit: number }) {
  const rows = await d.store.saved(userId, decodeCursor(q.cursor), q.limit + 1);
  const page = rows.slice(0, q.limit);
  const last = page.at(-1);
  return { items: await present(d, userId, page), nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null };
}

export async function comments(d: FeedDeps, viewer: string, postId: string, q: { cursor?: string | null; limit: number }) {
  await visible(d, postId);
  const rows = await d.store.comments(postId, decodeCursor(q.cursor), q.limit + 1);
  const page = rows.slice(0, q.limit);
  const [people, actioned] = await Promise.all([
    d.people.people([...new Set(page.map((c) => c.authorId))]),
    d.moderation.actionedTargets("post_comment", page.map((c) => c.id)),
  ]);
  const last = page.at(-1);
  return {
    items: page
      .filter((c) => !c.hiddenAt && !actioned.has(c.id) && people.has(c.authorId))
      .map((c) => {
        const a = people.get(c.authorId);
        return {
          id: c.id,
          body: c.body,
          author: { id: c.authorId, displayName: a?.displayName ?? "Learner", avatarId: a?.avatarId ?? null, avatarSeed: a?.avatarSeed ?? null, avatarStyle: a?.avatarStyle ?? null },
          isMine: c.authorId === viewer,
          createdAt: c.createdAt.toISOString(),
        };
      }),
    nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null,
  };
}

export async function addComment(d: FeedDeps, userId: string, postId: string, body: string) {
  await visible(d, postId);
  check(body, await d.settings.int("feed.comment_max_length", MAX_COMMENT));
  await assertCanPost(d, userId);
  const c = await d.store.addComment({ postId, authorId: userId, body: body.trim(), createdAt: d.now() });
  const people = await d.people.people([userId]);
  const a = people.get(userId);
  return {
    id: c.id,
    body: c.body,
    author: { id: userId, displayName: a?.displayName ?? "Learner", avatarId: a?.avatarId ?? null, avatarSeed: a?.avatarSeed ?? null, avatarStyle: a?.avatarStyle ?? null },
    isMine: true,
    createdAt: c.createdAt.toISOString(),
  };
}

export async function deleteComment(d: FeedDeps, userId: string, commentId: string) {
  const c = await d.store.comment(commentId);
  if (!c || c.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  const post = await d.store.get(c.postId);
  // The comment's author or the post's author may remove it.
  if (c.authorId !== userId && post?.authorId !== userId) throw new DomainError("FORBIDDEN");
  await d.store.hideComment(commentId, d.now());
  return { deleted: true };
}

export async function report(
  d: FeedDeps,
  userId: string,
  target: { kind: "post" | "post_comment"; id: string },
  reason: string,
  note: string | null,
) {
  let snapshot: string;
  let author: string;
  if (target.kind === "post") {
    const p = await visible(d, target.id);
    snapshot = p.body;
    author = p.authorId;
  } else {
    const c = await d.store.comment(target.id);
    if (!c || c.hiddenAt) throw new DomainError("POST_NOT_FOUND");
    snapshot = c.body;
    author = c.authorId;
  }
  if (author === userId) throw new DomainError("VALIDATION_FAILED", { field: "targetId" });
  const r = await d.moderation.fileReport({
    targetKind: target.kind,
    targetId: target.id,
    targetUserId: author,
    snapshot,
    context: null,
    squadName: null,
    reporterId: userId,
    reason,
    note: note?.trim() || null,
    autoFlagged: false,
  });
  return { reported: true, caseId: r.caseId };
}

export async function setFollow(d: FeedDeps, userId: string, targetId: string, on: boolean) {
  if (targetId === userId) throw new DomainError("VALIDATION_FAILED", { field: "userId" });
  const people = await d.people.people([targetId]);
  if (!people.has(targetId)) throw new DomainError("USER_NOT_FOUND");
  if (on) await assertNotSuspended(d, userId);
  if (on) await d.store.follow(userId, targetId);
  else await d.store.unfollow(userId, targetId);
  return profile(d, userId, targetId);
}

export async function profile(d: FeedDeps, viewer: string, userId: string) {
  const people = await d.people.people([userId]);
  const p = people.get(userId);
  if (!p) throw new DomainError("USER_NOT_FOUND");
  const [counts, following, track, posts] = await Promise.all([
    d.store.followCounts(userId),
    viewer === userId ? Promise.resolve(false) : d.store.isFollowing(viewer, userId),
    d.people.trackOf(userId),
    d.store.page({ authors: [userId], track: null, before: null, limit: 20 }),
  ]);
  return {
    id: p.id,
    displayName: p.displayName,
    avatarId: p.avatarId,
    avatarSeed: p.avatarSeed ?? null,
    avatarStyle: p.avatarStyle ?? null,
    trackCode: track,
    followers: counts.followers,
    following: counts.following,
    posts: counts.posts,
    followedByMe: following,
    isMe: viewer === userId,
    recentPosts: await present(d, viewer, posts),
  };
}

export async function search(d: FeedDeps, viewer: string, q: string) {
  const term = q.trim();
  if (term.length < 2) return { people: [] };
  const found = (await d.people.search(term, 20)).filter((p) => p.id !== viewer);
  return { people: found.map((p) => ({ id: p.id, displayName: p.displayName, avatarId: p.avatarId, avatarSeed: p.avatarSeed ?? null, avatarStyle: p.avatarStyle ?? null })) };
}

// ------------------------------------------------------------------ Desk (moderators, read-only)

/**
 * Newest posts for the Desk feed view (MODERATOR, ADMIN), whatever the track. Display names only. Posts the author
 * deleted are left out; posts a moderator acted on are listed with `hidden: true` so staff can see what learners no
 * longer see. Reposts are left out: the original is what gets moderated.
 */
export async function deskRecent(d: FeedDeps, q: { cursor?: string | null; limit: number }) {
  const rows = await d.store.page({ authors: null, track: null, before: decodeCursor(q.cursor), limit: q.limit + 1 });
  const page = rows.slice(0, q.limit);
  const posts = page.filter((r) => r.kind !== "repost");
  const ids = posts.map((r) => r.id);
  const [people, actioned] = await Promise.all([
    d.people.people([...new Set(posts.map((r) => r.authorId))]),
    d.moderation.actionedTargets("post", ids),
  ]);
  const last = page.at(-1);
  return {
    items: posts.map((r) => ({
      id: r.id,
      kind: r.kind,
      body: r.body,
      trackCode: r.trackCode,
      authorName: people.get(r.authorId)?.displayName ?? "Learner",
      likeCount: r.likeCount,
      commentCount: r.commentCount,
      hidden: actioned.has(r.id),
      createdAt: r.createdAt.toISOString(),
    })),
    nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null,
  };
}

/** The trusted snapshot and author of a post or comment, for a moderator's hide. */
export async function moderationTarget(d: FeedDeps, kind: "post" | "post_comment", id: string) {
  if (kind === "post") {
    const p = await d.store.get(id);
    if (!p || p.hiddenAt) throw new DomainError("POST_NOT_FOUND");
    return { targetKind: kind, targetId: p.id, targetUserId: p.authorId, snapshot: p.body };
  }
  const c = await d.store.comment(id);
  if (!c || c.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  return { targetKind: kind, targetId: c.id, targetUserId: c.authorId, snapshot: c.body };
}

/**
 * For each `{ userId, since }`, that author's newest post of one of `kinds`, created at or after `since`, with at least
 * `minChars` characters, not deleted and not hidden by a moderator. Used by the stall checklist (D-2026-11-30-10).
 */
export async function latestPostsSince(
  d: FeedDeps,
  pairs: readonly { userId: string; since: Date }[],
  rule: { kinds: readonly PostKind[]; minChars: number },
): Promise<Map<string, { id: string; kind: PostKind; body: string; createdAt: Date }>> {
  const out = new Map<string, { id: string; kind: PostKind; body: string; createdAt: Date }>();
  if (!pairs.length) return out;
  const since = new Map(pairs.map((p) => [p.userId, p.since]));
  const earliest = new Date(Math.min(...pairs.map((p) => p.since.getTime())));
  const rows = (await d.store.authorPostsSince([...since.keys()], earliest, rule.kinds)).filter((r) => {
    const from = since.get(r.authorId);
    return (
      !!from &&
      r.kind !== "repost" &&
      !r.repostOfId &&
      !r.hiddenAt &&
      (rule.kinds as readonly string[]).includes(r.kind) &&
      r.createdAt.getTime() >= from.getTime() &&
      r.body.trim().length >= rule.minChars
    );
  });
  const actioned = await d.moderation.actionedTargets("post", rows.map((r) => r.id));
  for (const r of rows) {
    if (actioned.has(r.id)) continue;
    const prev = out.get(r.authorId);
    if (!prev || prev.createdAt.getTime() < r.createdAt.getTime()) {
      out.set(r.authorId, { id: r.id, kind: r.kind, body: r.body, createdAt: r.createdAt });
    }
  }
  return out;
}
