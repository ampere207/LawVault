import { Module } from '@nestjs/common';
import { APP_FILTER } from '@nestjs/core';
import { LoggerModule } from 'nestjs-pino';
import { loggerParams } from './common/logger';
import { ProblemFilter } from './common/problem.filter';
import { HealthModule } from './modules/health/health.module';
import { InfraModule } from './infra/infra.module';
import { AnalysisModule } from './modules/analysis/analysis.module';
import { ApprovalsModule } from './modules/approvals/approvals.module';
import { AuthModule } from './modules/auth/auth.module';
import { AnomaliesModule } from './modules/anomalies/anomalies.module';
import { CorrelationModule } from './modules/correlation/correlation.module';
import { CaptureModule } from './modules/capture/capture.module';
import { CustodyModule } from './modules/custody/custody.module';
import { EvidenceModule } from './modules/evidence/evidence.module';
import { LedgerModule } from './modules/ledger/ledger.module';
import { VerificationModule } from './modules/verification/verification.module';
import { StorageModule } from './modules/storage/storage.module';
import { TasksModule } from './modules/tasks/tasks.module';
import { LegalModule } from './modules/legal/legal.module';
import { ResilienceModule } from './modules/resilience/resilience.module';
import { AnchorModule } from './modules/anchoring/anchor.module';
import { DossierModule } from './modules/dossier/dossier.module';
import { CopilotModule } from './modules/copilot/copilot.module';
import { AlertsModule } from './modules/alerts/alerts.module';

@Module({
  imports: [
    LoggerModule.forRoot(loggerParams),
    InfraModule,
    AuthModule,
    AlertsModule,
    StorageModule,
    LedgerModule,
    EvidenceModule,
    CaptureModule,
    AnalysisModule,
    CorrelationModule,
    AnomaliesModule,
    CustodyModule,
    ApprovalsModule,
    TasksModule,
    LegalModule,
    VerificationModule,
    AnchorModule,
    ResilienceModule,
    DossierModule,
    CopilotModule,
    HealthModule,
  ],
  providers: [{ provide: APP_FILTER, useClass: ProblemFilter }],
})
export class AppModule {}
