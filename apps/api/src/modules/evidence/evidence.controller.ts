import { Controller, Get, HttpCode, Param, Post, Query, Req, Res, Body } from '@nestjs/common';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { Readable } from 'node:stream';
import { parse } from '../../common/validate';
import { evidenceRoutes } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { EvidenceService } from './evidence.service';

/** RFC 5987 filename for Content-Disposition (no header injection, non-ASCII kept). */
const dispositionName = (name: string) =>
  `filename="${name.replace(/[^\x20-\x7e]|["\\]/g, '_')}"; filename*=UTF-8''${encodeURIComponent(name)}`;

@Controller()
export class EvidenceController {
  constructor(private readonly evidence: EvidenceService) {}

  @Get('cases/:id/evidence')
  list(
    @Param() params: unknown,
    @Query() query: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(evidenceRoutes.list.params, params);
    return this.evidence.list(actor, id, parse(evidenceRoutes.list.query, query), reqMeta(req));
  }

  @Get('evidence/:id')
  get(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(evidenceRoutes.get.params, params);
    return this.evidence.get(actor, id, reqMeta(req));
  }

  @Get('evidence/:id/content')
  async content(
    @Param() params: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
    @Res() reply: FastifyReply,
  ) {
    const { id } = parse(evidenceRoutes.content.params, params);
    const header = (name: string) => {
      const v = req.headers[name];
      return Array.isArray(v) ? v[0] : v;
    };
    const c = await this.evidence.content(actor, id, reqMeta(req), {
      header: header('range'),
      ifRange: header('if-range'),
    });
    // Percent-encoded: header values are ASCII, names need not be.
    if (c.watermark) void reply.header('x-lv-watermark', encodeURIComponent(c.watermark));
    if (c.range)
      void reply
        .status(206)
        .header('content-range', `bytes ${c.range.start}-${c.range.end}/${c.size}`);
    return reply
      .headers({
        'content-type': c.mimeType,
        'content-length': String(c.range ? c.range.end - c.range.start + 1 : c.size),
        'content-disposition': `inline; ${dispositionName(c.filename)}`,
        // The fingerprint names the bytes exactly, so it is a strong validator for If-Range.
        'accept-ranges': 'bytes',
        etag: c.etag,
        'cache-control': 'no-store',
        'x-content-type-options': 'nosniff',
        'content-security-policy': "default-src 'none'; sandbox",
        'x-evidence-sha256': c.sha256,
        'x-served-from': c.servedFrom,
      })
      .send(Readable.from(c.stream));
  }

  @Post('evidence/:id/verify')
  @HttpCode(200)
  verify(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(evidenceRoutes.verify.params, params);
    return this.evidence.verify(actor, id, reqMeta(req));
  }

  @Post('evidence/:id/malware-scan')
  @HttpCode(200)
  rescan(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(evidenceRoutes.rescan.params, params);
    return this.evidence.rescan(actor, id, reqMeta(req));
  }

  @Post('evidence/:id/malware-review')
  @HttpCode(200)
  reviewMalware(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(evidenceRoutes.reviewMalware.params, params);
    return this.evidence.reviewMalware(
      actor,
      id,
      parse(evidenceRoutes.reviewMalware.body, body),
      reqMeta(req),
    );
  }
}
