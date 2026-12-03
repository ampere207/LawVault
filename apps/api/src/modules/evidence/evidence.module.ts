import { Module } from '@nestjs/common';
import { Rfc3161Tsa, TsaPort } from '../capture/tsa';
import { CaseAccess } from '../cases/case-access.service';
import { CasesController } from '../cases/cases.controller';
import { CasesService } from '../cases/cases.service';
import { EvidenceController } from './evidence.controller';
import { EvidenceService } from './evidence.service';
import { IngestService } from './ingest.service';
import { Quarantine } from './quarantine';
import { UploadsController } from './uploads.controller';
import { UploadsService } from './uploads.service';

/** Cases, membership, evidence reads and web uploads (P1.2). */
@Module({
  controllers: [CasesController, EvidenceController, UploadsController],
  providers: [
    CaseAccess,
    CasesService,
    EvidenceService,
    UploadsService,
    IngestService,
    Quarantine,
    { provide: TsaPort, useClass: Rfc3161Tsa },
  ],
  exports: [CaseAccess, EvidenceService, UploadsService, TsaPort],
})
export class EvidenceModule {}
