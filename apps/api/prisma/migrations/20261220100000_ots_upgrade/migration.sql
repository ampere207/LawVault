-- OpenTimestamps receipt upgrade (`ots upgrade`): Bitcoin height read from the upgraded receipt, last check time.
ALTER TABLE "Anchor" ADD COLUMN "otsBitcoinHeight" INTEGER;
ALTER TABLE "Anchor" ADD COLUMN "otsCheckedAt" TIMESTAMP(3);
