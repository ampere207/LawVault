import { Body, Controller, Get, HttpCode, Param, Post, Req, Res, UseGuards } from '@nestjs/common';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { IdempotencyService } from '../../common/idempotency';
import { Problem } from '../../common/problem';
import { parse } from '../../common/validate';
import { copilotRoutes, CopilotToolInput, CopilotToolName } from '../../contracts/copilot';
import type { Actor } from '../../policy/policy';
import { ServiceTokenGuard } from '../analysis/analysis.controller';
import { CurrentActor, Public } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { CopilotService } from './copilot.service';
import { ScopeTokens } from './scope-token';
import { CopilotTools } from './tools.service';

@Controller('copilot/sessions')
export class CopilotController {
  constructor(
    private readonly copilot: CopilotService,
    private readonly idem: IdempotencyService,
  ) {}

  @Post()
  @HttpCode(201)
  create(@Body() body: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { caseId } = parse(copilotRoutes.create.body, body ?? {});
    return this.idem.run(req, actor.userId, 'copilot.create', () =>
      this.copilot.create(actor, caseId, reqMeta(req)),
    );
  }

  @Get(':id')
  get(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(copilotRoutes.get.params, params);
    return this.copilot.get(actor, id, reqMeta(req));
  }

  /**
   * text/event-stream. Authorization and validation happen before the stream opens, so a refusal is an ordinary
   * problem response; after that, failures arrive as an `error` event.
   */
  @Post(':id/messages')
  async ask(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
    @Res() reply: FastifyReply,
  ) {
    const { id } = parse(copilotRoutes.ask.params, params);
    const { question } = parse(copilotRoutes.ask.body, body ?? {});
    const { run } = await this.copilot.prepare(actor, id, reqMeta(req));
    reply.hijack();
    const raw = reply.raw;
    raw.writeHead(200, {
      ...(reply.getHeaders() as Record<string, string>),
      'content-type': 'text/event-stream; charset=utf-8',
      'cache-control': 'no-store',
      'x-accel-buffering': 'no',
      connection: 'keep-alive',
    });
    const send = (e: object) => raw.write(`data: ${JSON.stringify(e)}\n\n`);
    try {
      await run(question, send);
    } catch (e) {
      send(
        e instanceof Problem
          ? { type: 'error', code: e.code, title: e.message }
          : { type: 'error', code: 'COPILOT_UNAVAILABLE', title: 'The copilot failed' },
      );
    } finally {
      raw.end();
    }
  }
}

/**
 * AI orchestrator → API read-only tools (spec §16.2). Needs the shared service token *and* a valid scope token;
 * each call re-checks the case and the user's permission. Not in the public OpenAPI document.
 */
@Public()
@UseGuards(ServiceTokenGuard)
@Controller('internal/copilot')
export class InternalCopilotController {
  constructor(
    private readonly tokens: ScopeTokens,
    private readonly tools: CopilotTools,
  ) {}

  @Get('scope-key')
  scopeKey() {
    return { alg: 'EdDSA', crv: 'Ed25519', publicKeyPem: this.tokens.publicPem() };
  }

  @Post('tools/:name')
  @HttpCode(200)
  async tool(@Param('name') name: string, @Body() body: unknown, @Req() req: FastifyRequest) {
    const tool = CopilotToolName.safeParse(name);
    if (!tool.success) throw new Problem(404, 'NOT_FOUND', 'Unknown tool');
    const auth = String(req.headers['authorization'] ?? '');
    if (!auth.startsWith('Bearer '))
      throw new Problem(401, 'SCOPE_TOKEN_INVALID', 'Scope token required');
    const claims = await this.tokens.verify(auth.slice(7));
    return this.tools.run(tool.data, claims, parse(CopilotToolInput, body ?? {}));
  }
}
