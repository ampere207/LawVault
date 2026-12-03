import { Body, Controller, Delete, Get, HttpCode, Param, Patch, Post, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { IdempotencyService } from '../../common/idempotency';
import { parse } from '../../common/validate';
import { caseRoutes } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { Can, CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { CasesService } from './cases.service';

@Controller('cases')
export class CasesController {
  constructor(
    private readonly cases: CasesService,
    private readonly idem: IdempotencyService,
  ) {}

  @Get()
  list(@CurrentActor() actor: Actor) {
    return this.cases.list(actor);
  }

  @Post()
  @HttpCode(201)
  @Can('case.create', 'Case')
  create(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const input = parse(caseRoutes.create.body, body);
    return this.idem.run(req, actor.userId, 'cases.create', () =>
      this.cases.create(actor, input, reqMeta(req)),
    );
  }

  @Get(':id')
  get(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(caseRoutes.get.params, params);
    return this.cases.get(actor, id, reqMeta(req));
  }

  @Patch(':id')
  update(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(caseRoutes.update.params, params);
    return this.cases.update(actor, id, parse(caseRoutes.update.body, body), reqMeta(req));
  }

  @Get(':id/members')
  members(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(caseRoutes.members.params, params);
    return this.cases.members(actor, id, reqMeta(req));
  }

  @Get(':id/member-candidates')
  candidates(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(caseRoutes.candidates.params, params);
    return this.cases.candidates(actor, id, reqMeta(req));
  }

  @Post(':id/members')
  @HttpCode(201)
  addMember(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(caseRoutes.addMember.params, params);
    const input = parse(caseRoutes.addMember.body, body);
    return this.idem.run(req, actor.userId, `cases.addMember:${id}`, () =>
      this.cases.addMember(actor, id, input, reqMeta(req)),
    );
  }

  @Delete(':id/members/:userId')
  @HttpCode(204)
  async removeMember(
    @Param() params: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id, userId } = parse(caseRoutes.removeMember.params, params);
    await this.cases.removeMember(actor, id, userId, reqMeta(req));
  }
}
