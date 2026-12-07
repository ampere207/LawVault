import { Body, Controller, Get, HttpCode, Param, Post, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { custodyRoutes } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { CustodyService } from './custody.service';

@Controller('custody')
export class CustodyInboxController {
  constructor(private readonly custody: CustodyService) {}

  @Get('inbox')
  inbox(@CurrentActor() actor: Actor) {
    return this.custody.inbox(actor);
  }
}

@Controller('evidence/:id/custody')
export class CustodyController {
  constructor(private readonly custody: CustodyService) {}

  @Get()
  timeline(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(custodyRoutes.timeline.params, params);
    return this.custody.timeline(actor, id, reqMeta(req));
  }

  @Post('transfers')
  @HttpCode(200)
  initiate(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(custodyRoutes.initiate.params, params);
    return this.custody.initiate(actor, id, parse(custodyRoutes.initiate.body, body), reqMeta(req));
  }

  @Post('transfers/:seq/accept')
  @HttpCode(200)
  accept(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id, seq } = parse(custodyRoutes.accept.params, params);
    const { reason } = parse(custodyRoutes.accept.body, body ?? {});
    return this.custody.respond(actor, id, seq, 'AcceptTransfer', reason, reqMeta(req));
  }

  @Post('transfers/:seq/reject')
  @HttpCode(200)
  reject(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id, seq } = parse(custodyRoutes.reject.params, params);
    const { reason } = parse(custodyRoutes.reject.body, body ?? {});
    return this.custody.respond(actor, id, seq, 'RejectTransfer', reason, reqMeta(req));
  }

  @Post('transfers/:seq/cancel')
  @HttpCode(200)
  cancel(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id, seq } = parse(custodyRoutes.cancel.params, params);
    const { reason } = parse(custodyRoutes.cancel.body, body ?? {});
    return this.custody.respond(actor, id, seq, 'CancelTransfer', reason, reqMeta(req));
  }

  @Post('legal-hold')
  @HttpCode(200)
  setHold(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(custodyRoutes.setLegalHold.params, params);
    const { reason } = parse(custodyRoutes.setLegalHold.body, body);
    return this.custody.gated(actor, id, 'setLegalHold', reason, reqMeta(req));
  }

  @Post('legal-hold/release')
  @HttpCode(200)
  releaseHold(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(custodyRoutes.releaseLegalHold.params, params);
    const { reason } = parse(custodyRoutes.releaseLegalHold.body, body);
    return this.custody.gated(actor, id, 'releaseLegalHold', reason, reqMeta(req));
  }

  @Post('dispose')
  @HttpCode(200)
  dispose(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(custodyRoutes.dispose.params, params);
    const { reason } = parse(custodyRoutes.dispose.body, body);
    return this.custody.gated(actor, id, 'dispose', reason, reqMeta(req));
  }
}
