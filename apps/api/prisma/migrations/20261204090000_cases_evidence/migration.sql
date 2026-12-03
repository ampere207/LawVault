-- CreateEnum
CREATE TYPE "CaseStatus" AS ENUM ('OPEN', 'UNDER_INVESTIGATION', 'CHARGESHEETED', 'CLOSED', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "CaseRole" AS ENUM ('LEAD', 'MEMBER', 'ANALYST', 'REVIEWER');

-- CreateEnum
CREATE TYPE "Sensitivity" AS ENUM ('NORMAL', 'RESTRICTED', 'SEALED');

-- CreateEnum
CREATE TYPE "EvidenceKind" AS ENUM ('ORIGINAL', 'DERIVATIVE');

-- CreateEnum
CREATE TYPE "MediaType" AS ENUM ('IMAGE', 'VIDEO', 'AUDIO', 'DOCUMENT', 'LOG', 'IOT', 'OTHER');

-- CreateEnum
CREATE TYPE "EvidenceStatus" AS ENUM ('RECEIVED', 'VERIFYING', 'REGISTERED', 'REJECTED', 'IN_CUSTODY', 'TRANSFER_PENDING', 'UNDER_EXAMINATION', 'SUBMITTED_TO_COURT', 'DISPOSAL_PENDING', 'DISPOSED');

-- CreateEnum
CREATE TYPE "EvidenceSource" AS ENUM ('DEVICE_SIGNED', 'WEB_UPLOAD', 'DERIVED', 'IMPORTED');

-- CreateEnum
CREATE TYPE "IntegrityState" AS ENUM ('VERIFIED', 'UNVERIFIED', 'MISMATCH', 'UNAVAILABLE');

-- CreateEnum
CREATE TYPE "TimeSource" AS ENUM ('DEVICE', 'SERVER', 'TSA', 'LEDGER', 'EXIF', 'MANUAL', 'EXTERNAL');

-- CreateEnum
CREATE TYPE "LocationSource" AS ENUM ('GPS', 'NETWORK', 'MANUAL', 'EXIF', 'NONE');

-- CreateEnum
CREATE TYPE "StorageBackend" AS ENUM ('IPFS', 'S3', 'LOCAL');

-- CreateEnum
CREATE TYPE "StorageState" AS ENUM ('HEALTHY', 'UNAVAILABLE', 'MISSING', 'CORRUPT');

-- CreateEnum
CREATE TYPE "IntegrityTrigger" AS ENUM ('INGEST', 'ON_ACCESS', 'SCHEDULED', 'MANUAL', 'RECOVERY');

-- CreateEnum
CREATE TYPE "IntegrityResult" AS ENUM ('PASS', 'FAIL', 'UNAVAILABLE');

-- CreateEnum
CREATE TYPE "UploadState" AS ENUM ('RECEIVING', 'FINALIZING', 'DONE', 'FAILED');

-- CreateTable
CREATE TABLE "Case" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "firNumber" TEXT,
    "policeStation" TEXT NOT NULL,
    "offenceSections" TEXT[],
    "status" "CaseStatus" NOT NULL DEFAULT 'OPEN',
    "sensitivity" "Sensitivity" NOT NULL DEFAULT 'NORMAL',
    "orgId" UUID NOT NULL,
    "leadUserId" UUID NOT NULL,
    "createdById" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Case_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CaseMember" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "caseRole" "CaseRole" NOT NULL,
    "addedById" UUID NOT NULL,
    "addedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "removedAt" TIMESTAMP(3),
    "removedById" UUID,

    CONSTRAINT "CaseMember_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Evidence" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "caseId" UUID NOT NULL,
    "parentId" UUID,
    "kind" "EvidenceKind" NOT NULL DEFAULT 'ORIGINAL',
    "mediaType" "MediaType" NOT NULL,
    "mimeType" TEXT NOT NULL,
    "sizeBytes" BIGINT NOT NULL,
    "sha256" TEXT NOT NULL,
    "originalFilename" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "sensitivity" "Sensitivity" NOT NULL DEFAULT 'NORMAL',
    "status" "EvidenceStatus" NOT NULL DEFAULT 'RECEIVED',
    "integrity" "IntegrityState" NOT NULL DEFAULT 'UNVERIFIED',
    "lastVerifiedAt" TIMESTAMP(3),
    "currentHolderUserId" UUID,
    "currentHolderOrg" "OrgCode",
    "legalHold" BOOLEAN NOT NULL DEFAULT false,
    "source" "EvidenceSource" NOT NULL,
    "captureId" UUID,
    "deviceId" TEXT,
    "uploadedById" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Evidence_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EvidenceMetadata" (
    "evidenceId" UUID NOT NULL,
    "capturedAt" TIMESTAMP(3),
    "capturedAtSource" "TimeSource",
    "capturedAtUncertaintySec" INTEGER,
    "receivedAt" TIMESTAMP(3) NOT NULL,
    "lat" DOUBLE PRECISION,
    "lon" DOUBLE PRECISION,
    "accuracyM" DOUBLE PRECISION,
    "locationSource" "LocationSource" NOT NULL DEFAULT 'NONE',
    "exif" JSONB,
    "deviceClockOffsetSec" INTEGER,
    "userNotes" TEXT,
    "missingFields" TEXT[],

    CONSTRAINT "EvidenceMetadata_pkey" PRIMARY KEY ("evidenceId")
);

