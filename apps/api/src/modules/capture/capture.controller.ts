import { Body, Controller, Delete, Get, Param, Post, Query, Req, Res } from '@nestjs/common';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { captureRoutes, IdParams } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { CaptureService } from './capture.service';

/** Device enrolment and signed captures (P2.1, spec §11.9). */
@Controller()
export class CaptureController {
  constructor(private readonly captures: CaptureService) {}

  @Post('devices/enroll-code')
  enrollCode(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    return this.captures.issueEnrollCode(
      actor,
      parse(captureRoutes.issueEnrollCode.body, body),
      reqMeta(req),
    );
  }

  @Get('devices/enrollable-users')
  enrollable(@CurrentActor() actor: Actor) {
    return this.captures.enrollableUsers(actor);
  }

  @Post('devices/register')
  register(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    return this.captures.register(
      actor,
      parse(captureRoutes.registerDevice.body, body),
      reqMeta(req),
    );
  }

  @Get('devices')
  list(@CurrentActor() actor: Actor) {
    return this.captures.list(actor);
  }

  @Delete('devices/:id')
  revoke(
    @Param() params: unknown,
    @Query() query: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(IdParams, params);
    const { reason } = parse(captureRoutes.revokeDevice.query, query);
    return this.captures.revoke(actor, id, reason, reqMeta(req));
  }

  @Post('captures')
  async create(
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
    @Res({ passthrough: true }) reply: FastifyReply,
  ) {
    const out = await this.captures.create(
      actor,
      parse(captureRoutes.createCapture.body, body),
      reqMeta(req),
    );
    void reply.status(out.replay ? 200 : 201);
    return out.body;
  }

  @Get('captures/:captureId/status')
  status(@Param() params: unknown, @CurrentActor() actor: Actor) {
    const { captureId } = parse(captureRoutes.captureStatus.params, params);
    return this.captures.status(actor, captureId);
  }

  @Get('evidence/:id/tsa')
  tsa(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(IdParams, params);
    return this.captures.tsaCheck(actor, id, reqMeta(req));
  }
}
