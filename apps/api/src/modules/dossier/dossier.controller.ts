import { Body, Controller, Get, Param, Post, Req, Res } from '@nestjs/common';
import { HttpCode } from '@nestjs/common';
import { RouteConfig } from '@nestjs/platform-fastify';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { Readable } from 'node:stream';
import { IdempotencyService } from '../../common/idempotency';
import { parse } from '../../common/validate';
import { dossierRoutes } from '../../contracts/dossier';
import type { Actor } from '../../policy/policy';
import { CurrentActor, Public } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { DossierService } from './dossier.service';

const PublicRateLimit = () => RouteConfig({ rateLimit: { max: 30, timeWindow: '1 minute' } });

@Controller()
export class DossierController {
  constructor(
    private readonly dossiers: DossierService,
    private readonly idem: IdempotencyService,
  ) {}

  @Post('cases/:id/dossiers')
  @HttpCode(201)
  create(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(dossierRoutes.create.params, params);
    const input = parse(dossierRoutes.create.body, body ?? {});
    return this.idem.run(req, actor.userId, `dossier.create:${id}`, () =>
      this.dossiers.generate(actor, id, input, reqMeta(req)),
    );
  }

  @Get('cases/:id/dossiers')
  list(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(dossierRoutes.list.params, params);
    return this.dossiers.list(actor, id, reqMeta(req));
  }

  @Get('dossiers/:id')
  get(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(dossierRoutes.get.params, params);
    return this.dossiers.get(actor, id, reqMeta(req));
  }

  @Get('dossiers/:id/manifest')
  async manifest(
    @Param() params: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
    @Res() reply: FastifyReply,
  ) {
    const { id } = parse(dossierRoutes.manifest.params, params);
    const m = await this.dossiers.manifestFile(actor, id, reqMeta(req));
    return reply
      .headers({
        'content-type': 'application/json; charset=utf-8',
        'content-disposition': `attachment; filename="${m.manifest.code}-manifest.json"`,
        'cache-control': 'no-store',
      })
      .send(JSON.stringify(m, null, 2));
  }

  @Get('dossiers/:id/pdf')
  async pdf(
    @Param() params: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
    @Res() reply: FastifyReply,
  ) {
    const { id } = parse(dossierRoutes.pdf.params, params);
    const p = await this.dossiers.pdf(actor, id, reqMeta(req));
    return reply
      .headers({
        'content-type': 'application/pdf',
        'content-length': String(p.size),
        'content-disposition': `attachment; filename="${p.code}.pdf"`,
        'cache-control': 'no-store',
        'x-content-type-options': 'nosniff',
        'x-dossier-sha256': p.sha256,
      })
      .send(Readable.from(p.stream));
  }

  @Public()
  @PublicRateLimit()
  @Get('public/dossiers/verify/:token')
  verify(@Param() params: unknown) {
    const { token } = parse(dossierRoutes.verify.params, params);
    return this.dossiers.verifyPublic(token);
  }
}
