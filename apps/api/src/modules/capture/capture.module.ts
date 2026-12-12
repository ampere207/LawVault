import { Module } from '@nestjs/common';
import { AttestationStatusList } from './attestation/status-list';
import { EvidenceModule } from '../evidence/evidence.module';
import { CaptureController } from './capture.controller';
import { CaptureService } from './capture.service';

/** Secure capture: device registry, signed manifests, TSA checks (P2.1). */
@Module({
  imports: [EvidenceModule],
  controllers: [CaptureController],
  providers: [AttestationStatusList, CaptureService],
})
export class CaptureModule {}
