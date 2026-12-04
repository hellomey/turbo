/**
 * Direct messages (r29): one chat per pair of people. Text is encrypted at rest (AES-256-GCM, see chat-crypto) and
 * disappears: every chat has a timer (off, 24 hours or 7 days, default 7 days) that stamps `expiresAt` on each message
 * when it is sent. Reads hide expired messages whether or not the purge job has run yet; the job (purgeExpired) only
 * frees the space. Moderation applies as in squad chat: the same text rules, mute and suspension limits, reports with
 * the stored text, and a moderator's action hides the message for both people.
 *
 * Who may start a chat: people who follow each other, or a recipient who allows messages from anyone. The same rule is
 * checked again on every send, so unfollowing stops new messages. Under-18 accounts never message and are never
 * messaged: to everyone else they do not exist.
 */
import { DomainError } from "../../../shared/index.js";
import type { ChatCipher } from "../domain/chat-crypto.js";
import { chatProblem } from "./squads-service.js";

export const DISAPPEAR_CHOICES = [0, 86_400, 604_800] as const;
export type DisappearSeconds = (typeof DISAPPEAR_CHOICES)[number];
export const DEFAULT_DISAPPEAR_SECONDS = 604_800;
export const DIRECT_PAGE = 50;

export interface DirectChatRow {
  id: string;
  userLow: string;
  userHigh: string;
  disappearSeconds: number;
  lastMessageAt: Date | null;
  createdAt: Date;
}

export interface DirectMemberRow {
  chatId: string;
  userId: string;
  mutedAt: Date | null;
  clearedAt: Date | null;
  lastReadAt: Date | null;
}

export interface DirectMessageRow {
  id: string;
  chatId: string;
  senderId: string;
  ciphertext: Buffer;
  nonce: Buffer;
  keyVersion: number;
  createdAt: Date;
  expiresAt: Date | null;
  hiddenAt: Date | null;
}

export interface DirectStore {
  chat(id: string): Promise<DirectChatRow | null>;
  /** The chat of this pair (ids in either order), or null. */
  chatOfPair(a: string, b: string): Promise<DirectChatRow | null>;
  /** Creates the chat and both member rows. If the pair already has one (a race), returns that one. */
  createChat(low: string, high: string, disappearSeconds: number, at: Date): Promise<DirectChatRow>;
  member(chatId: string, userId: string): Promise<DirectMemberRow | null>;
  updateMember(chatId: string, userId: string, patch: { mutedAt?: Date | null; clearedAt?: Date | null; lastReadAt?: Date | null }): Promise<void>;
  setDisappear(chatId: string, seconds: number): Promise<void>;
  addMessage(m: Omit<DirectMessageRow, "id" | "hiddenAt">): Promise<DirectMessageRow>;
  /** Not expired, not hidden-by-store rows after `after` (exclusive) and after `since`, oldest first, at most `limit` (newest ones if more). */
  messages(chatId: string, q: { after: Date | null; since: Date | null; now: Date; limit: number }): Promise<DirectMessageRow[]>;
  message(id: string): Promise<DirectMessageRow | null>;
  hide(ids: string[], at: Date): Promise<void>;
  /** My chats that still hold a message I can see, each with the newest one and my unread count. */
  inbox(userId: string, now: Date): Promise<{ chat: DirectChatRow; me: DirectMemberRow; last: DirectMessageRow | null; unread: number }[]>;
  /** Deletes up to `limit` messages whose expiresAt is at or before `now`. Returns how many. */
  purgeExpired(now: Date, limit: number): Promise<number>;
  /** Account erasure: removes the person's chats, members and messages. Returns messages removed. */
  forgetUser(userId: string): Promise<number>;
}

export interface DirectModerationPort {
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
}

export interface DirectPerson {
  id: string;
  displayName: string;
  avatarId: number | null;
  avatarKey: string | null;
}

