import { Global, Module } from '@nestjs/common';
import { AlertsController } from './alerts.controller';
import { AlertRulesService } from './alert-rules.service';
import { AlertsService } from './alerts.service';
import { InsiderScorer } from './insider-scorer';
import { InsiderService } from './insider.service';

/** Alerts, time/consistency rules and insider-threat scoring (spec §11.7, §11.8, §13.7). Global so any rule can raise. */
@Global()
@Module({
  controllers: [AlertsController],
  providers: [AlertsService, AlertRulesService, InsiderService, InsiderScorer],
  exports: [AlertsService, AlertRulesService, InsiderService],
})
export class AlertsModule {}
