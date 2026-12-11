-- CreateEnum
CREATE TYPE "AlertSeverity" AS ENUM ('INFO', 'WARN', 'HIGH', 'CRITICAL');

-- CreateTable
CREATE TABLE "Alert" (
    "id" UUID NOT NULL,
    "severity" "AlertSeverity" NOT NULL,
    "kind" TEXT NOT NULL,
    "caseId" UUID,
    "evidenceId" UUID,
    "subjectUserId" UUID,
    "anomalyId" UUID,
    "org" "OrgCode",
    "recipientRoles" "Role"[],
    "message" TEXT NOT NULL,
    "details" JSONB NOT NULL DEFAULT '{}',
    "dedupeKey" TEXT NOT NULL,
    "ackById" UUID,
    "ackAt" TIMESTAMP(3),
    "ackNote" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Alert_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Alert_dedupeKey_key" ON "Alert"("dedupeKey");

-- CreateIndex
CREATE INDEX "Alert_createdAt_idx" ON "Alert"("createdAt");

-- CreateIndex
CREATE INDEX "Alert_ackAt_createdAt_idx" ON "Alert"("ackAt", "createdAt");

-- An alert is never deleted, and only its acknowledgement can be set, once.
CREATE FUNCTION lv_alert_ack_only() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Alert rows are append-only';
  END IF;
  IF OLD."ackAt" IS NOT NULL
     OR NEW."id" IS DISTINCT FROM OLD."id"
     OR NEW."severity" IS DISTINCT FROM OLD."severity"
     OR NEW."kind" IS DISTINCT FROM OLD."kind"
     OR NEW."message" IS DISTINCT FROM OLD."message"
     OR NEW."details" IS DISTINCT FROM OLD."details"
     OR NEW."dedupeKey" IS DISTINCT FROM OLD."dedupeKey"
     OR NEW."subjectUserId" IS DISTINCT FROM OLD."subjectUserId"
     OR NEW."anomalyId" IS DISTINCT FROM OLD."anomalyId"
     OR NEW."createdAt" IS DISTINCT FROM OLD."createdAt" THEN
    RAISE EXCEPTION 'Alert rows can only be acknowledged, once';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER alert_ack_only
  BEFORE UPDATE OR DELETE ON "Alert"
  FOR EACH ROW EXECUTE FUNCTION lv_alert_ack_only();

-- One insider-threat flag per user per day (Anomaly rows with no evidence item).
CREATE UNIQUE INDEX "Anomaly_insider_user_rule_key" ON "Anomaly"("userId", "rule") WHERE "evidenceId" IS NULL;
