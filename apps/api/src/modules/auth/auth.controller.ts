import { Body, Controller, Get, HttpCode, Post, Req, Res } from '@nestjs/common';
import { RouteConfig } from '@nestjs/platform-fastify';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { config } from '../../common/config';
import { problems } from '../../common/problem';
import { parse } from '../../common/validate';
import { authRoutes } from '../../contracts';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { randomToken } from './crypto';
import { AuthService } from './auth.service';
import { CurrentActor, Public, type AuthedRequest } from './decorators';
import { reqMeta } from './request-meta';
import { toUserSummary } from '../users/users.mapper';

export const REFRESH_COOKIE = 'lv_rt';
export const CSRF_COOKIE = 'lv_csrf';
const COOKIE_PATH = '/api/v1/auth';
const clientOf = (req: FastifyRequest): 'web' | 'mobile' =>
  req.headers['x-client'] === 'mobile' ? 'mobile' : 'web';

/** Strict per-IP rate limit on auth endpoints (spec §11.1). */
const AuthRateLimit = () => RouteConfig({ rateLimit: { max: 10, timeWindow: '1 minute' } });

@Controller('auth')
export class AuthController {
  constructor(
    private readonly auth: AuthService,
    private readonly db: PrismaService,
  ) {}

  private setWebTokens(res: FastifyReply, refresh: string, expiresAt?: Date) {
    const secure = config().COOKIE_SECURE === 'true';
    const maxAge = expiresAt
      ? Math.max(0, Math.floor((expiresAt.getTime() - Date.now()) / 1000))
      : config().REFRESH_TOKEN_TTL_SEC;
    void res.setCookie(REFRESH_COOKIE, refresh, {
      httpOnly: true,
      secure,
      sameSite: 'strict',
      path: COOKIE_PATH,
      maxAge,
    });
    // Double-submit CSRF token: readable by the SPA, echoed in X-CSRF-Token on refresh.
    void res.setCookie(CSRF_COOKIE, randomToken(18), {
      httpOnly: false,
      secure,
      sameSite: 'strict',
      path: '/',
      maxAge,
    });
  }

  @Public()
  @AuthRateLimit()
  @Post('login')
  @HttpCode(200)
  async login(@Body() body: unknown, @Req() req: FastifyRequest) {
    const b = parse(authRoutes.login.body, body);
    return this.auth.login(b.username, b.password, reqMeta(req));
  }

  @Public()
  @AuthRateLimit()
  @Post('mfa/enroll')
  @HttpCode(200)
  async enroll(@Body() body: unknown, @Req() req: FastifyRequest) {
    return this.auth.enrollMfa(parse(authRoutes.mfaEnroll.body, body).mfaToken, reqMeta(req));
  }

  @Public()
  @AuthRateLimit()
  @Post('mfa/verify')
  @HttpCode(200)
  async verify(
    @Body() body: unknown,
    @Req() req: FastifyRequest,
    @Res({ passthrough: true }) res: FastifyReply,
  ) {
    const b = parse(authRoutes.mfaVerify.body, body);
    const client = clientOf(req);
    const ua = reqMeta(req).userAgent ?? undefined;
    const r = await this.auth.verifyMfa(b.mfaToken, b.code, client, {
      ...reqMeta(req),
      ...(ua ? { deviceInfo: ua } : {}),
    });
    if (client === 'web') {
      this.setWebTokens(res, r.refresh);
      return { accessToken: r.accessToken, expiresIn: r.expiresIn, user: r.user };
    }
    return {
      accessToken: r.accessToken,
      expiresIn: r.expiresIn,
      user: r.user,
      refreshToken: r.refresh,
    };
  }

  @Public()
  @AuthRateLimit()
  @Post('refresh')
  @HttpCode(200)
  async refresh(
    @Body() body: unknown,
    @Req() req: FastifyRequest,
    @Res({ passthrough: true }) res: FastifyReply,
  ) {
    const b = parse(authRoutes.refresh.body, body ?? {});
    const client = clientOf(req);
    let token: string | undefined;
    if (client === 'web') {
      const csrfHeader = req.headers['x-csrf-token'];
      if (!csrfHeader || csrfHeader !== req.cookies[CSRF_COOKIE])
        throw problems.forbidden('CSRF_FAILED');
      token = req.cookies[REFRESH_COOKIE];
    } else token = b.refreshToken;
    if (!token) throw problems.unauthenticated('REFRESH_INVALID');
    const r = await this.auth.refresh(token, reqMeta(req));
    if (client === 'web') {
      this.setWebTokens(res, r.refresh);
      return { accessToken: r.accessToken, expiresIn: r.expiresIn, user: r.user };
    }
    return {
      accessToken: r.accessToken,
      expiresIn: r.expiresIn,
      user: r.user,
      refreshToken: r.refresh,
    };
  }

  @Post('logout')
  @HttpCode(204)
  async logout(
    @Req() req: AuthedRequest & { sid?: string },
    @CurrentActor() actor: Actor,
    @Res({ passthrough: true }) res: FastifyReply,
  ) {
    await this.auth.logout(String(req.sid), actor.userId, reqMeta(req));
    void res.clearCookie(REFRESH_COOKIE, { path: COOKIE_PATH });
  }

  @Get('me')
  async me(@CurrentActor() actor: Actor) {
    const u = await this.db.user.findUniqueOrThrow({
      where: { id: actor.userId },
      include: { org: true },
    });
    return toUserSummary(u);
  }
}
