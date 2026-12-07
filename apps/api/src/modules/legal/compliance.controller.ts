import { Body, Controller, Get, HttpCode, Param, Post, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { IdempotencyService } from '../../common/idempotency';
import { parse } from '../../common/validate';
import { complianceRoutes } from '../../contracts/compliance';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { ComplianceService } from './compliance.service';

@Controller()
export class ComplianceController {
  constructor(
    private readonly compliance: ComplianceService,
    private readonly idem: IdempotencyService,
  ) {}

  @Get('cases/:id/compliance')
  report(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(complianceRoutes.report.params, params);
    return this.compliance.report(actor, id, reqMeta(req));
  }

  @Get('evidence/:id/sec63/:part')
  certificate(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id, part } = parse(complianceRoutes.certificate.params, params);
    return this.compliance.certificate(actor, id, part, reqMeta(req));
  }

  @Post('evidence/:id/sec63/:part')
  @HttpCode(201)
  save(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id, part } = parse(complianceRoutes.save.params, params);
    const input = parse(complianceRoutes.save.body, body);
    return this.idem.run(req, actor.userId, `sec63.save:${id}:${part}`, () =>
      this.compliance.save(actor, id, part, input, reqMeta(req)),
    );
  }
}
