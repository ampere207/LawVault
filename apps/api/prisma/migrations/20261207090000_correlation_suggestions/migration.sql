-- CreateEnum
CREATE TYPE "CorrelationRelation" AS ENUM ('DUPLICATE', 'RELATED', 'SUPPLEMENTARY', 'UNRELATED');

-- CreateEnum
CREATE TYPE "SuggestionStatus" AS ENUM ('SUGGESTED', 'CONFIRMED', 'REJECTED', 'INCONCLUSIVE');

-- CreateTable
CREATE TABLE "CorrelationSuggestion" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "aId" UUID NOT NULL,
    "bId" UUID NOT NULL,
    "relation" "CorrelationRelation" NOT NULL,
    "confidence" DOUBLE PRECISION NOT NULL,
    "probs" JSONB NOT NULL,
    "uncertainty" DOUBLE PRECISION NOT NULL,
    "reasons" JSONB NOT NULL,
    "features" JSONB NOT NULL,
    "engine" TEXT NOT NULL,
    "modelVersion" TEXT NOT NULL,
    "status" "SuggestionStatus" NOT NULL DEFAULT 'SUGGESTED',
    "reviewLabel" "CorrelationRelation",
    "reviewNote" TEXT,
    "reviewedById" UUID,
    "reviewedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CorrelationSuggestion_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "CorrelationSuggestion_caseId_status_uncertainty_idx" ON "CorrelationSuggestion"("caseId", "status", "uncertainty");

-- CreateIndex
CREATE UNIQUE INDEX "CorrelationSuggestion_aId_bId_key" ON "CorrelationSuggestion"("aId", "bId");

