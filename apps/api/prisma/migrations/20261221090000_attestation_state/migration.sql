-- Android Key Attestation roots pinned (spec §12.1): each device records how its chain was judged.
CREATE TYPE "AttestationState" AS ENUM ('ROOT_VERIFIED', 'UNKNOWN_ROOT', 'NO_CHAIN');

ALTER TABLE "Device" ADD COLUMN "attestationState" "AttestationState";

-- Devices that sent no chain need no re-check. Devices with a chain stay null until the API judges them against
-- the pinned roots at start-up (CaptureService.recheckAttestations); they are never marked verified without it.
UPDATE "Device" SET "attestationState" = 'NO_CHAIN' WHERE cardinality("attestationChain") = 0;
