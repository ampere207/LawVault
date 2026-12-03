-- CreateEnum
CREATE TYPE "AnalysisStatus" AS ENUM ('QUEUED', 'RUNNING', 'SUCCEEDED', 'FAILED', 'SKIPPED_UNSUPPORTED');

-- CreateEnum
CREATE TYPE "ExtractedKind" AS ENUM ('OCR_TEXT', 'TRANSCRIPT', 'OBJECTS', 'PLATES', 'KEYFRAMES', 'EXIF', 'DOC_META', 'ENTITIES', 'PHASH', 'ELA', 'MEDIA_INFO');

-- CreateTable
CREATE TABLE "AnalysisJob" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "pipeline" TEXT NOT NULL,
    "status" "AnalysisStatus" NOT NULL DEFAULT 'QUEUED',
    "requestedById" UUID,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "error" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "startedAt" TIMESTAMP(3),
    "finishedAt" TIMESTAMP(3),

    CONSTRAINT "AnalysisJob_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AnalysisRun" (
    "id" UUID NOT NULL,
    "jobId" UUID NOT NULL,
    "pipeline" TEXT NOT NULL,
    "tool" TEXT NOT NULL,
    "toolVersion" TEXT NOT NULL,
    "modelName" TEXT,
    "modelVersion" TEXT,
    "modelWeightsSha256" TEXT,
    "config" JSONB NOT NULL,
    "configSha256" TEXT NOT NULL,
    "inputSha256" TEXT[],
    "outputSha256" TEXT[],
    "startedAt" TIMESTAMP(3) NOT NULL,
    "finishedAt" TIMESTAMP(3) NOT NULL,
    "host" TEXT NOT NULL,
    "status" "AnalysisStatus" NOT NULL,
    "warnings" TEXT[],
    "limitations" TEXT,

    CONSTRAINT "AnalysisRun_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExtractedContent" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "derivativeId" UUID,
    "kind" "ExtractedKind" NOT NULL,
    "language" TEXT,
    "content" JSONB,
    "text" TEXT,
    "confidence" DOUBLE PRECISION,
    "analysisRunId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ExtractedContent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DerivativeLink" (
    "evidenceId" UUID NOT NULL,
    "parentId" UUID NOT NULL,
    "jobId" UUID NOT NULL,
    "pipeline" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "label" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DerivativeLink_pkey" PRIMARY KEY ("evidenceId")
);

-- CreateIndex
CREATE INDEX "AnalysisJob_evidenceId_createdAt_idx" ON "AnalysisJob"("evidenceId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "AnalysisRun_jobId_pipeline_key" ON "AnalysisRun"("jobId", "pipeline");

-- CreateIndex
CREATE INDEX "ExtractedContent_evidenceId_kind_idx" ON "ExtractedContent"("evidenceId", "kind");

-- CreateIndex
CREATE INDEX "DerivativeLink_parentId_idx" ON "DerivativeLink"("parentId");

-- CreateIndex
CREATE UNIQUE INDEX "DerivativeLink_jobId_name_key" ON "DerivativeLink"("jobId", "name");

-- AddForeignKey
ALTER TABLE "AnalysisRun" ADD CONSTRAINT "AnalysisRun_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExtractedContent" ADD CONSTRAINT "ExtractedContent_analysisRunId_fkey" FOREIGN KEY ("analysisRunId") REFERENCES "AnalysisRun"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

