-- Audit batches (spec §11.6): Merkle roots of the append-only audit log, recorded on Fabric and anchored publicly.

-- CreateEnum
CREATE TYPE "AuditBatchStatus" AS ENUM ('RECORDING', 'RECORDED', 'FAILED');

-- CreateTable
CREATE TABLE "AuditBatch" (
    "id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "fromSeq" BIGINT NOT NULL,
    "toSeq" BIGINT NOT NULL,
    "eventCount" INTEGER NOT NULL,
    "merkleRoot" TEXT NOT NULL,
    "status" "AuditBatchStatus" NOT NULL DEFAULT 'RECORDING',
    "outboxId" UUID,
    "ledgerTxId" TEXT,
    "lastError" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "recordedAt" TIMESTAMP(3),

    CONSTRAINT "AuditBatch_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "AuditBatch_number_key" ON "AuditBatch"("number");

-- CreateIndex
CREATE INDEX "AuditBatch_status_idx" ON "AuditBatch"("status");

-- A batch's range and root never change once written, and batches are never removed: only its recording state
-- (status, outbox, ledger tx, error, recordedAt) moves on.
CREATE OR REPLACE FUNCTION lv_audit_batch_frozen() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'TRUNCATE' OR TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'AuditBatch rows are never removed' USING ERRCODE = 'insufficient_privilege';
  END IF;
  IF NEW."id" IS DISTINCT FROM OLD."id" OR NEW."number" IS DISTINCT FROM OLD."number"
     OR NEW."fromSeq" IS DISTINCT FROM OLD."fromSeq" OR NEW."toSeq" IS DISTINCT FROM OLD."toSeq"
     OR NEW."eventCount" IS DISTINCT FROM OLD."eventCount" OR NEW."merkleRoot" IS DISTINCT FROM OLD."merkleRoot"
     OR NEW."createdAt" IS DISTINCT FROM OLD."createdAt" THEN
    RAISE EXCEPTION 'AuditBatch range and root are frozen' USING ERRCODE = 'insufficient_privilege';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER audit_batch_frozen
  BEFORE UPDATE OR DELETE ON "AuditBatch"
  FOR EACH ROW EXECUTE FUNCTION lv_audit_batch_frozen();

CREATE TRIGGER audit_batch_no_truncate
  BEFORE TRUNCATE ON "AuditBatch"
  FOR EACH STATEMENT EXECUTE FUNCTION lv_audit_batch_frozen();