export interface DirectDeps {
  store: DirectStore;
  cipher: ChatCipher;
  moderation: DirectModerationPort;
  people: {
    people(ids: string[]): Promise<Map<string, DirectPerson>>;
    isMinor(userId: string): Promise<boolean>;
    mutualFollow(a: string, b: string): Promise<boolean>;
    allowsMessagesFromAnyone(userId: string): Promise<boolean>;
  };
  now: () => Date;
}

const aadOf = (m: { chatId: string; senderId: string }) => `${m.chatId}:${m.senderId}`;
const otherOf = (c: DirectChatRow, me: string) => (c.userLow === me ? c.userHigh : c.userLow);
const isDisappear = (n: number): n is DisappearSeconds => (DISAPPEAR_CHOICES as readonly number[]).includes(n);

/** Same text rules as squad chat, worded for a chat between two people. */
export function directProblem(body: string): string | null {
  return chatProblem(body)?.replace("in squads", "in chats") ?? null;
}

async function assertCanTalk(d: DirectDeps, userId: string) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend")) throw new DomainError("SQUAD_RESTRICTED", { kind: "suspend" });
  if (limits.some((l) => l.kind === "mute")) throw new DomainError("SQUAD_RESTRICTED", { kind: "mute" });
}

async function personOrGone(d: DirectDeps, userId: string): Promise<DirectPerson> {
  const p = (await d.people.people([userId])).get(userId);
  // Deleted and under-18 accounts do not exist for other people.
  if (!p || (await d.people.isMinor(userId))) throw new DomainError("USER_NOT_FOUND");
  return p;
}

async function assertMayMessage(d: DirectDeps, from: string, to: string) {
  if (await d.people.mutualFollow(from, to)) return;
  if (await d.people.allowsMessagesFromAnyone(to)) return;
  throw new DomainError("DM_NOT_ALLOWED");
}

async function mine(d: DirectDeps, userId: string, chatId: string) {
  const chat = await d.store.chat(chatId);
  if (!chat || (chat.userLow !== userId && chat.userHigh !== userId)) throw new DomainError("NOT_FOUND");
  const me = await d.store.member(chatId, userId);
  if (!me) throw new DomainError("NOT_FOUND");
  return { chat, me };
}

function summary(chat: DirectChatRow, me: DirectMemberRow, other: DirectPerson) {
  return {
    chatId: chat.id,
    person: { id: other.id, displayName: other.displayName, avatarId: other.avatarId, avatarKey: other.avatarKey },
    muted: me.mutedAt !== null,
    disappearSeconds: chat.disappearSeconds,
  };
}

/** Opens (and, the first time, creates) my chat with one person. */
export async function openChat(d: DirectDeps, userId: string, otherId: string) {
  if (otherId === userId) throw new DomainError("VALIDATION_FAILED", { field: "userId" });
  const other = await personOrGone(d, otherId);
  await assertCanTalk(d, userId);
  let chat = await d.store.chatOfPair(userId, otherId);
  if (!chat) {
    await assertMayMessage(d, userId, otherId);
    const [low, high] = userId < otherId ? [userId, otherId] : [otherId, userId];
    chat = await d.store.createChat(low, high, DEFAULT_DISAPPEAR_SECONDS, d.now());
  }
  const me = await d.store.member(chat.id, userId);
  if (!me) throw new DomainError("NOT_FOUND");
  return summary(chat, me, other);
}

export async function sendMessage(d: DirectDeps, userId: string, chatId: string, body: string) {
  const { chat } = await mine(d, userId, chatId);
  const otherId = otherOf(chat, userId);
  await personOrGone(d, otherId);
  await assertCanTalk(d, userId);
  await assertMayMessage(d, userId, otherId);
  const problem = directProblem(body);
  if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  const at = d.now();
  const text = body.trim();
  const enc = d.cipher.encrypt(text, aadOf({ chatId, senderId: userId }));
  const expiresAt = chat.disappearSeconds > 0 ? new Date(at.getTime() + chat.disappearSeconds * 1000) : null;
  const row = await d.store.addMessage({ chatId, senderId: userId, ...enc, createdAt: at, expiresAt });
  return view(row, text, userId);
}

