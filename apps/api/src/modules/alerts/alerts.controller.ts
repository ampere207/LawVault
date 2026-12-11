import { Body, Controller, Get, HttpCode, Param, Post, Query, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { alertRoutes } from '../../contracts/alerts';
import type { Actor } from '../../policy/policy';
import { Can, CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { AlertRulesService } from './alert-rules.service';
import { AlertsService } from './alerts.service';
import { InsiderService } from './insider.service';

@Controller()
export class AlertsController {
  constructor(
    private readonly alerts: AlertsService,
    private readonly insider: InsiderService,
    private readonly rules: AlertRulesService,
  ) {}

  @Get('alerts')
  @Can('alert.view', 'Alert')
  list(@Query() query: unknown, @CurrentActor() actor: Actor) {
    return this.alerts.list(actor, parse(alertRoutes.list.query, query));
  }

  @Get('alerts/:id')
  @Can('alert.view', 'Alert')
  get(@Param() params: unknown, @CurrentActor() actor: Actor) {
    return this.alerts.get(actor, parse(alertRoutes.get.params, params).id);
  }

  @Post('alerts/:id/ack')
  @HttpCode(200)
  @Can('alert.ack', 'Alert')
  ack(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(alertRoutes.ack.params, params);
    const { note } = parse(alertRoutes.ack.body, body ?? {});
    return this.alerts.ack(actor, id, note, reqMeta(req));
  }

  @Post('admin/alerts/run')
  @HttpCode(200)
  @Can('alert.run', 'Alert')
  runRules(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { reconcile } = parse(alertRoutes.runRules.body, body ?? {});
    return this.rules.runAs(actor, reconcile, reqMeta(req));
  }

  @Post('admin/insider/run')
  @HttpCode(200)
  @Can('insider.run', 'InsiderModel')
  run(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { days } = parse(alertRoutes.runInsider.body, body ?? {});
    return this.insider.runAs(actor, days, reqMeta(req));
  }
}
