-- Named recipients (spec §11.7: integrity FAIL also goes to the case lead).
ALTER TABLE "Alert" ADD COLUMN "recipientUserIds" UUID[] NOT NULL DEFAULT ARRAY[]::UUID[];

-- Recipients are fixed when the alert is raised, like everything else except the acknowledgement.
CREATE OR REPLACE FUNCTION lv_alert_ack_only() RETURNS trigger AS $$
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
     OR NEW."recipientRoles" IS DISTINCT FROM OLD."recipientRoles"
     OR NEW."recipientUserIds" IS DISTINCT FROM OLD."recipientUserIds"
     OR NEW."org" IS DISTINCT FROM OLD."org"
     OR NEW."createdAt" IS DISTINCT FROM OLD."createdAt" THEN
    RAISE EXCEPTION 'Alert rows can only be acknowledged, once';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