/** A shared object travels as a marked JSON text, encrypted like any other message; the app draws it as a card. */
export const SHARE_PREFIX = "[[hm-share]]";

export interface DirectShare {
  objectType: string;
  objectId: string;
  title: string;
  subtitle: string | null;
  note: string | null;
}

/** Sends a share card. The note passes the usual text rules; the card fields were checked by the caller. */
export async function sendShare(d: DirectDeps, userId: string, chatId: string, share: DirectShare) {
  if (share.note) {
    const problem = directProblem(share.note);
    if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  }
  const { chat } = await mine(d, userId, chatId);
  const otherId = otherOf(chat, userId);
  await personOrGone(d, otherId);
  await assertCanTalk(d, userId);
  await assertMayMessage(d, userId, otherId);
  const at = d.now();
  const text = SHARE_PREFIX + JSON.stringify({ t: share.objectType, i: share.objectId, ti: share.title, st: share.subtitle, n: share.note });
  const enc = d.cipher.encrypt(text, aadOf({ chatId, senderId: userId }));
  const expiresAt = chat.disappearSeconds > 0 ? new Date(at.getTime() + chat.disappearSeconds * 1000) : null;
  const row = await d.store.addMessage({ chatId, senderId: userId, ...enc, createdAt: at, expiresAt });
  return view(row, text, userId);
}

function view(m: DirectMessageRow, body: string | null, viewer: string) {
  return {
    id: m.id,
    mine: m.senderId === viewer,
    body,
    hidden: body === null,
    createdAt: m.createdAt,
    expiresAt: m.expiresAt,
  };
}

/** Plain text of one stored message, or null if moderators hid it or it cannot be read. */
async function readable(d: DirectDeps, rows: DirectMessageRow[]) {
  const live = rows.filter((r) => !r.hiddenAt);
  const actioned = live.length ? await d.moderation.actionedTargets("direct_message", live.map((r) => r.id)) : new Set<string>();
  const stale = [...actioned];
  if (stale.length) await d.store.hide(stale, d.now());
  return (m: DirectMessageRow): string | null =>
    m.hiddenAt || actioned.has(m.id) ? null : d.cipher.decrypt(m, aadOf(m));
}

export async function messages(d: DirectDeps, userId: string, chatId: string, after: Date | null) {
  const { chat, me } = await mine(d, userId, chatId);
  const rows = await d.store.messages(chatId, { after, since: me.clearedAt, now: d.now(), limit: DIRECT_PAGE });
  const text = await readable(d, rows);
  const other = (await d.people.people([otherOf(chat, userId)])).get(otherOf(chat, userId));
  return {
    items: rows.map((r) => view(r, text(r), userId)),
    muted: me.mutedAt !== null,
    disappearSeconds: chat.disappearSeconds,
    person: other ? { id: other.id, displayName: other.displayName, avatarId: other.avatarId, avatarKey: other.avatarKey } : null,
  };
}

export async function markRead(d: DirectDeps, userId: string, chatId: string) {
  await mine(d, userId, chatId);
  await d.store.updateMember(chatId, userId, { lastReadAt: d.now() });
  return { ok: true };
}

export async function updateSettings(
  d: DirectDeps,
  userId: string,
  chatId: string,
  patch: { muted?: boolean | undefined; disappearSeconds?: number | undefined },
) {
  const { chat } = await mine(d, userId, chatId);
  if (patch.disappearSeconds !== undefined) {
    if (!isDisappear(patch.disappearSeconds)) throw new DomainError("VALIDATION_FAILED", { field: "disappearSeconds" });
    // The timer applies to messages sent from now on; what is already stamped keeps its time.
    await d.store.setDisappear(chatId, patch.disappearSeconds);
  }
  if (patch.muted !== undefined) await d.store.updateMember(chatId, userId, { mutedAt: patch.muted ? d.now() : null });
  const now = (await d.store.chat(chatId)) ?? chat;
  const me = await d.store.member(chatId, userId);
  return { muted: me?.mutedAt != null, disappearSeconds: now.disappearSeconds };
}

