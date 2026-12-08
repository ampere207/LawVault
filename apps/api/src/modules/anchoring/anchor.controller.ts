import { Controller, Get, HttpCode, Param, Post, Query, Req } from '@nestjs/common';
import { RouteConfig } from '@nestjs/platform-fastify';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import {
  AnchorListQuery as ListQuery,
  AnchorProofParams as ProofParams,
} from '../../contracts/anchors';
import type { Actor } from '../../policy/policy';
import { Can, CurrentActor, Public } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { AnchorService } from './anchor.service';

@Controller()
export class AnchorController {
  constructor(private readonly anchors: AnchorService) {}

  @Get('anchors')
  @Can('anchor.view', 'Anchor')
  list(@Query() query: unknown) {
    const { limit } = parse(ListQuery, query ?? {});
    return this.anchors.list(limit);
  }

  @Post('admin/anchors/run')
  @HttpCode(200)
  @Can('anchor.run', 'Anchor')
  run(@CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    return this.anchors.runNow(actor, reqMeta(req));
  }

  @Public()
  @RouteConfig({ rateLimit: { max: 60, timeWindow: '1 minute' } })
  @Get('public/anchors/:batchId/proof/:leaf')
  proof(@Param() params: unknown) {
    const { batchId, leaf } = parse(ProofParams, params);
    return this.anchors.proof(batchId, leaf);
  }
}
