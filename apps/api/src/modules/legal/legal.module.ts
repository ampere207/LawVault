import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { LegalController } from './legal.controller';
import { LegalService } from './legal.service';

/** Legal corpus search, old→new mapping and section suggestions (P3.3). */
@Module({
  imports: [EvidenceModule],
  controllers: [LegalController],
  providers: [LegalService],
  exports: [LegalService],
})
export class LegalModule {}
