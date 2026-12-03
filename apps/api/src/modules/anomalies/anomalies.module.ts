import { Module } from '@nestjs/common';
import { ServiceTokenGuard } from '../analysis/analysis.controller';
import { EvidenceModule } from '../evidence/evidence.module';
import { AnomaliesController, InternalAnomaliesController } from './anomalies.controller';
import { AnomaliesService } from './anomalies.service';

/** Tamper screening flags and their review (P2.6). */
@Module({
  imports: [EvidenceModule],
  controllers: [AnomaliesController, InternalAnomaliesController],
  providers: [AnomaliesService, ServiceTokenGuard],
})
export class AnomaliesModule {}
