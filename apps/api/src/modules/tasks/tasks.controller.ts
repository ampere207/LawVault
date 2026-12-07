import { Body, Controller, Get, HttpCode, Param, Patch, Post, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { IdempotencyService } from '../../common/idempotency';
import { parse } from '../../common/validate';
import { taskRoutes } from '../../contracts/tasks';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { TasksService } from './tasks.service';

@Controller()
export class TasksController {
  constructor(
    private readonly tasks: TasksService,
    private readonly idem: IdempotencyService,
  ) {}

  @Get('cases/:id/map')
  map(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(taskRoutes.caseMap.params, params);
    return this.tasks.map(actor, id, reqMeta(req));
  }

  @Get('cases/:id/tasks')
  list(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(taskRoutes.list.params, params);
    return this.tasks.list(actor, id, reqMeta(req));
  }

  @Post('cases/:id/tasks')
  @HttpCode(201)
  create(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(taskRoutes.create.params, params);
    const input = parse(taskRoutes.create.body, body);
    return this.idem.run(req, actor.userId, `tasks.create:${id}`, () =>
      this.tasks.create(actor, id, input, reqMeta(req)),
    );
  }

  @Get('tasks/mine')
  mine(@CurrentActor() actor: Actor) {
    return this.tasks.mine(actor);
  }

  @Patch('tasks/:id')
  update(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(taskRoutes.update.params, params);
    return this.tasks.update(actor, id, parse(taskRoutes.update.body, body), reqMeta(req));
  }

  @Post('tasks/:id/complete')
  @HttpCode(200)
  complete(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(taskRoutes.complete.params, params);
    return this.tasks.complete(actor, id, parse(taskRoutes.complete.body, body), reqMeta(req));
  }
}
