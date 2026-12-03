import { Injectable, type OnModuleDestroy } from '@nestjs/common';
import { Redis } from 'ioredis';
import { config } from '../common/config';

@Injectable()
export class RedisService extends Redis implements OnModuleDestroy {
  constructor() {
    super(config().REDIS_URL, { maxRetriesPerRequest: 2, lazyConnect: false });
  }
  async onModuleDestroy(): Promise<void> {
    await this.quit();
  }
}
