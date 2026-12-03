import { Body, Controller, Get, HttpCode, Param, Patch, Post, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { IdempotencyService } from '../../common/idempotency';
import { parse } from '../../common/validate';
import { userRoutes } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { Can, CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { UsersService } from './users.service';

@Controller('admin/users')
export class UsersController {
  constructor(
    private readonly users: UsersService,
    private readonly idem: IdempotencyService,
  ) {}

  @Get()
  @Can('users.manage', 'User')
  list() {
    return this.users.list();
  }

  @Post()
  @HttpCode(201)
  @Can('users.manage', 'User')
  create(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const input = parse(userRoutes.create.body, body);
    return this.idem.run(req, actor.userId, 'users.create', () =>
      this.users.create(actor, input, reqMeta(req)),
    );
  }

  @Patch(':id')
  @Can('users.manage', 'User')
  update(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(userRoutes.update.params, params);
    return this.users.update(actor, id, parse(userRoutes.update.body, body), reqMeta(req));
  }

  @Post(':id/revoke-sessions')
  @HttpCode(200)
  @Can('users.manage', 'User')
  revoke(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(userRoutes.revokeSessions.params, params);
    return this.users.revokeSessions(actor, id, reqMeta(req));
  }
}
