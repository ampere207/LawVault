-- approval_policies (spec §11.4): approver count and validity per approval kind, instead of constants.
CREATE TABLE "approval_policies" (
    "kind" "ApprovalKind" NOT NULL,
    "requiredApprovers" INTEGER NOT NULL,
    "ttlHours" INTEGER NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedById" UUID,

    CONSTRAINT "approval_policies_pkey" PRIMARY KEY ("kind"),
    -- The chaincode's limits: at most 5 approvers, at most 72 h, never below its own minimum per kind.
    CONSTRAINT "approval_policies_required" CHECK ("requiredApprovers" BETWEEN 1 AND 5
        AND ("kind" <> 'DISPOSITION' OR "requiredApprovers" >= 2)),
    CONSTRAINT "approval_policies_ttl" CHECK ("ttlHours" BETWEEN 1 AND 72)
);

-- The values the chaincode used as constants until now.
INSERT INTO "approval_policies" ("kind", "requiredApprovers", "ttlHours") VALUES
    ('TRANSFER', 1, 72),
    ('LEGAL_HOLD_SET', 1, 72),
    ('LEGAL_HOLD_RELEASE', 1, 72),
    ('DISPOSITION', 2, 72),
    ('SEALED_ACCESS', 1, 72);
