import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createContentModule, createReviewDesk, createStudio } from "@heymey/domain/modules/content";
import type { AuditApi } from "@heymey/domain/modules/audit";
import type { SyllabusApi } from "@heymey/domain/modules/syllabus";
import { AUDIT_API, CONTENT_API, PRISMA, REVIEW_API, STUDIO_API, SYLLABUS_API } from "../../platform/tokens.js";
import { ReviewController } from "./review.controller.js";
import { StudioController } from "./studio.controller.js";
import { ContentController } from "./content.controller.js";

/**
 * HTTP adapter for the `content` module. Owner: backend (catalog track).
 * Scope: content: lessons. Provides CONTENT_API (content depends on syllabus, declared in module.json).
 */
@Global()
@Module({
  controllers: [ContentController, ReviewController, StudioController],
  providers: [
    {
      provide: CONTENT_API,
      inject: [PRISMA, SYLLABUS_API],
      useFactory: (prisma: PrismaClient, syllabus: SyllabusApi) => createContentModule({ prisma, syllabus }),
    },
    {
      provide: REVIEW_API,
      inject: [PRISMA, AUDIT_API, SYLLABUS_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi, syllabus: SyllabusApi) => createReviewDesk({ prisma, audit, syllabus }),
    },
    {
      provide: STUDIO_API,
      inject: [PRISMA, AUDIT_API, SYLLABUS_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi, syllabus: SyllabusApi) => createStudio({ prisma, audit, syllabus }),
    },
  ],
  exports: [CONTENT_API],
})
export class ContentHttpModule {}
