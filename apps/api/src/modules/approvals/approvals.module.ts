import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { ApprovalsController } from './approvals.controller';
import { ApprovalsService } from './approvals.service';

/** Approval requests and decisions, recorded on the ledger (P3.1). */
@Module({
  imports: [EvidenceModule],
  controllers: [ApprovalsController],
  providers: [ApprovalsService],
})
export class ApprovalsModule {}
