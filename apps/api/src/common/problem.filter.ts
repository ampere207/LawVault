import {
  type ArgumentsHost,
  Catch,
  type ExceptionFilter,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { Problem } from './problem';

/** RFC 9457 Problem Details with a stable `code` (spec §11.1). */
export interface ProblemBody {
  type: string;
  title: string;
  status: number;
  detail?: string;
  instance?: string;
  code: string;
  requestId?: string;
}

const CODE_BY_STATUS: Record<number, string> = {
  400: 'BAD_REQUEST',
  401: 'UNAUTHENTICATED',
  403: 'FORBIDDEN',
  404: 'NOT_FOUND',
  409: 'CONFLICT',
  422: 'UNPROCESSABLE',
  429: 'RATE_LIMITED',
};

@Catch()
export class ProblemFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const req = ctx.getRequest<FastifyRequest>();
    const reply = ctx.getResponse<FastifyReply>();
    // Fastify plugin errors (rate limit, body too large, bad JSON) carry their own 4xx statusCode.
    const fastifyStatus = (exception as { statusCode?: unknown } | null)?.statusCode;
    const status =
      exception instanceof HttpException
        ? exception.getStatus()
        : typeof fastifyStatus === 'number' && fastifyStatus >= 400 && fastifyStatus < 500
          ? fastifyStatus
          : HttpStatus.INTERNAL_SERVER_ERROR;
    const body: ProblemBody & Record<string, unknown> = {
      type: 'about:blank',
      title: exception instanceof HttpException ? exception.message : 'Internal Server Error',
      status,
      instance: req.url,
      code: CODE_BY_STATUS[status] ?? (status >= 500 ? 'INTERNAL' : 'ERROR'),
      requestId: String(req.id),
    };
    if (exception instanceof Problem) {
      body.code = exception.code;
      if (exception.detail) body.detail = exception.detail;
      Object.assign(body, exception.extra ?? {});
    } else if (status === 429) {
      body.code = 'RATE_LIMITED';
    }
    // Never echo internal error details to clients.
    void reply.status(status).header('content-type', 'application/problem+json').send(body);
  }
}
