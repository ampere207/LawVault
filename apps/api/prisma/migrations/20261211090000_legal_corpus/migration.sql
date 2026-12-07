CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- CreateTable
CREATE TABLE "LegalSource" (
    "id" UUID NOT NULL,
    "key" TEXT NOT NULL,
    "act" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "sourceUrl" TEXT NOT NULL,
    "fileSha256" TEXT NOT NULL,
    "versionNote" TEXT NOT NULL,
    "retrievedAt" TIMESTAMP(3) NOT NULL,
    "current" BOOLEAN NOT NULL DEFAULT true,
    "ingestedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LegalSource_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LegalSection" (
    "id" UUID NOT NULL,
    "sourceId" UUID NOT NULL,
    "act" TEXT NOT NULL,
    "section" TEXT NOT NULL,
    "subsection" TEXT,
    "chapter" TEXT,
    "title" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "ordinal" INTEGER NOT NULL,
    "current" BOOLEAN NOT NULL DEFAULT true,
    "tsv" tsvector GENERATED ALWAYS AS (
        setweight(to_tsvector('english', coalesce("title", '')), 'A') ||
        setweight(to_tsvector('english', coalesce("text", '')), 'B')
    ) STORED,

    CONSTRAINT "LegalSection_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SectionMapping" (
    "id" UUID NOT NULL,
    "sourceId" UUID NOT NULL,
    "fromAct" TEXT NOT NULL,
    "fromSection" TEXT NOT NULL,
    "toAct" TEXT NOT NULL,
    "toSection" TEXT NOT NULL,
    "note" TEXT,
    "current" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "SectionMapping_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "LegalSource_act_current_idx" ON "LegalSource"("act", "current");
CREATE UNIQUE INDEX "LegalSource_key_fileSha256_key" ON "LegalSource"("key", "fileSha256");
CREATE INDEX "LegalSection_act_section_idx" ON "LegalSection"("act", "section");
CREATE INDEX "LegalSection_current_idx" ON "LegalSection"("current");
CREATE INDEX "LegalSection_tsv_idx" ON "LegalSection" USING GIN ("tsv");
CREATE INDEX "LegalSection_title_trgm_idx" ON "LegalSection" USING GIN ("title" gin_trgm_ops);
CREATE INDEX "SectionMapping_fromAct_fromSection_idx" ON "SectionMapping"("fromAct", "fromSection");
CREATE INDEX "SectionMapping_toAct_toSection_idx" ON "SectionMapping"("toAct", "toSection");
