import { z } from "../zod.js";
import { PostAuthor } from "./feed.js";

/**
 * Direct messages (r29): one chat per pair of people. Messages are encrypted at rest and disappear after the chat's
 * timer (0 = never, 86400 = 24 hours, 604800 = 7 days, the default). People under 18 never appear here.
 */
export const DISAPPEAR_SECONDS = [0, 86400, 604800] as const;

export const DirectChatSummary = z
  .object({
    chatId: z.uuid(),
    person: PostAuthor,
    muted: z.boolean(),
    /** 0 = messages stay, otherwise they disappear this many seconds after they are sent. */
    disappearSeconds: z.int(),
  })
  .openapi("DirectChatSummary");

export const DirectChatItem = z
  .object({
    chatId: z.uuid(),
    person: PostAuthor,
    muted: z.boolean(),
    disappearSeconds: z.int(),
    unread: z.int(),
    last: z
      .object({ id: z.uuid(), body: z.string().nullable(), hidden: z.boolean(), mine: z.boolean(), createdAt: z.iso.datetime() })
      .nullable(),
  })
  .openapi("DirectChatItem");

/** Chats with something to show, newest first. `totalUnread` leaves out muted chats. */
export const DirectChatInbox = z
  .object({ items: z.array(DirectChatItem), totalUnread: z.int() })
  .openapi("DirectChatInbox");

export const OpenDirectChatBody = z.object({ userId: z.uuid() }).strict().openapi("OpenDirectChatBody");

export const DirectMessageView = z
  .object({
    id: z.uuid(),
    mine: z.boolean(),
    /** null when a moderator removed it or it cannot be read. */
    body: z.string().nullable(),
    hidden: z.boolean(),
    createdAt: z.iso.datetime(),
    /** When it disappears; null when the chat timer was off. */
    expiresAt: z.iso.datetime().nullable(),
  })
  .openapi("DirectMessageView");

export const DirectMessages = z
  .object({
    items: z.array(DirectMessageView),
    muted: z.boolean(),
    disappearSeconds: z.int(),
    person: PostAuthor.nullable(),
  })
  .openapi("DirectMessages");

export const DirectMessagesQuery = z.object({ after: z.iso.datetime().optional() });

export const SendDirectMessageBody = z.object({ body: z.string().min(1).max(1000) }).strict().openapi("SendDirectMessageBody");

export const DirectChatSettingsBody = z
  .object({
    muted: z.boolean().optional(),
    disappearSeconds: z.union([z.literal(0), z.literal(86400), z.literal(604800)]).optional(),
  })
  .strict()
  .openapi("DirectChatSettingsBody");

export const DirectChatSettings = z
  .object({ muted: z.boolean(), disappearSeconds: z.int() })
  .openapi("DirectChatSettings");
