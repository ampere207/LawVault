import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import {
  AnalysisController,
  InternalAnalysisController,
  ServiceTokenGuard,
} from './analysis.controller';
import { AnalysisService } from './analysis.service';

/** Content intelligence (P2.3): analysis jobs, provenance, extracted content and derivatives. */
@Module({
  imports: [EvidenceModule],
  controllers: [AnalysisController, InternalAnalysisController],
  providers: [AnalysisService, ServiceTokenGuard],
})
export class AnalysisModule {}
