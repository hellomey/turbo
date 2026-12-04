/**
 * Public API of the `squads` module. Squads, members, chat, wake-up nudges (BOLT-0133).
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import { randomInt } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import * as svc from "./application/squads-service.js";
import * as dm from "./application/direct-messages.js";
import type { ChatCipher } from "./domain/chat-crypto.js";
import { PrismaDirectStore } from "./infrastructure/prisma-direct-store.js";
import { PrismaSquadStore } from "./infrastructure/prisma-squad-store.js";

export const SquadsModule = { name: "squads" } as const;

export type { MemberRow, MessageRow, ModerationPort, NudgeRow, SquadRow, SquadStore } from "./application/squads-service.js";
export type { DirectChatRow, DirectDeps, DirectMemberRow, DirectMessageRow, DirectPerson, DirectStore } from "./application/direct-messages.js";
export { DEFAULT_DISAPPEAR_SECONDS, DISAPPEAR_CHOICES, directProblem } from "./application/direct-messages.js";
export { createChatCipher, parseChatKey, type ChatCipher } from "./domain/chat-crypto.js";
export { chatProblem, DEFAULT_CAPACITY, MAX_SQUADS_PER_USER, NUDGE_GAP_HOURS } from "./application/squads-service.js";

type Create = Parameters<typeof svc.create>[2];

export interface SquadsApi {
  discover(userId: string, pref: { district: string | null; examCode: string | null }, scope: "nearby" | "exam" | "all", q: string | null): ReturnType<typeof svc.discover>;
  create(userId: string, input: Create): Promise<svc.SquadRow>;
  /** `minor`: an approved under-18 account joins only with an invite code. */
  join(userId: string, by: { squadId?: string; inviteCode?: string }, opts?: { minor?: boolean }): Promise<svc.SquadRow>;
  leave(userId: string, squadId: string): Promise<{ left: boolean }>;
  mine(userId: string): Promise<svc.SquadRow[]>;
  detail(userId: string, squadId: string): ReturnType<typeof svc.squadDetail>;
  setShowStudying(userId: string, squadId: string, show: boolean): Promise<{ showStudying: boolean }>;
  messages(userId: string, squadId: string, after: Date | null, before: Date | null): ReturnType<typeof svc.messages>;
  post(userId: string, squadId: string, body: string): Promise<svc.MessageRow>;
  report(userId: string, messageId: string, reason: string, note: string | null): Promise<{ reported: boolean; caseId: string }>;
  nudge(userId: string, squadId: string, toUserId: string): Promise<{ nudged: boolean }>;
  myNudges(userId: string): ReturnType<typeof svc.myNudges>;
  seenNudges(userId: string): Promise<{ ok: boolean }>;
  visibleMates(userId: string, squadId: string): Promise<svc.MemberRow[]>;
  rankingInputs(examCode: string): ReturnType<typeof svc.rankingInputs>;
  /** Chats list: my squads with the last message and my unread count. */
  chats(userId: string): ReturnType<typeof svc.chats>;
  /** Mark a squad chat read up to now. */
  markRead(userId: string, squadId: string): Promise<{ ok: boolean }>;
}

/** 8 characters from an alphabet without look-alikes (no 0/O, 1/I/L). */
export function newInviteCode(pick: (n: number) => number = randomInt): string {
  const a = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
  return Array.from({ length: 8 }, () => a[pick(a.length)]).join("");
}

export function createSquadsModule(
  deps: ({ prisma: PrismaClient } | { store: svc.SquadStore }) & {
    moderation: svc.ModerationPort;
    names: svc.SquadDeps["names"];
    now?: () => Date;
    inviteCode?: () => string;
  },
): SquadsApi {
  const d: svc.SquadDeps = {
    store: "store" in deps ? deps.store : new PrismaSquadStore(deps.prisma),
    moderation: deps.moderation,
    names: deps.names,
    now: deps.now ?? (() => new Date()),
    inviteCode: deps.inviteCode ?? (() => newInviteCode()),
  };
  return {
    discover: (u, p, s, q) => svc.discover(d, u, p, s, q),
    create: (u, i) => svc.create(d, u, i),
    join: (u, b, o) => svc.join(d, u, b, o),
    leave: (u, s) => svc.leave(d, u, s),
    mine: (u) => svc.mySquads(d, u),
    detail: (u, s) => svc.squadDetail(d, u, s),
    setShowStudying: (u, s, v) => svc.setShowStudying(d, u, s, v),
    messages: (u, s, a, b) => svc.messages(d, u, s, a, b),
    post: (u, s, b) => svc.post(d, u, s, b),
    report: (u, m, r, n) => svc.report(d, u, m, r, n),
    nudge: (u, s, t) => svc.nudge(d, u, s, t),
    myNudges: (u) => svc.myNudges(d, u),
    seenNudges: (u) => svc.seenNudges(d, u),
    visibleMates: (u, s) => svc.visibleMates(d, u, s),
    rankingInputs: (e) => svc.rankingInputs(d, e),
    chats: (u) => svc.chats(d, u),
    markRead: (u, s) => svc.markRead(d, u, s),
  };
}

/** One-to-one chats (r29): encrypted at rest, disappearing, moderated like squad chat. */
export interface DirectMessagesApi {
  open(userId: string, otherId: string): ReturnType<typeof dm.openChat>;
  send(userId: string, chatId: string, body: string): ReturnType<typeof dm.sendMessage>;
  messages(userId: string, chatId: string, after: Date | null): ReturnType<typeof dm.messages>;
  markRead(userId: string, chatId: string): ReturnType<typeof dm.markRead>;
  settings(userId: string, chatId: string, patch: { muted?: boolean | undefined; disappearSeconds?: number | undefined }): ReturnType<typeof dm.updateSettings>;
  remove(userId: string, chatId: string): ReturnType<typeof dm.deleteChat>;
  chats(userId: string): ReturnType<typeof dm.inbox>;
  report(userId: string, messageId: string, reason: string, note: string | null): ReturnType<typeof dm.reportMessage>;
  /** Purge job: deletes up to `limit` expired messages. */
  purgeExpired(limit: number): ReturnType<typeof dm.purgeExpired>;
  /** Account erasure. */
  forgetUser(userId: string): Promise<number>;
}

export function createDirectMessagesModule(
  deps: ({ prisma: PrismaClient } | { store: dm.DirectStore }) & {
    cipher: ChatCipher;
    moderation: dm.DirectModerationPort;
    people: dm.DirectDeps["people"];
    now?: () => Date;
  },
): DirectMessagesApi {
  const d: dm.DirectDeps = {
    store: "store" in deps ? deps.store : new PrismaDirectStore(deps.prisma),
    cipher: deps.cipher,
    moderation: deps.moderation,
    people: deps.people,
    now: deps.now ?? (() => new Date()),
  };
  return {
    open: (u, o) => dm.openChat(d, u, o),
    send: (u, c, b) => dm.sendMessage(d, u, c, b),
    messages: (u, c, a) => dm.messages(d, u, c, a),
    markRead: (u, c) => dm.markRead(d, u, c),
    settings: (u, c, p) => dm.updateSettings(d, u, c, p),
    remove: (u, c) => dm.deleteChat(d, u, c),
    chats: (u) => dm.inbox(d, u),
    report: (u, m, r, n) => dm.reportMessage(d, u, m, r, n),
    purgeExpired: (n) => dm.purgeExpired(d, n),
    forgetUser: (u) => dm.forgetUser(d, u),
  };
}
