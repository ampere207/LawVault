-- CreateEnum
CREATE TYPE "ApprovalKind" AS ENUM ('TRANSFER', 'LEGAL_HOLD_SET', 'LEGAL_HOLD_RELEASE', 'DISPOSITION', 'SEALED_ACCESS');

-- CreateEnum
CREATE TYPE "ApprovalStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED', 'EXECUTED');

-- AlterTable
ALTER TABLE "Evidence" ADD COLUMN     "shreddedAt" TIMESTAMP(3);

-- CreateTable
CREATE TABLE "Approval" (
    "id" UUID NOT NULL,
    "kind" "ApprovalKind" NOT NULL,
    "status" "ApprovalStatus" NOT NULL,
    "evidenceId" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "requesterId" UUID NOT NULL,
    "requesterOrg" "OrgCode" NOT NULL,
    "toOrg" "OrgCode",
    "reason" TEXT NOT NULL,
    "required" INTEGER NOT NULL,
    "decisions" JSONB NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "executedSeq" INTEGER,
    "ledgerTxId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Approval_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Approval_requesterOrg_status_idx" ON "Approval"("requesterOrg", "status");

-- CreateIndex
CREATE INDEX "Approval_requesterId_createdAt_idx" ON "Approval"("requesterId", "createdAt");

-- CreateIndex
CREATE INDEX "Approval_evidenceId_kind_status_idx" ON "Approval"("evidenceId", "kind", "status");

-- AddForeignKey
ALTER TABLE "Approval" ADD CONSTRAINT "Approval_evidenceId_fkey" FOREIGN KEY ("evidenceId") REFERENCES "Evidence"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
