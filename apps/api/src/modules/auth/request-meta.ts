import type { FastifyRequest } from 'fastify';

export const reqMeta = (req: FastifyRequest) => ({
  ip: req.ip,
  userAgent: typeof req.headers['user-agent'] === 'string' ? req.headers['user-agent'] : null,
  requestId: String(req.id),
});
