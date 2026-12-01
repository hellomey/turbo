import { createHash, timingSafeEqual } from "node:crypto";
import { Body, Controller, Get, Headers, HttpCode, Inject, Param, Patch, Post, Query, Req } from "@nestjs/common";
import {
  DeskPaperQuestionDecision,
  DeskPaperQuestionPatch,
  DeskPaperQuestionQuery,
  PAPERS_SECRET_HEADER,
  PaperQuestionIngestBody,
  PaperQuestionsQuery,
  z,
} from "@heymey/contracts";
import type { PaperQuestionsApi } from "@heymey/domain/modules/content";
import { DomainError } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { ENV, PAPER_QUESTIONS_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const digest = (v: string) => createHash("sha256").update(v, "utf8").digest();

/**
 * Questions read from official papers (r21 bolt D). The papers service reports drafts with the shared secret; Desk
 * reviewers edit, approve or reject; learners see only approved ones.
 */
@Controller()
export class PaperQuestionsController {
  constructor(
    @Inject(PAPER_QUESTIONS_API) private readonly api: PaperQuestionsApi,
    @Inject(ENV) private readonly env: ApiEnv,
  ) {}

  private reviewer(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.some((r) => r === "REVIEWER" || r === "OPS" || r === "ADMIN")) throw new DomainError("FORBIDDEN");
  }

  @Post("v1/internal/papers/questions")
  @HttpCode(200)
  ingest(@Headers(PAPERS_SECRET_HEADER) secret: string | undefined, @Body() body: unknown) {
    const expected = this.env.PAPERS_SERVICE_SECRET;
    if (!expected || !secret || !timingSafeEqual(digest(expected), digest(secret))) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    return this.api.ingest(parse(PaperQuestionIngestBody, body).items);
  }

  @Get("v1/desk/paper-questions")
  list(@Req() req: HmRequest, @Query() query: unknown) {
    this.reviewer(req);
    return this.api.list(parse(DeskPaperQuestionQuery, query));
  }

  @Patch("v1/desk/paper-questions/:id")
  update(@Req() req: HmRequest, @Param("id") id: string, @Body() body: unknown) {
    this.reviewer(req);
    return this.api.patch(actorOf(req), parse(Uuid, id), parse(DeskPaperQuestionPatch, body));
  }

  @Post("v1/desk/paper-questions/:id/decision")
  @HttpCode(200)
  decide(@Req() req: HmRequest, @Param("id") id: string, @Body() body: unknown) {
    this.reviewer(req);
    return this.api.decide(actorOf(req), parse(Uuid, id), parse(DeskPaperQuestionDecision, body));
  }

  @Get("v1/papers/questions")
  forLearners(@Req() req: HmRequest, @Query() query: unknown) {
    requireAuth(req);
    return this.api.forLearners(parse(PaperQuestionsQuery, query));
  }
}
