-- CreateEnum
CREATE TYPE "AnchorNetwork" AS ENUM ('POLYGON_AMOY', 'OTS', 'NOOP');

-- CreateEnum
CREATE TYPE "AnchorStatus" AS ENUM ('PENDING', 'SUBMITTED', 'CONFIRMED', 'RECORDING', 'RECORDED', 'FAILED');

-- CreateTable
CREATE TABLE "Anchor" (
    "id" UUID NOT NULL,
    "batchId" INTEGER NOT NULL,
    "merkleRoot" TEXT NOT NULL,
    "eventCount" INTEGER NOT NULL,
    "fromBlock" BIGINT NOT NULL,
    "toBlock" BIGINT NOT NULL,
    "network" "AnchorNetwork" NOT NULL,
    "status" "AnchorStatus" NOT NULL,
    "txHash" TEXT,
    "chainId" INTEGER,
    "contract" TEXT,
    "chainBlockNumber" BIGINT,
    "otsReceipt" BYTEA,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "lastError" TEXT,
    "outboxId" UUID,
    "ledgerTxId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "submittedAt" TIMESTAMP(3),
    "confirmedAt" TIMESTAMP(3),
    "recordedAt" TIMESTAMP(3),

    CONSTRAINT "Anchor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AnchorLeaf" (
    "id" UUID NOT NULL,
    "anchorId" UUID NOT NULL,
    "idx" INTEGER NOT NULL,
    "kind" TEXT NOT NULL,
    "refId" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "fields" JSONB NOT NULL,
    "leaf" TEXT NOT NULL,
    "proof" JSONB NOT NULL,

    CONSTRAINT "AnchorLeaf_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Anchor_batchId_key" ON "Anchor"("batchId");

-- CreateIndex
CREATE INDEX "Anchor_status_idx" ON "Anchor"("status");

-- CreateIndex
CREATE UNIQUE INDEX "AnchorLeaf_refId_key" ON "AnchorLeaf"("refId");

-- CreateIndex
CREATE INDEX "AnchorLeaf_evidenceId_idx" ON "AnchorLeaf"("evidenceId");

-- CreateIndex
CREATE UNIQUE INDEX "AnchorLeaf_anchorId_idx_key" ON "AnchorLeaf"("anchorId", "idx");

-- CreateIndex
CREATE UNIQUE INDEX "AnchorLeaf_anchorId_leaf_key" ON "AnchorLeaf"("anchorId", "leaf");

-- AddForeignKey
ALTER TABLE "AnchorLeaf" ADD CONSTRAINT "AnchorLeaf_anchorId_fkey" FOREIGN KEY ("anchorId") REFERENCES "Anchor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


-- Leaves and their proofs are permanent.
CREATE TRIGGER anchor_leaf_append_only
  BEFORE UPDATE OR DELETE ON "AnchorLeaf"
  FOR EACH ROW EXECUTE FUNCTION lv_append_only();

CREATE TRIGGER anchor_leaf_no_truncate
  BEFORE TRUNCATE ON "AnchorLeaf"
  FOR EACH STATEMENT EXECUTE FUNCTION lv_append_only();

-- An anchor batch is never deleted, and what it commits to never changes; only its publication progress does.
CREATE OR REPLACE FUNCTION lv_anchor_guard() RETURNS trigger AS $$
BEGIN
  IF TG_OP <> 'UPDATE' THEN
    RAISE EXCEPTION 'Anchor rows are permanent (% refused)', TG_OP;
  END IF;
  IF NEW."batchId" IS DISTINCT FROM OLD."batchId" OR NEW."merkleRoot" IS DISTINCT FROM OLD."merkleRoot"
     OR NEW."eventCount" IS DISTINCT FROM OLD."eventCount" OR NEW."fromBlock" IS DISTINCT FROM OLD."fromBlock"
     OR NEW."toBlock" IS DISTINCT FROM OLD."toBlock" OR NEW."createdAt" IS DISTINCT FROM OLD."createdAt" THEN
    RAISE EXCEPTION 'Anchor batch content is write-once';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER anchor_guard
  BEFORE UPDATE OR DELETE ON "Anchor"
  FOR EACH ROW EXECUTE FUNCTION lv_anchor_guard();

CREATE TRIGGER anchor_no_truncate
  BEFORE TRUNCATE ON "Anchor"
  FOR EACH STATEMENT EXECUTE FUNCTION lv_append_only();
