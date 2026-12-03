-- CreateEnum
CREATE TYPE "OutboxState" AS ENUM ('PENDING', 'DONE', 'FAILED');

-- AlterTable
ALTER TABLE "Evidence" ADD COLUMN     "custodySeq" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "pendingKind" TEXT,
ADD COLUMN     "pendingSeq" INTEGER,
ADD COLUMN     "pendingToOrg" "OrgCode",
ADD COLUMN     "pendingToUserId" UUID,
ADD COLUMN     "registeredAt" TIMESTAMP(3),
ADD COLUMN     "registeredTxId" TEXT;

-- CreateTable
CREATE TABLE "CustodyEvent" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "seq" INTEGER NOT NULL,
    "type" TEXT NOT NULL,
    "actorOrg" "OrgCode" NOT NULL,
    "actorUserId" UUID NOT NULL,
    "actorRole" TEXT NOT NULL,
    "fromOrg" "OrgCode",
    "toOrg" "OrgCode",
    "toUserId" UUID,
    "reason" TEXT,
    "refSeq" INTEGER,
    "details" JSONB,
    "ledgerTxId" TEXT NOT NULL,
    "blockNumber" BIGINT,
    "occurredAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CustodyEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LedgerOutbox" (
    "id" UUID NOT NULL,
    "org" "OrgCode" NOT NULL,
    "fn" TEXT NOT NULL,
    "evidenceId" UUID,
    "payload" JSONB NOT NULL,
    "state" "OutboxState" NOT NULL DEFAULT 'PENDING',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "nextAttemptAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastError" TEXT,
    "txId" TEXT,
    "blockNumber" BIGINT,
    "createdById" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "doneAt" TIMESTAMP(3),

    CONSTRAINT "LedgerOutbox_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "CustodyEvent_evidenceId_seq_key" ON "CustodyEvent"("evidenceId", "seq");

-- CreateIndex
CREATE INDEX "LedgerOutbox_state_nextAttemptAt_idx" ON "LedgerOutbox"("state", "nextAttemptAt");

-- CreateIndex
CREATE INDEX "LedgerOutbox_evidenceId_idx" ON "LedgerOutbox"("evidenceId");

-- AddForeignKey
ALTER TABLE "CustodyEvent" ADD CONSTRAINT "CustodyEvent_evidenceId_fkey" FOREIGN KEY ("evidenceId") REFERENCES "Evidence"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- The custody mirror is append-only, like the ledger it mirrors.
CREATE TRIGGER custody_event_append_only
  BEFORE UPDATE OR DELETE ON "CustodyEvent"
  FOR EACH ROW EXECUTE FUNCTION lv_append_only();

CREATE TRIGGER custody_event_no_truncate
  BEFORE TRUNCATE ON "CustodyEvent"
  FOR EACH STATEMENT EXECUTE FUNCTION lv_append_only();
