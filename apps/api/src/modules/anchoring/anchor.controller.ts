import { Controller, Get, HttpCode, Param, Post, Query, Req, Res } from '@nestjs/common';
import { RouteConfig } from '@nestjs/platform-fastify';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import {
  AnchorOtsParams as OtsParams,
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

  @Public()
  @RouteConfig({ rateLimit: { max: 60, timeWindow: '1 minute' } })
  @Get('public/anchors/:batchId/ots')
  async otsFile(@Param() params: unknown, @Res({ passthrough: false }) reply: FastifyReply) {
    const { batchId } = parse(OtsParams, params);
    const file = await this.anchors.otsFileFor(batchId);
    return reply
      .header('content-type', 'application/vnd.opentimestamps.v1')
      .header('content-disposition', `attachment; filename="lawvault-anchor-${batchId}.ots"`)
      .send(file);
  }
}
