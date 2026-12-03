import { timingSafeEqual } from 'node:crypto';
import { Readable } from 'node:stream';
import {
  Body,
  type CanActivate,
  Controller,
  type ExecutionContext,
  Get,
  HttpCode,
  Injectable,
  Param,
  Post,
  Query,
  Req,
  Res,
  UseGuards,
} from '@nestjs/common';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { z } from 'zod';
import { config } from '../../common/config';
import { Problem } from '../../common/problem';
import { parse } from '../../common/validate';
import { IdParams } from '../../contracts';
import {
  analysisRoutes,
  InternalDerivativeQuery,
  InternalFinishBody,
  InternalRunBody,
} from '../../contracts/analysis';
import type { Actor } from '../../policy/policy';
import { CurrentActor, Public } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { AnalysisService } from './analysis.service';

@Controller()
export class AnalysisController {
  constructor(private readonly analysis: AnalysisService) {}

  @Get('evidence/:id/analysis')
  view(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(analysisRoutes.get.params, params);
    return this.analysis.view(actor, id, reqMeta(req));
  }

  @Post('evidence/:id/analysis')
  @HttpCode(202)
  run(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(analysisRoutes.run.params, params);
    return this.analysis.rerun(actor, id, reqMeta(req));
  }
}

/** The AI worker presents the shared service token; internal routes do not exist without one configured. */
@Injectable()
export class ServiceTokenGuard implements CanActivate {
  canActivate(ctx: ExecutionContext): boolean {
    const token = config().AI_SERVICE_TOKEN;
    if (!token) throw new Problem(404, 'NOT_FOUND', 'Not found');
    const req = ctx.switchToHttp().getRequest<FastifyRequest>();
    const got = Buffer.from(String(req.headers['x-lv-service-token'] ?? ''));
    const want = Buffer.from(token);
    if (got.length !== want.length || !timingSafeEqual(got, want))
      throw new Problem(401, 'UNAUTHENTICATED', 'Service token required');
    return true;
  }
}

const ContentQuery = z.object({ exp: z.coerce.number().int(), sig: z.string() });

/** AI worker ↔ API (spec §11.5 INTERNAL). Not in the public OpenAPI document. */
@Public()
@UseGuards(ServiceTokenGuard)
@Controller('internal/analysis/jobs/:id')
export class InternalAnalysisController {
  constructor(private readonly analysis: AnalysisService) {}

  @Post('start')
  start(@Param() params: unknown) {
    return this.analysis.start(parse(IdParams, params).id);
  }

  @Get('content')
  async content(
    @Param() params: unknown,
    @Query() query: unknown,
    @Res({ passthrough: true }) reply: FastifyReply,
  ) {
    const { exp, sig } = parse(ContentQuery, query);
    const c = await this.analysis.content(parse(IdParams, params).id, exp, sig);
    void reply.headers({
      'content-type': c.mimeType,
      'content-length': String(c.size),
      'x-evidence-sha256': c.sha256,
      'cache-control': 'no-store',
    });
    return reply.send(Readable.from(c.stream));
  }

  @Post('derivatives')
  derivative(@Param() params: unknown, @Query() query: unknown, @Req() req: FastifyRequest) {
    return this.analysis.addDerivative(
      parse(IdParams, params).id,
      parse(InternalDerivativeQuery, query),
      req.body as AsyncIterable<Uint8Array>,
    );
  }

  @Post('runs')
  runs(@Param() params: unknown, @Body() body: unknown) {
    return this.analysis.addRun(parse(IdParams, params).id, parse(InternalRunBody, body));
  }

  @Post('finish')
  finish(@Param() params: unknown, @Body() body: unknown) {
    return this.analysis.finish(parse(IdParams, params).id, parse(InternalFinishBody, body));
  }
}
