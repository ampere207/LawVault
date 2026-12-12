import { Module } from '@nestjs/common';
import { Rfc3161Tsa, TsaPort } from '../capture/tsa';
import { CaseAccess } from '../cases/case-access.service';
import { AnalysisQueue } from './analysis-queue';
import { CasesController } from '../cases/cases.controller';
import { CasesService } from '../cases/cases.service';
import { EvidenceController } from './evidence.controller';
import { EvidenceService } from './evidence.service';
import { IngestService } from './ingest.service';
import { Quarantine } from './quarantine';
import { ClamdScanner, ScanPort } from './scan';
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
    AnalysisQueue,
    { provide: TsaPort, useClass: Rfc3161Tsa },
    { provide: ScanPort, useClass: ClamdScanner },
  ],
  exports: [CaseAccess, EvidenceService, UploadsService, TsaPort, AnalysisQueue],
})
export class EvidenceModule {}
