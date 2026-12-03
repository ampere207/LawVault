-- CreateEnum
CREATE TYPE "DeviceStatus" AS ENUM ('PENDING_LEDGER', 'ACTIVE', 'REVOKED');

-- CreateEnum
CREATE TYPE "KeySecurityLevel" AS ENUM ('STRONGBOX', 'TEE', 'SECURE_ENCLAVE', 'SOFTWARE');

-- AlterTable
ALTER TABLE "Upload" ADD COLUMN     "captureId" UUID;

-- CreateTable
CREATE TABLE "Device" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "orgCode" "OrgCode" NOT NULL,
    "platform" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "publicKeyPem" TEXT NOT NULL,
    "attestationChain" TEXT[],
    "attestationNote" TEXT NOT NULL,
    "keyAlgo" TEXT NOT NULL DEFAULT 'ECDSA_P256_SHA256',
    "securityLevel" "KeySecurityLevel" NOT NULL,
    "status" "DeviceStatus" NOT NULL DEFAULT 'PENDING_LEDGER',
    "registeredTxId" TEXT,
    "revokedAt" TIMESTAMP(3),
    "revokedReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Device_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DeviceEnrollCode" (
    "id" UUID NOT NULL,
    "codeHash" TEXT NOT NULL,
    "userId" UUID NOT NULL,
    "issuedById" UUID NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "usedAt" TIMESTAMP(3),
    "deviceId" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DeviceEnrollCode_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CaptureRecord" (
    "id" UUID NOT NULL,
    "deviceId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "taskId" TEXT,
    "manifest" JSONB NOT NULL,
    "manifestSha256" TEXT NOT NULL,
    "manifestSignature" TEXT NOT NULL,
    "uploadId" UUID NOT NULL,
    "evidenceId" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CaptureRecord_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TsaToken" (
    "id" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,
    "tsaName" TEXT NOT NULL,
    "tokenDer" BYTEA NOT NULL,
    "tokenSha256" TEXT NOT NULL,
    "genTime" TIMESTAMP(3) NOT NULL,
    "hashAlgo" TEXT NOT NULL,
    "verified" BOOLEAN NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TsaToken_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Device_userId_idx" ON "Device"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "DeviceEnrollCode_codeHash_key" ON "DeviceEnrollCode"("codeHash");

-- CreateIndex
CREATE UNIQUE INDEX "CaptureRecord_uploadId_key" ON "CaptureRecord"("uploadId");

-- CreateIndex
CREATE UNIQUE INDEX "TsaToken_evidenceId_key" ON "TsaToken"("evidenceId");

-- CreateIndex
CREATE UNIQUE INDEX "Upload_captureId_key" ON "Upload"("captureId");

-- AddForeignKey
ALTER TABLE "CaptureRecord" ADD CONSTRAINT "CaptureRecord_deviceId_fkey" FOREIGN KEY ("deviceId") REFERENCES "Device"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

