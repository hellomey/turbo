import type { PrismaClient } from "@heymey/db";
import type { CommentRow, Cursor, FeedStore, PostKind, PostRow } from "../application/feed-service.js";

type P = Omit<PostRow, "kind"> & { kind: string };
const post = (p: P): PostRow => ({ ...p, kind: p.kind as PostKind });

const beforeCursor = (c: Cursor | null) =>
  c ? { OR: [{ createdAt: { lt: c.at } }, { createdAt: c.at, id: { lt: c.id } }] } : {};

export class PrismaFeedStore implements FeedStore {
  constructor(private readonly prisma: PrismaClient) {}

  async create(p: Omit<PostRow, "id" | "likeCount" | "commentCount" | "repostCount" | "hiddenAt">) {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.post.create({ data: p });
      if (p.repostOfId) await tx.post.update({ where: { id: p.repostOfId }, data: { repostCount: { increment: 1 } } });
      return post(row);
    });
  }

  async get(id: string) {
    const r = await this.prisma.post.findUnique({ where: { id } });
    return r ? post(r) : null;
  }

  async hide(id: string, at: Date) {
    const r = await this.prisma.post.update({ where: { id }, data: { hiddenAt: at } });
    if (r.repostOfId) await this.prisma.post.updateMany({ where: { id: r.repostOfId, repostCount: { gt: 0 } }, data: { repostCount: { decrement: 1 } } });
  }

  async page(f: { authors: string[] | null; track: string | null; before: Cursor | null; limit: number }) {
    const rows = await this.prisma.post.findMany({
      where: {
        hiddenAt: null,
        ...(f.authors ? { authorId: { in: f.authors } } : {}),
        ...(f.track ? { trackCode: f.track } : {}),
        ...beforeCursor(f.before),
      },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      take: f.limit,
    });
    return rows.map(post);
  }

  async authorPostsSince(authorIds: string[], since: Date, kinds: readonly string[]) {
    if (!authorIds.length) return [];
    const rows = await this.prisma.post.findMany({
      where: { authorId: { in: authorIds }, hiddenAt: null, kind: { in: [...kinds] }, createdAt: { gte: since } },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      take: 2000,
    });
    return rows.map(post);
  }

  async byIds(ids: string[]) {
    if (!ids.length) return [];
    return (await this.prisma.post.findMany({ where: { id: { in: ids } } })).map(post);
  }

  private async toggle(model: "postLike" | "postSave", postId: string, userId: string, on: boolean) {
    return this.prisma.$transaction(async (tx) => {
      const table = tx[model] as unknown as {
        createMany(a: { data: { postId: string; userId: string }[]; skipDuplicates: boolean }): Promise<{ count: number }>;
        deleteMany(a: { where: { postId: string; userId: string } }): Promise<{ count: number }>;
      };
      const r = on
        ? await table.createMany({ data: [{ postId, userId }], skipDuplicates: true })
        : await table.deleteMany({ where: { postId, userId } });
      if (r.count > 0 && model === "postLike") {
        await tx.post.update({ where: { id: postId }, data: { likeCount: { increment: on ? 1 : -1 } } });
      }
      return r.count > 0;
    });
  }

  like(postId: string, userId: string) {
    return this.toggle("postLike", postId, userId, true);
  }
  unlike(postId: string, userId: string) {
    return this.toggle("postLike", postId, userId, false);
  }
  save(postId: string, userId: string) {
    return this.toggle("postSave", postId, userId, true);
  }
  unsave(postId: string, userId: string) {
    return this.toggle("postSave", postId, userId, false);
  }

  async likedBy(userId: string, postIds: string[]) {
    if (!postIds.length) return new Set<string>();
    const r = await this.prisma.postLike.findMany({ where: { userId, postId: { in: postIds } }, select: { postId: true } });
    return new Set(r.map((x) => x.postId));
  }

  async savedBy(userId: string, postIds: string[]) {
    if (!postIds.length) return new Set<string>();
    const r = await this.prisma.postSave.findMany({ where: { userId, postId: { in: postIds } }, select: { postId: true } });
    return new Set(r.map((x) => x.postId));
  }

  async repostedBy(userId: string, postIds: string[]) {
    if (!postIds.length) return new Set<string>();
    const r = await this.prisma.post.findMany({
      where: { authorId: userId, kind: "repost", hiddenAt: null, repostOfId: { in: postIds } },
      select: { repostOfId: true },
    });
    return new Set(r.map((x) => x.repostOfId).filter((x): x is string => !!x));
  }

  async saved(userId: string, before: Cursor | null, limit: number) {
    const marks = await this.prisma.postSave.findMany({
      where: { userId, ...(before ? { createdAt: { lt: before.at } } : {}) },
      orderBy: { createdAt: "desc" },
      take: limit,
    });
    const rows = await this.byIds(marks.map((m) => m.postId));
    const byId = new Map(rows.map((r) => [r.id, r]));
    // The cursor follows when it was saved, so the page keeps the saved order.
    return marks
      .map((m) => byId.get(m.postId))
      .filter((r): r is PostRow => !!r && !r.hiddenAt)
      .map((r, i) => ({ ...r, createdAt: marks[i]?.createdAt ?? r.createdAt }));
  }

  async addComment(c: { postId: string; authorId: string; body: string; createdAt: Date }) {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.postComment.create({ data: c });
      await tx.post.update({ where: { id: c.postId }, data: { commentCount: { increment: 1 } } });
      return row as CommentRow;
    });
  }

  async comments(postId: string, after: Cursor | null, limit: number) {
    // Comments read oldest first, like a conversation.
    return (await this.prisma.postComment.findMany({
      where: {
        postId,
        hiddenAt: null,
        ...(after ? { OR: [{ createdAt: { gt: after.at } }, { createdAt: after.at, id: { gt: after.id } }] } : {}),
      },
      orderBy: [{ createdAt: "asc" }, { id: "asc" }],
      take: limit,
    })) as CommentRow[];
  }

  async comment(id: string) {
    return (await this.prisma.postComment.findUnique({ where: { id } })) as CommentRow | null;
  }

  async hideComment(id: string, at: Date) {
    const c = await this.prisma.postComment.update({ where: { id }, data: { hiddenAt: at } });
    await this.prisma.post.updateMany({ where: { id: c.postId, commentCount: { gt: 0 } }, data: { commentCount: { decrement: 1 } } });
  }

  async follow(followerId: string, followeeId: string) {
    const r = await this.prisma.follow.createMany({ data: [{ followerId, followeeId }], skipDuplicates: true });
    return r.count > 0;
  }

  async unfollow(followerId: string, followeeId: string) {
    const r = await this.prisma.follow.deleteMany({ where: { followerId, followeeId } });
    return r.count > 0;
  }

  async following(userId: string) {
    const r = await this.prisma.follow.findMany({ where: { followerId: userId }, select: { followeeId: true }, take: 2000 });
    return r.map((x) => x.followeeId);
  }

  async isFollowing(followerId: string, followeeId: string) {
    return (await this.prisma.follow.count({ where: { followerId, followeeId } })) > 0;
  }

  async followCounts(userId: string) {
    const [followers, following, posts] = await Promise.all([
      this.prisma.follow.count({ where: { followeeId: userId } }),
      this.prisma.follow.count({ where: { followerId: userId } }),
      this.prisma.post.count({ where: { authorId: userId, hiddenAt: null, kind: { not: "repost" } } }),
    ]);
    return { followers, following, posts };
  }
}
