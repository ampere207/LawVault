import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { LegalModule } from '../legal/legal.module';
import { CopilotController, InternalCopilotController } from './copilot.controller';
import { CopilotService } from './copilot.service';
import { OrchestratorClient } from './orchestrator.client';
import { ScopeTokens } from './scope-token';
import { CopilotTools } from './tools.service';

/** Grounded, read-only, permission-scoped copilot (P4.1, spec §16). */
@Module({
  imports: [EvidenceModule, LegalModule],
  controllers: [CopilotController, InternalCopilotController],
  providers: [CopilotService, CopilotTools, ScopeTokens, OrchestratorClient],
})
export class CopilotModule {}
