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
import { correlationRoutes, InternalSuggestionsBody } from '../../contracts/correlation';
import type { Actor } from '../../policy/policy';
import { ServiceTokenGuard } from '../analysis/analysis.controller';
import { CurrentActor, Public } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { CorrelationService } from './correlation.service';

@Controller()
export class CorrelationController {
  constructor(private readonly correlation: CorrelationService) {}

  @Get('cases/:id/correlations')
  list(
    @Param() params: unknown,
    @Query() query: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(correlationRoutes.list.params, params);
    return this.correlation.list(
      actor,
      id,
      parse(correlationRoutes.list.query, query),
      reqMeta(req),
    );
  }

  @Post('correlations/:id/review')
  @HttpCode(200)
  review(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(correlationRoutes.review.params, params);
    return this.correlation.review(
      actor,
      id,
      parse(correlationRoutes.review.body, body),
      reqMeta(req),
    );
  }

  @Post('cases/:id/correlations/run')
  @HttpCode(202)
  rescore(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(correlationRoutes.rescore.params, params);
    return this.correlation.rescore(actor, id, reqMeta(req));
  }
}

/** AI worker ↔ API (spec §11.5 INTERNAL). Not in the public OpenAPI document. */
@Public()
@UseGuards(ServiceTokenGuard)
@Controller('internal/correlation')
export class InternalCorrelationController {
  constructor(private readonly correlation: CorrelationService) {}

  @Get('cases/:id/items')
  items(@Param() params: unknown) {
    return this.correlation.items(parse(IdParams, params).id);
  }

  @Post('cases/:id/suggestions')
  @HttpCode(200)
  store(@Param() params: unknown, @Body() body: unknown) {
    return this.correlation.store(parse(IdParams, params).id, parse(InternalSuggestionsBody, body));
  }

  @Get('labels')
  labels() {
    return this.correlation.labels();
  }
}
