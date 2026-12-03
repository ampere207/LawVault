import { Controller, Get, HttpCode, Param, Post, Req } from '@nestjs/common';
import { RouteConfig } from '@nestjs/platform-fastify';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { verificationRoutes } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { CurrentActor, Public } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { VerificationService } from './verification.service';

const PublicRateLimit = () => RouteConfig({ rateLimit: { max: 30, timeWindow: '1 minute' } });

@Controller()
export class VerificationController {
  constructor(private readonly verification: VerificationService) {}

  @Post('evidence/:id/qr')
  @HttpCode(200)
  issue(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(verificationRoutes.issue.params, params);
    return this.verification.issue(actor, id, reqMeta(req));
  }

  @Public()
  @PublicRateLimit()
  @Get('public/verify/:token')
  verify(@Param() params: unknown) {
    const { token } = parse(verificationRoutes.verify.params, params);
    return this.verification.verify(token);
  }

  @Public()
  @PublicRateLimit()
  @Get('public/keys')
  keys() {
    return this.verification.keys();
  }
}
