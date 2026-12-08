-- CreateEnum
CREATE TYPE "CopilotRole" AS ENUM ('USER', 'ASSISTANT');

-- CreateTable
CREATE TABLE "CopilotSession" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CopilotSession_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CopilotMessage" (
    "id" UUID NOT NULL,
    "sessionId" UUID NOT NULL,
    "role" "CopilotRole" NOT NULL,
    "text" TEXT,
    "answer" JSONB,
    "intent" TEXT,
    "engine" TEXT,
    "model" TEXT,
    "citedRefs" TEXT[],
    "latencyMs" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CopilotMessage_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "CopilotSession_userId_createdAt_idx" ON "CopilotSession"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "CopilotMessage_sessionId_createdAt_idx" ON "CopilotMessage"("sessionId", "createdAt");

-- AddForeignKey
ALTER TABLE "CopilotMessage" ADD CONSTRAINT "CopilotMessage_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES "CopilotSession"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- A conversation and what was asked and answered in it are kept as they were (append-only).
CREATE TRIGGER copilot_session_append_only
  BEFORE UPDATE OR DELETE ON "CopilotSession"
  FOR EACH ROW EXECUTE FUNCTION lv_append_only();

CREATE TRIGGER copilot_message_append_only
  BEFORE UPDATE OR DELETE ON "CopilotMessage"
  FOR EACH ROW EXECUTE FUNCTION lv_append_only();
