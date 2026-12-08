-- CreateEnum
CREATE TYPE "ResilienceScanKind" AS ENUM ('AVAILABILITY', 'INTEGRITY');

-- CreateEnum
CREATE TYPE "RecoveryStatus" AS ENUM ('PENDING', 'EXECUTED', 'FAILED', 'REJECTED');

-- AlterTable
ALTER TABLE "StorageObject" ADD COLUMN     "lastCheckedAt" TIMESTAMP(3),
ADD COLUMN     "quarantinedAt" TIMESTAMP(3),
ADD COLUMN     "replacedById" UUID,
ADD COLUMN     "stateSince" TIMESTAMP(3);

-- CreateTable
CREATE TABLE "ResilienceScan" (
    "id" UUID NOT NULL,
    "kind" "ResilienceScanKind" NOT NULL,
    "trigger" "IntegrityTrigger" NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL,
    "finishedAt" TIMESTAMP(3) NOT NULL,
    "objects" INTEGER NOT NULL,
    "healthy" INTEGER NOT NULL,
    "unavailable" INTEGER NOT NULL,
    "missing" INTEGER NOT NULL,
    "corrupt" INTEGER NOT NULL,
    "changed" INTEGER NOT NULL,
    "durationMs" INTEGER NOT NULL,

    CONSTRAINT "ResilienceScan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RecoveryRequest" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "storageObjectId" UUID NOT NULL,
    "backend" "StorageBackend" NOT NULL,
    "condition" "StorageState" NOT NULL,
    "reason" TEXT NOT NULL,
    "status" "RecoveryStatus" NOT NULL DEFAULT 'PENDING',
    "requestedById" UUID NOT NULL,
    "requestedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedById" UUID,
    "decidedAt" TIMESTAMP(3),
    "decisionNote" TEXT,
    "sourceObjectId" UUID,
    "newStorageObjectId" UUID,
    "recoveredSha256" TEXT,
    "failureCode" TEXT,
    "outboxId" UUID,
    "executedAt" TIMESTAMP(3),

    CONSTRAINT "RecoveryRequest_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "ResilienceScan_kind_finishedAt_idx" ON "ResilienceScan"("kind", "finishedAt");

-- CreateIndex
CREATE INDEX "RecoveryRequest_status_requestedAt_idx" ON "RecoveryRequest"("status", "requestedAt");

-- CreateIndex
CREATE INDEX "RecoveryRequest_storageObjectId_idx" ON "RecoveryRequest"("storageObjectId");


-- Scan history is append-only.
CREATE TRIGGER resilience_scan_append_only
  BEFORE UPDATE OR DELETE ON "ResilienceScan"
  FOR EACH ROW EXECUTE FUNCTION lv_append_only();

-- A recovery request is never deleted; what was asked, by whom and why never changes. Only the decision and its
-- outcome are filled in, once.
CREATE OR REPLACE FUNCTION lv_recovery_guard() RETURNS trigger AS $$
BEGIN
  IF TG_OP <> 'UPDATE' THEN
    RAISE EXCEPTION 'Recovery requests are permanent (% refused)', TG_OP;
  END IF;
  IF OLD.status <> 'PENDING' THEN
    RAISE EXCEPTION 'Recovery request % is already decided', OLD.id;
  END IF;
  IF NEW."evidenceId" IS DISTINCT FROM OLD."evidenceId" OR NEW."storageObjectId" IS DISTINCT FROM OLD."storageObjectId"
     OR NEW.backend IS DISTINCT FROM OLD.backend OR NEW.condition IS DISTINCT FROM OLD.condition
     OR NEW.reason IS DISTINCT FROM OLD.reason OR NEW."requestedById" IS DISTINCT FROM OLD."requestedById"
     OR NEW."requestedAt" IS DISTINCT FROM OLD."requestedAt" THEN
    RAISE EXCEPTION 'Recovery request content is write-once';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER recovery_guard
  BEFORE UPDATE OR DELETE ON "RecoveryRequest"
  FOR EACH ROW EXECUTE FUNCTION lv_recovery_guard();
