import { Body, Controller, Delete, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import {
  CommentBody,
  CreatePostBody,
  FeedQuery,
  PageQuery,
  ReportPostBody,
  SearchQuery,
  SharePostBody,
  ToggleBody,
  z,
} from "@heymey/contracts";
import type { FeedApi } from "@heymey/domain/modules/feed";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { FEED_API } from "../../platform/tokens.js";

const Uuid = z.uuid();

/** The learners' feed (plan v2 Phase 2). Thin: every rule lives in the feed module. */
@Controller()
export class FeedController {
  constructor(@Inject(FEED_API) private readonly feed: FeedApi) {}

  @Get("v1/feed")
  list(@Req() req: HmRequest, @Query() query: unknown) {
    const q = parse(FeedQuery, query);
    return this.feed.feed(requireAuth(req).userId, { tab: q.tab, cursor: q.cursor ?? null, limit: q.limit });
  }

  @Post("v1/posts")
  @HttpCode(200)
  create(@Req() req: HmRequest, @Body() body: unknown) {
    return this.feed.create(requireAuth(req).userId, parse(CreatePostBody, body));
  }

  @Post("v1/posts/share")
  @HttpCode(200)
  share(@Req() req: HmRequest, @Body() body: unknown) {
    return this.feed.share(requireAuth(req).userId, parse(SharePostBody, body));
  }

  @Post("v1/posts/report")
  @HttpCode(200)
  report(@Req() req: HmRequest, @Body() body: unknown) {
    const b = parse(ReportPostBody, body);
    return this.feed.report(requireAuth(req).userId, { kind: b.targetKind, id: b.targetId }, b.reason, b.note ?? null);
  }

  @Get("v1/posts/:postId")
  get(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.get(requireAuth(req).userId, parse(Uuid, id));
  }

  @Delete("v1/posts/:postId")
  remove(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.remove(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/posts/:postId/like")
  @HttpCode(200)
  like(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.like(requireAuth(req).userId, parse(Uuid, id), parse(ToggleBody, body).on);
  }

  @Post("v1/posts/:postId/save")
  @HttpCode(200)
  save(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.save(requireAuth(req).userId, parse(Uuid, id), parse(ToggleBody, body).on);
  }

  @Post("v1/posts/:postId/repost")
  @HttpCode(200)
  repost(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.repost(requireAuth(req).userId, parse(Uuid, id));
  }

  @Get("v1/me/saved-posts")
  saved(@Req() req: HmRequest, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.saved(requireAuth(req).userId, { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Get("v1/posts/:postId/comments")
  comments(@Req() req: HmRequest, @Param("postId") id: string, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.comments(requireAuth(req).userId, parse(Uuid, id), { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Post("v1/posts/:postId/comments")
  @HttpCode(200)
  comment(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.comment(requireAuth(req).userId, parse(Uuid, id), parse(CommentBody, body).body);
  }

  @Delete("v1/comments/:commentId")
  removeComment(@Req() req: HmRequest, @Param("commentId") id: string) {
    return this.feed.removeComment(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/people/:userId/follow")
  @HttpCode(200)
  follow(@Req() req: HmRequest, @Param("userId") id: string, @Body() body: unknown) {
    return this.feed.follow(requireAuth(req).userId, parse(Uuid, id), parse(ToggleBody, body).on);
  }

  @Get("v1/people/:userId")
  profile(@Req() req: HmRequest, @Param("userId") id: string) {
    return this.feed.profile(requireAuth(req).userId, parse(Uuid, id));
  }

  @Get("v1/search")
  search(@Req() req: HmRequest, @Query() query: unknown) {
    return this.feed.search(requireAuth(req).userId, parse(SearchQuery, query).q);
  }
}
