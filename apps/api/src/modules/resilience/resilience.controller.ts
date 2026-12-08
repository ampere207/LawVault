import { Body, Controller, Get, HttpCode, Param, Post, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import {
  RecoveryDecisionSchema,
  RecoveryRequestSchema,
  ScanRequestSchema,
} from '../../contracts/resilience';
import type { Actor } from '../../policy/policy';
import { Can, CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { ResilienceService } from './resilience.service';
import { z } from 'zod';

const IdParams = z.object({ id: z.uuid() });

@Controller('admin/resilience')
export class ResilienceController {
  constructor(private readonly svc: ResilienceService) {}

  @Get()
  @Can('resilience.view', 'Storage')
  dashboard() {
    return this.svc.dashboard();
  }

  @Post('scan')
  @HttpCode(200)
  @Can('resilience.operate', 'Storage')
  async scan(@Body() body: unknown, @CurrentActor() actor: Actor) {
    const { kind } = parse(ScanRequestSchema, body ?? {});
    return this.svc.scanView(await this.svc.scan(kind, 'MANUAL', actor.userId));
  }

  @Post('recoveries')
  @HttpCode(201)
  @Can('resilience.operate', 'RecoveryRequest')
  request(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    return this.svc.requestRecovery(actor, parse(RecoveryRequestSchema, body ?? {}), reqMeta(req));
  }

  @Post('recoveries/:id/approve')
  @HttpCode(200)
  @Can('resilience.approveRecovery', 'RecoveryRequest')
  approve(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(IdParams, params);
    const { note } = parse(RecoveryDecisionSchema, body ?? {});
    return this.svc.approve(actor, id, note, reqMeta(req));
  }

  @Post('recoveries/:id/reject')
  @HttpCode(200)
  @Can('resilience.approveRecovery', 'RecoveryRequest')
  reject(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(IdParams, params);
    const { note } = parse(RecoveryDecisionSchema, body ?? {});
    return this.svc.reject(actor, id, note, reqMeta(req));
  }
}
