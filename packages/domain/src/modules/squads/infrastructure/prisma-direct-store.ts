import type { PrismaClient } from "@heymey/db";
import type { DirectChatRow, DirectMemberRow, DirectMessageRow, DirectStore } from "../application/direct-messages.js";

const bytes = (b: Uint8Array): Buffer => Buffer.from(b);

function msg(r: {
  id: string;
  chatId: string;
  senderId: string;
  ciphertext: Uint8Array;
  nonce: Uint8Array;
  keyVersion: number;
  createdAt: Date;
  expiresAt: Date | null;
  hiddenAt: Date | null;
}): DirectMessageRow {
  return { ...r, ciphertext: bytes(r.ciphertext), nonce: bytes(r.nonce) };
}

/** Direct messages over squads-owned tables (r29). Ciphertext only; the key never reaches this layer. */
export class PrismaDirectStore implements DirectStore {
  constructor(private readonly prisma: PrismaClient) {}

  chat(id: string): Promise<DirectChatRow | null> {
    return this.prisma.directChat.findUnique({ where: { id } });
  }

  chatOfPair(a: string, b: string): Promise<DirectChatRow | null> {
    const [userLow, userHigh] = a < b ? [a, b] : [b, a];
    return this.prisma.directChat.findUnique({ where: { userLow_userHigh: { userLow, userHigh } } });
  }

  async createChat(low: string, high: string, disappearSeconds: number, at: Date): Promise<DirectChatRow> {
    const existing = await this.chatOfPair(low, high);
    if (existing) return existing;
    try {
      return await this.prisma.$transaction(async (tx) => {
        const chat = await tx.directChat.create({ data: { userLow: low, userHigh: high, disappearSeconds, createdAt: at } });
        await tx.directChatMember.createMany({
          data: [
            { chatId: chat.id, userId: low },
            { chatId: chat.id, userId: high },
          ],
        });
        return chat;
      });
    } catch (e) {
      // Two people opened the chat at the same moment: the unique pair wins, the loser reads it.
      const raced = await this.chatOfPair(low, high);
      if (raced) return raced;
      throw e;
    }
  }

  member(chatId: string, userId: string): Promise<DirectMemberRow | null> {
    return this.prisma.directChatMember.findUnique({ where: { chatId_userId: { chatId, userId } } });
  }

  async updateMember(chatId: string, userId: string, patch: { mutedAt?: Date | null; clearedAt?: Date | null; lastReadAt?: Date | null }) {
    await this.prisma.directChatMember.update({ where: { chatId_userId: { chatId, userId } }, data: patch });
  }

  async setDisappear(chatId: string, seconds: number) {
    await this.prisma.directChat.update({ where: { id: chatId }, data: { disappearSeconds: seconds } });
  }

  async addMessage(m: Omit<DirectMessageRow, "id" | "hiddenAt">): Promise<DirectMessageRow> {
    const [row] = await this.prisma.$transaction([
      this.prisma.directMessage.create({
        data: { chatId: m.chatId, senderId: m.senderId, ciphertext: new Uint8Array(m.ciphertext), nonce: new Uint8Array(m.nonce), keyVersion: m.keyVersion, createdAt: m.createdAt, expiresAt: m.expiresAt },
      }),
      this.prisma.directChat.update({ where: { id: m.chatId }, data: { lastMessageAt: m.createdAt } }),
    ]);
    return msg(row);
  }

  async messages(chatId: string, q: { after: Date | null; since: Date | null; now: Date; limit: number }): Promise<DirectMessageRow[]> {
    const rows = await this.prisma.directMessage.findMany({
      where: {
        chatId,
        AND: [
          { OR: [{ expiresAt: null }, { expiresAt: { gt: q.now } }] },
          ...(q.after ? [{ createdAt: { gt: q.after } }] : []),
          ...(q.since ? [{ createdAt: { gt: q.since } }] : []),
        ],
      },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      take: q.limit,
    });
    return rows.reverse().map(msg);
  }

  async message(id: string): Promise<DirectMessageRow | null> {
    const r = await this.prisma.directMessage.findUnique({ where: { id } });
    return r ? msg(r) : null;
  }

  async hide(ids: string[], at: Date) {
    if (ids.length) await this.prisma.directMessage.updateMany({ where: { id: { in: ids } }, data: { hiddenAt: at } });
  }

  async inbox(userId: string, now: Date) {
    const members = await this.prisma.directChatMember.findMany({ where: { userId } });
    if (!members.length) return [];
    const chats = await this.prisma.directChat.findMany({ where: { id: { in: members.map((m) => m.chatId) } } });
    const byChat = new Map(chats.map((c) => [c.id, c]));
    const out: { chat: DirectChatRow; me: DirectMemberRow; last: DirectMessageRow | null; unread: number }[] = [];
    for (const me of members) {
      const chat = byChat.get(me.chatId);
      if (!chat) continue;
      const live = { OR: [{ expiresAt: null }, { expiresAt: { gt: now } }] };
      const since = me.clearedAt ? { createdAt: { gt: me.clearedAt } } : {};
      const [last, unread] = await Promise.all([
        this.prisma.directMessage.findFirst({ where: { chatId: chat.id, hiddenAt: null, AND: [live, since] }, orderBy: [{ createdAt: "desc" }, { id: "desc" }] }),
        this.prisma.directMessage.count({
          where: {
            chatId: chat.id,
            senderId: { not: userId },
            hiddenAt: null,
            AND: [live, since, me.lastReadAt ? { createdAt: { gt: me.lastReadAt } } : {}],
          },
        }),
      ]);
      // A chat with nothing left to show (never written in, or everything expired or cleared) is not listed.
      if (!last) continue;
      out.push({ chat, me, last: msg(last), unread });
    }
    return out;
  }

  async purgeExpired(now: Date, limit: number): Promise<number> {
    const rows = await this.prisma.directMessage.findMany({ where: { expiresAt: { lte: now } }, select: { id: true }, orderBy: { expiresAt: "asc" }, take: limit });
    if (!rows.length) return 0;
    const r = await this.prisma.directMessage.deleteMany({ where: { id: { in: rows.map((x) => x.id) }, expiresAt: { lte: now } } });
    return r.count;
  }

  async forgetUser(userId: string): Promise<number> {
    const chats = await this.prisma.directChat.findMany({ where: { OR: [{ userLow: userId }, { userHigh: userId }] }, select: { id: true } });
    const ids = chats.map((c) => c.id);
    if (!ids.length) return 0;
    const [m] = await this.prisma.$transaction([
      this.prisma.directMessage.deleteMany({ where: { chatId: { in: ids } } }),
      this.prisma.directChatMember.deleteMany({ where: { chatId: { in: ids } } }),
      this.prisma.directChat.deleteMany({ where: { id: { in: ids } } }),
    ]);
    return m.count;
  }
}
