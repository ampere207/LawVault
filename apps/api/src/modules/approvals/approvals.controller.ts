import { Body, Controller, Get, HttpCode, Param, Post, Query, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { approvalRoutes } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { ApprovalsService } from './approvals.service';

@Controller('approvals')
export class ApprovalsController {
  constructor(private readonly approvals: ApprovalsService) {}

  @Get()
  list(@Query() query: unknown, @CurrentActor() actor: Actor) {
    const { view } = parse(approvalRoutes.list.query, query ?? {});
    return this.approvals.list(actor, view);
  }

  @Post()
  @HttpCode(201)
  create(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    return this.approvals.create(actor, parse(approvalRoutes.create.body, body), reqMeta(req));
  }

  @Post(':id/decide')
  @HttpCode(200)
  decide(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(approvalRoutes.decide.params, params);
    return this.approvals.decide(actor, id, parse(approvalRoutes.decide.body, body), reqMeta(req));
  }

  @Post(':id/cancel')
  @HttpCode(200)
  cancel(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(approvalRoutes.cancel.params, params);
    return this.approvals.cancel(actor, id, reqMeta(req));
  }
}
