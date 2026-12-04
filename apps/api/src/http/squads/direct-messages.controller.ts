import { Body, Controller, Delete, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import {
  DirectChatSettingsBody,
  DirectMessagesQuery,
  OpenDirectChatBody,
  ReportChatBody,
  SendDirectMessageBody,
  z,
} from "@heymey/contracts";
import type { DirectMessagesApi } from "@heymey/domain/modules/squads";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { DIRECT_MESSAGES_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);

type MessageOut = { id: string; mine: boolean; body: string | null; hidden: boolean; createdAt: Date; expiresAt: Date | null };
const message = (m: MessageOut) => ({ ...m, createdAt: m.createdAt.toISOString(), expiresAt: iso(m.expiresAt) });

/** One-to-one messages (r29). Thin: who may message whom, encryption, timers and moderation live in the squads module. */
@Controller()
export class DirectMessagesController {
  constructor(@Inject(DIRECT_MESSAGES_API) private readonly dm: DirectMessagesApi) {}

  @Get("v1/chats/direct")
  async chats(@Req() req: HmRequest) {
    const r = await this.dm.chats(requireAuth(req).userId);
    return {
      totalUnread: r.totalUnread,
      items: r.items.map((i) => ({ ...i, last: i.last ? { ...i.last, createdAt: i.last.createdAt.toISOString() } : null })),
    };
  }

  @Post("v1/chats/direct")
  @HttpCode(200)
  open(@Req() req: HmRequest, @Body() body: unknown) {
    return this.dm.open(requireAuth(req).userId, parse(OpenDirectChatBody, body).userId);
  }

  @Get("v1/chats/direct/:chatId/messages")
  async messages(@Req() req: HmRequest, @Param("chatId") id: string, @Query() query: unknown) {
    const q = parse(DirectMessagesQuery, query);
    const r = await this.dm.messages(requireAuth(req).userId, parse(Uuid, id), q.after ? new Date(q.after) : null);
    return { ...r, items: r.items.map(message) };
  }

  @Post("v1/chats/direct/:chatId/messages")
  @HttpCode(200)
  async send(@Req() req: HmRequest, @Param("chatId") id: string, @Body() body: unknown) {
    return message(await this.dm.send(requireAuth(req).userId, parse(Uuid, id), parse(SendDirectMessageBody, body).body));
  }

  @Post("v1/chats/direct/:chatId/read")
  @HttpCode(200)
  read(@Req() req: HmRequest, @Param("chatId") id: string) {
    return this.dm.markRead(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/chats/direct/:chatId/settings")
  @HttpCode(200)
  settings(@Req() req: HmRequest, @Param("chatId") id: string, @Body() body: unknown) {
    return this.dm.settings(requireAuth(req).userId, parse(Uuid, id), parse(DirectChatSettingsBody, body));
  }

  @Delete("v1/chats/direct/:chatId")
  remove(@Req() req: HmRequest, @Param("chatId") id: string) {
    return this.dm.remove(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/chats/direct/messages/:messageId/report")
  @HttpCode(200)
  async report(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    const b = parse(ReportChatBody, body);
    await this.dm.report(requireAuth(req).userId, parse(Uuid, id), b.reason, b.note ?? null);
    return { ok: true };
  }
}