/** "Delete chat" clears it for me only. The other person keeps their copy; a new message brings the chat back. */
export async function deleteChat(d: DirectDeps, userId: string, chatId: string) {
  await mine(d, userId, chatId);
  const at = d.now();
  await d.store.updateMember(chatId, userId, { clearedAt: at, lastReadAt: at });
  return { deleted: true };
}

export async function inbox(d: DirectDeps, userId: string) {
  const rows = await d.store.inbox(userId, d.now());
  const people = await d.people.people(rows.map((r) => otherOf(r.chat, userId)));
  const lasts = rows.flatMap((r) => (r.last ? [r.last] : []));
  const text = await readable(d, lasts);
  const items = rows.flatMap((r) => {
    const other = people.get(otherOf(r.chat, userId));
    if (!other) return []; // deleted account
    const raw = r.last ? text(r.last) : null;
    const body = raw !== null && raw.startsWith(SHARE_PREFIX) ? "Shared an item" : raw;
    return [
      {
        ...summary(r.chat, r.me, other),
        unread: r.unread,
        last: r.last ? { id: r.last.id, body, hidden: body === null, mine: r.last.senderId === userId, createdAt: r.last.createdAt } : null,
      },
    ];
  });
  items.sort((a, b) => (b.last?.createdAt.getTime() ?? 0) - (a.last?.createdAt.getTime() ?? 0));
  // Muted chats stay in the list but do not add to the badge.
  return { items, totalUnread: items.reduce((s, i) => s + (i.muted ? 0 : i.unread), 0) };
}

export async function reportMessage(d: DirectDeps, userId: string, messageId: string, reason: string, note: string | null) {
  const m = await d.store.message(messageId);
  if (!m || (m.expiresAt && m.expiresAt <= d.now())) throw new DomainError("NOT_FOUND");
  const { chat, me } = await mine(d, userId, m.chatId);
  if (m.senderId === userId || (me.clearedAt && m.createdAt <= me.clearedAt)) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  const now = d.now();
  // Two messages either side, from what both people could still see.
  const recent = await d.store.messages(chat.id, { after: null, since: me.clearedAt, now, limit: 200 });
  const idx = recent.findIndex((x) => x.id === m.id);
  const near = idx < 0 ? [] : recent.slice(Math.max(0, idx - 2), idx + 3).filter((x) => x.id !== m.id);
  const names = await d.people.people([chat.userLow, chat.userHigh]);
  const line = (x: DirectMessageRow) => `${names.get(x.senderId)?.displayName ?? "Aspirant"}: ${d.cipher.decrypt(x, aadOf(x)) ?? "(unreadable)"}`;
  const text = d.cipher.decrypt(m, aadOf(m));
  if (text === null) throw new DomainError("NOT_FOUND");
  const r = await d.moderation.fileReport({
    targetKind: "direct_message",
    targetId: m.id,
    targetUserId: m.senderId,
    snapshot: text,
    context: { nearby: near.map(line) },
    squadName: null,
    reporterId: userId,
    reason,
    note: note?.trim() || null,
    autoFlagged: false,
  });
  return { reported: true, caseId: r.caseId };
}

/** The purge job: one bounded chunk per call. `done` is true when fewer than `limit` rows were left. */
export async function purgeExpired(d: DirectDeps, limit: number) {
  const purged = await d.store.purgeExpired(d.now(), limit);
  return { purged, done: purged < limit };
}

export const forgetUser = (d: DirectDeps, userId: string) => d.store.forgetUser(userId);
