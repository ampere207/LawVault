import { Injectable } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { Problem } from './problem';
import { RedisService } from '../infra/redis.service';

const TTL = 24 * 3600;

/**
 * Idempotency-Key for create POSTs (spec §11.1): the first response is stored for 24 h per (user, operation, key)
 * and replayed for retries, so a retried request never creates a duplicate.
 */
@Injectable()
export class IdempotencyService {
  constructor(private readonly redis: RedisService) {}

  async run<T>(
    req: FastifyRequest,
    userId: string,
    operation: string,
    fn: () => Promise<T>,
  ): Promise<T> {
    const key = req.headers['idempotency-key'];
    if (typeof key !== 'string' || !/^[A-Za-z0-9_-]{8,128}$/.test(key))
      throw new Problem(
        400,
        'IDEMPOTENCY_KEY_REQUIRED',
        'Idempotency-Key header required',
        'Send a unique key (8–128 chars) per create request.',
      );
    const redisKey = `lv:idem:${userId}:${operation}:${key}`;
    const lock = await this.redis.set(`${redisKey}:lock`, '1', 'EX', 30, 'NX');
    const stored = await this.redis.get(redisKey);
    if (stored) return JSON.parse(stored) as T;
    if (lock !== 'OK')
      throw new Problem(409, 'REQUEST_IN_PROGRESS', 'The same request is already being processed');
    try {
      const result = await fn();
      await this.redis.set(redisKey, JSON.stringify(result), 'EX', TTL);
      return result;
    } finally {
      await this.redis.del(`${redisKey}:lock`);
    }
  }
}
