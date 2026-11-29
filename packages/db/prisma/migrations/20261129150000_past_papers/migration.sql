-- BOLT-0136: official TNPSC question papers and answer keys. Idempotent.
CREATE TABLE IF NOT EXISTS "PastPaper" (
    "id" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "year" INTEGER,
    "kind" TEXT NOT NULL,
    "language" TEXT,
    "sourceUrl" TEXT NOT NULL,
    "sourcePage" TEXT NOT NULL,
    "fileUrl" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "sha256" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'hidden',
    "fetchedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "PastPaper_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "PastPaper_sourceUrl_key" ON "PastPaper"("sourceUrl");
CREATE INDEX IF NOT EXISTS "PastPaper_status_examCode_year_idx" ON "PastPaper"("status", "examCode", "year");
