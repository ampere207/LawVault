-- CreateEnum
CREATE TYPE "AnomalyKind" AS ENUM ('ELA_SUSPECT', 'METADATA_INCONSISTENT', 'DEEPFAKE_SUSPECT', 'FORMAT_CHANGE', 'LOCATION_TIME_CONFLICT', 'INSIDER_ACCESS');

-- CreateEnum
CREATE TYPE "AnomalyStatus" AS ENUM ('OPEN', 'DISMISSED', 'ESCALATED', 'CONFIRMED');

-- CreateTable
CREATE TABLE "Anomaly" (
    "id" UUID NOT NULL,
    "caseId" UUID,
    "evidenceId" UUID,
    "userId" UUID,
    "kind" "AnomalyKind" NOT NULL,
    "rule" TEXT NOT NULL,
    "score" DOUBLE PRECISION NOT NULL,
    "summary" TEXT NOT NULL,
    "details" JSONB NOT NULL,
    "limitations" TEXT NOT NULL,
    "engine" TEXT NOT NULL,
    "modelVersion" TEXT NOT NULL,
    "jobId" UUID,
    "status" "AnomalyStatus" NOT NULL DEFAULT 'OPEN',
    "reviewNote" TEXT,
    "reviewedById" UUID,
    "reviewedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Anomaly_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Anomaly_caseId_status_createdAt_idx" ON "Anomaly"("caseId", "status", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Anomaly_evidenceId_rule_key" ON "Anomaly"("evidenceId", "rule");

