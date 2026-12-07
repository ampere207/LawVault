import { Body, Controller, Get, HttpCode, Param, Post, Query, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { legalRoutes } from '../../contracts/legal';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { LegalService } from './legal.service';

/** The legal corpus is global reference material (spec §15.3); case-specific suggestions check the case. */
@Controller()
export class LegalController {
  constructor(private readonly legal: LegalService) {}

  @Get('legal/sources')
  sources() {
    return this.legal.sources();
  }

  @Get('legal/search')
  search(@Query() query: unknown) {
    return this.legal.search(parse(legalRoutes.search.query, query));
  }

  @Get('legal/sections/:act/:section')
  section(@Param() params: unknown) {
    const p = parse(legalRoutes.section.params, params);
    return this.legal.section(p.act, p.section);
  }

  @Get('legal/map')
  map(@Query() query: unknown) {
    return this.legal.map(parse(legalRoutes.map.query, query).old);
  }

  @Post('cases/:id/legal/suggest')
  @HttpCode(200)
  suggest(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(legalRoutes.suggest.params, params);
    return this.legal.suggest(actor, id, parse(legalRoutes.suggest.body, body), reqMeta(req));
  }
}
