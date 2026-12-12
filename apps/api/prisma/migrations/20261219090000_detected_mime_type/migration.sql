-- Content-type check at ingest (security checklist): the type detected from the first bytes.
ALTER TABLE "EvidenceMetadata" ADD COLUMN "detectedMimeType" TEXT;
