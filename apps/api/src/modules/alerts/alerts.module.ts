import { Global, Module } from '@nestjs/common';
import { AlertsController } from './alerts.controller';
import { AlertsService } from './alerts.service';
import { InsiderScorer } from './insider-scorer';
import { InsiderService } from './insider.service';

/** Alerts and insider-threat scoring (P4.2, spec §11.7, §13.7). Global so any rule can raise an alert. */
@Global()
@Module({
  controllers: [AlertsController],
  providers: [AlertsService, InsiderService, InsiderScorer],
  exports: [AlertsService, InsiderService],
})
export class AlertsModule {}
