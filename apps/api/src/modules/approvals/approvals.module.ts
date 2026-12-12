import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { ApprovalPoliciesController } from './approval-policies.controller';
import { ApprovalPoliciesService } from './approval-policies.service';
import { ApprovalsController } from './approvals.controller';
import { ApprovalsService } from './approvals.service';

/** Approval requests and decisions, recorded on the ledger (P3.1), and their policies (spec §11.4). */
@Module({
  imports: [EvidenceModule],
  controllers: [ApprovalsController, ApprovalPoliciesController],
  providers: [ApprovalsService, ApprovalPoliciesService],
})
export class ApprovalsModule {}
