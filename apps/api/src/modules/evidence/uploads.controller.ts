import {
  Body,
  Controller,
  Get,
  Head,
  HttpCode,
  Param,
  Patch,
  Post,
  Req,
  Res,
} from '@nestjs/common';
import type { FastifyReply, FastifyRequest } from 'fastify';
import type { IncomingMessage } from 'node:http';
import { z } from 'zod';
import { IdempotencyService } from '../../common/idempotency';
import { Problem } from '../../common/problem';
import { parse } from '../../common/validate';
import { evidenceRoutes, IdParams } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { UploadsService } from './uploads.service';

export const TUS_CONTENT_TYPE = 'application/offset+octet-stream';
const TUS_VERSION = '1.0.0';
const OffsetHeader = z.coerce.number().int().min(0);

function tusHeaders(reply: FastifyReply) {
  void reply.header('Tus-Resumable', TUS_VERSION).header('Cache-Control', 'no-store');
}

function requireTus(req: FastifyRequest) {
  if (req.headers['tus-resumable'] !== TUS_VERSION)
    throw new Problem(412, 'TUS_VERSION_UNSUPPORTED', 'Tus-Resumable: 1.0.0 required');
}

/**
 * Web upload (spec §11.5): `POST /cases/:id/uploads` declares the file (name, type, size, client SHA-256) and
 * returns a tus 1.0 URL; the browser then sends bytes with HEAD/PATCH (resumable). Those two routes speak the tus
 * protocol, not JSON, so they are outside the OpenAPI document.
 */
@Controller()
export class UploadsController {
  constructor(
    private readonly uploads: UploadsService,
    private readonly idem: IdempotencyService,
  ) {}

  @Post('cases/:id/uploads')
  @HttpCode(201)
  create(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { id } = parse(evidenceRoutes.createUpload.params, params);
    const input = parse(evidenceRoutes.createUpload.body, body);
    return this.idem.run(req, actor.userId, `uploads.create:${id}`, () =>
      this.uploads.create(actor, id, input, reqMeta(req)),
    );
  }

  @Get('uploads/:id')
  get(@Param() params: unknown, @CurrentActor() actor: Actor) {
    const { id } = parse(evidenceRoutes.getUpload.params, params);
    return this.uploads.get(actor, id);
  }

  @Head('uploads/tus/:id')
  @HttpCode(200)
  async head(
    @Param() params: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
    @Res({ passthrough: true }) reply: FastifyReply,
  ) {
    requireTus(req);
    const { id } = parse(IdParams, params);
    const h = await this.uploads.head(actor, id);
    tusHeaders(reply);
    void reply.header('Upload-Offset', String(h.offset)).header('Upload-Length', String(h.length));
  }

  @Patch('uploads/tus/:id')
  @HttpCode(204)
  async patch(
    @Param() params: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
    @Res({ passthrough: true }) reply: FastifyReply,
  ) {
    requireTus(req);
    const { id } = parse(IdParams, params);
    if (req.headers['content-type'] !== TUS_CONTENT_TYPE)
      throw new Problem(415, 'UNSUPPORTED_MEDIA_TYPE', `Content-Type must be ${TUS_CONTENT_TYPE}`);
    const offset = OffsetHeader.safeParse(req.headers['upload-offset']);
    if (!offset.success)
      throw new Problem(400, 'VALIDATION_FAILED', 'Upload-Offset header required');
    const next = await this.uploads.append(actor, id, offset.data, req.body as IncomingMessage);
    tusHeaders(reply);
    void reply.header('Upload-Offset', String(next));
  }
}
