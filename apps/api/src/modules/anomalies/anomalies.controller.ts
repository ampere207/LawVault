import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { IdParams } from '../../contracts';
import { anomalyRoutes, InternalAnomaliesBody } from '../../contracts/anomalies';
import type { Actor } from '../../policy/policy';
import { ServiceTokenGuard } from '../analysis/analysis.controller';
import { CurrentActor, Public } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { AnomaliesService } from './anomalies.service';

@Controller()
export class AnomaliesController {
  constructor(private readonly anomalies: AnomaliesService) {}

  @Get('cases/:id/anomalies')
  list(
    @Param() params: unknown,
    @Query() query: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(anomalyRoutes.list.params, params);
    return this.anomalies.list(actor, id, parse(anomalyRoutes.list.query, query), reqMeta(req));
  }

  @Post('anomalies/:id/review')
  @HttpCode(200)
  review(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(anomalyRoutes.review.params, params);
    return this.anomalies.review(actor, id, parse(anomalyRoutes.review.body, body), reqMeta(req));
  }
}

/** AI worker ↔ API (spec §11.5 INTERNAL). Not in the public OpenAPI document. */
@Public()
@UseGuards(ServiceTokenGuard)
@Controller('internal/analysis/jobs/:id')
export class InternalAnomaliesController {
  constructor(private readonly anomalies: AnomaliesService) {}

  @Post('anomalies')
  @HttpCode(200)
  store(@Param() params: unknown, @Body() body: unknown) {
    return this.anomalies.store(parse(IdParams, params).id, parse(InternalAnomaliesBody, body));
  }
}
