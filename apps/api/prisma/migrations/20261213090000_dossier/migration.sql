-- CreateEnum
CREATE TYPE "DossierStatus" AS ENUM ('REGISTERING', 'REGISTERED', 'FAILED');

-- CreateTable
CREATE TABLE "Dossier" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "caseId" UUID NOT NULL,
    "status" "DossierStatus" NOT NULL DEFAULT 'REGISTERING',
    "evidenceIds" TEXT[],
    "ruleSet" TEXT NOT NULL,
    "generator" TEXT NOT NULL,
    "contentSha256" TEXT NOT NULL,
    "pdfSha256" TEXT NOT NULL,
    "pdfSize" INTEGER NOT NULL,
    "manifest" JSONB NOT NULL,
    "manifestSha256" TEXT NOT NULL,
    "signature" TEXT NOT NULL,
    "keyId" TEXT NOT NULL,
    "signerCertSha256" TEXT NOT NULL,
    "blockers" INTEGER NOT NULL,
    "warnings" INTEGER NOT NULL,
    "storage" JSONB NOT NULL,
    "tsaName" TEXT,
    "tsaGenTime" TIMESTAMP(3),
    "tsaToken" BYTEA,
    "outboxId" UUID NOT NULL,
    "registeredTxId" TEXT,
    "registeredAt" TIMESTAMP(3),
    "createdById" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Dossier_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Dossier_code_key" ON "Dossier"("code");

-- CreateIndex
CREATE INDEX "Dossier_caseId_createdAt_idx" ON "Dossier"("caseId", "createdAt");

-- A dossier is never edited or deleted: only its ledger registration fields may change.
CREATE OR REPLACE FUNCTION lv_dossier_guard() RETURNS trigger AS $$
BEGIN
  IF TG_OP <> 'UPDATE' THEN
    RAISE EXCEPTION 'Dossier rows are permanent (% refused)', TG_OP;
  END IF;
  IF (to_jsonb(NEW) - 'status' - 'registeredTxId' - 'registeredAt')
     IS DISTINCT FROM (to_jsonb(OLD) - 'status' - 'registeredTxId' - 'registeredAt') THEN
    RAISE EXCEPTION 'Dossier content is write-once';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER dossier_guard
  BEFORE UPDATE OR DELETE ON "Dossier"
  FOR EACH ROW EXECUTE FUNCTION lv_dossier_guard();

CREATE TRIGGER dossier_no_truncate
  BEFORE TRUNCATE ON "Dossier"
  FOR EACH STATEMENT EXECUTE FUNCTION lv_append_only();
