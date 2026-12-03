import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { CustodyController, CustodyInboxController } from './custody.controller';
import { CustodyService } from './custody.service';

/** Custody steps on the ledger and the mirrored timeline (P1.3). */
@Module({
  imports: [EvidenceModule],
  controllers: [CustodyInboxController, CustodyController],
  providers: [CustodyService],
})
export class CustodyModule {}