-- CreateTable
CREATE TABLE "StorageObject" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "backend" "StorageBackend" NOT NULL,
    "locator" TEXT NOT NULL,
    "ciphertextSha256" TEXT NOT NULL,
    "ciphertextSize" BIGINT NOT NULL,
    "encFormat" TEXT NOT NULL DEFAULT 'LVENC1',
    "dekWrapped" TEXT NOT NULL,
    "kekId" TEXT NOT NULL,
    "kekVersion" INTEGER NOT NULL,
    "isPrimary" BOOLEAN NOT NULL,
    "state" "StorageState" NOT NULL DEFAULT 'HEALTHY',
    "lastVerifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "StorageObject_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "IntegrityCheck" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "storageObjectId" UUID,
    "trigger" "IntegrityTrigger" NOT NULL,
    "result" "IntegrityResult" NOT NULL,
    "computedSha256" TEXT,
    "scope" TEXT NOT NULL,
    "detail" TEXT,
    "durationMs" INTEGER NOT NULL,
    "actorUserId" UUID,
    "checkedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "IntegrityCheck_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Upload" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "filename" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "sensitivity" "Sensitivity" NOT NULL DEFAULT 'NORMAL',
    "declaredSha256" TEXT NOT NULL,
    "declaredSize" BIGINT NOT NULL,
    "offset" BIGINT NOT NULL DEFAULT 0,
    "state" "UploadState" NOT NULL DEFAULT 'RECEIVING',
    "failureCode" TEXT,
    "evidenceId" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Upload_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Case_code_key" ON "Case"("code");

-- CreateIndex
CREATE INDEX "Case_orgId_idx" ON "Case"("orgId");

-- CreateIndex
CREATE INDEX "CaseMember_caseId_idx" ON "CaseMember"("caseId");

-- CreateIndex
CREATE INDEX "CaseMember_userId_idx" ON "CaseMember"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "Evidence_code_key" ON "Evidence"("code");

-- CreateIndex
CREATE INDEX "Evidence_caseId_createdAt_idx" ON "Evidence"("caseId", "createdAt");

-- CreateIndex
CREATE INDEX "Evidence_sha256_idx" ON "Evidence"("sha256");

-- CreateIndex
CREATE INDEX "StorageObject_evidenceId_idx" ON "StorageObject"("evidenceId");

-- CreateIndex
CREATE INDEX "IntegrityCheck_evidenceId_checkedAt_idx" ON "IntegrityCheck"("evidenceId", "checkedAt");

-- CreateIndex
CREATE INDEX "Upload_userId_createdAt_idx" ON "Upload"("userId", "createdAt");

-- AddForeignKey
ALTER TABLE "CaseMember" ADD CONSTRAINT "CaseMember_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "Case"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Evidence" ADD CONSTRAINT "Evidence_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "Case"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EvidenceMetadata" ADD CONSTRAINT "EvidenceMetadata_evidenceId_fkey" FOREIGN KEY ("evidenceId") REFERENCES "Evidence"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StorageObject" ADD CONSTRAINT "StorageObject_evidenceId_fkey" FOREIGN KEY ("evidenceId") REFERENCES "Evidence"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "IntegrityCheck" ADD CONSTRAINT "IntegrityCheck_evidenceId_fkey" FOREIGN KEY ("evidenceId") REFERENCES "Evidence"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "IntegrityCheck" ADD CONSTRAINT "IntegrityCheck_storageObjectId_fkey" FOREIGN KEY ("storageObjectId") REFERENCES "StorageObject"("id") ON DELETE SET NULL ON UPDATE CASCADE;



-- ---------------------------------------------------------------------------------------------
-- At most one active membership per (case, user); history rows keep removedAt.
CREATE UNIQUE INDEX "CaseMember_active_unique" ON "CaseMember"("caseId", "userId") WHERE "removedAt" IS NULL;

-- Human-readable codes (spec §8.1): one DB sequence per kind and year, created on first use. Sequences are never
-- rolled back, so a number is never reused even if the inserting transaction fails.
CREATE OR REPLACE FUNCTION lv_next_code(kind text, yr int) RETURNS bigint AS $$
DECLARE
  seq text;
BEGIN
  IF kind !~ '^[A-Z]{2,4}$' OR yr < 2000 OR yr > 9999 THEN
    RAISE EXCEPTION 'lv_next_code: bad kind/year %/%', kind, yr;
  END IF;
  seq := format('lv_code_%s_%s', lower(kind), yr);
  IF to_regclass(seq) IS NULL THEN
    PERFORM pg_advisory_xact_lock(7002);
    EXECUTE format('CREATE SEQUENCE IF NOT EXISTS %I', seq);
  END IF;
  RETURN nextval(seq::regclass);
END;
$$ LANGUAGE plpgsql;

-- Integrity checks are evidence of verification: append-only, like the audit log.
CREATE OR REPLACE FUNCTION lv_append_only() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION '% is append-only: % is not allowed', TG_TABLE_NAME, TG_OP USING ERRCODE = 'insufficient_privilege';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER integrity_check_append_only
  BEFORE UPDATE OR DELETE ON "IntegrityCheck"
  FOR EACH ROW EXECUTE FUNCTION lv_append_only();

CREATE TRIGGER integrity_check_no_truncate
  BEFORE TRUNCATE ON "IntegrityCheck"
  FOR EACH STATEMENT EXECUTE FUNCTION lv_append_only();

-- AddForeignKey
ALTER TABLE "Case" ADD CONSTRAINT "Case_orgId_fkey" FOREIGN KEY ("orgId") REFERENCES "Org"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

