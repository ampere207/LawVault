-- CreateEnum
CREATE TYPE "TaskKind" AS ENUM ('GENERAL', 'SEARCH_SEIZURE', 'SCENE_VISIT');

-- CreateEnum
CREATE TYPE "Sec63Part" AS ENUM ('A', 'B');

-- CreateEnum
CREATE TYPE "Sec63Status" AS ENUM ('DRAFT', 'FINAL');

-- AlterTable
ALTER TABLE "Task" ADD COLUMN "kind" "TaskKind" NOT NULL DEFAULT 'GENERAL';

-- CreateTable
CREATE TABLE "Sec63Certificate" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "part" "Sec63Part" NOT NULL,
    "version" INTEGER NOT NULL,
    "templateVersion" TEXT NOT NULL,
    "fields" JSONB NOT NULL,
    "status" "Sec63Status" NOT NULL,
    "contentSha256" TEXT NOT NULL,
    "authorId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Sec63Certificate_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Sec63Certificate_evidenceId_part_version_key" ON "Sec63Certificate"("evidenceId", "part", "version");

-- CreateIndex
CREATE INDEX "Sec63Certificate_caseId_idx" ON "Sec63Certificate"("caseId");

-- Certificate versions are append-only: a change is a new version.
CREATE TRIGGER sec63_certificate_append_only
  BEFORE UPDATE OR DELETE ON "Sec63Certificate"
  FOR EACH ROW EXECUTE FUNCTION lv_append_only();

CREATE TRIGGER sec63_certificate_no_truncate
  BEFORE TRUNCATE ON "Sec63Certificate"
  FOR EACH STATEMENT EXECUTE FUNCTION lv_append_only();
