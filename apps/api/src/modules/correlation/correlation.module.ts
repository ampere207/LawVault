import { Module } from '@nestjs/common';
import { ServiceTokenGuard } from '../analysis/analysis.controller';
import { EvidenceModule } from '../evidence/evidence.module';
import { CorrelationController, InternalCorrelationController } from './correlation.controller';
import { CorrelationService } from './correlation.service';

/** Learned correlation (P2.4): suggestions, review queues, investigator labels. */
@Module({
  imports: [EvidenceModule],
  controllers: [CorrelationController, InternalCorrelationController],
  providers: [CorrelationService, ServiceTokenGuard],
})
export class CorrelationModule {}
