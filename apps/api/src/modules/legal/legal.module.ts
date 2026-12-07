import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { ComplianceController } from './compliance.controller';
import { ComplianceService } from './compliance.service';
import { LegalController } from './legal.controller';
import { LegalService } from './legal.service';

/** Legal corpus search, old→new mapping and section suggestions (P3.3); compliance and s.63 certificates (P3.4). */
@Module({
  imports: [EvidenceModule],
  controllers: [LegalController, ComplianceController],
  providers: [LegalService, ComplianceService],
  exports: [LegalService, ComplianceService],
})
export class LegalModule {}
