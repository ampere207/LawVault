import { Controller, Get } from '@nestjs/common';
import { HealthCheck, HealthCheckService, type HealthCheckResult } from '@nestjs/terminus';
import { Public } from '../auth/decorators';

@Controller('health')
export class HealthController {
  constructor(private readonly health: HealthCheckService) {}

  /** Liveness only in P1.0. DB/Redis/Vault/IPFS/ledger indicators are added with their modules. */
  @Public()
  @Get()
  @HealthCheck()
  check(): Promise<HealthCheckResult> {
    return this.health.check([
      async () => ({ api: { status: 'up', version: process.env.npm_package_version ?? '0.1.0' } }),
    ]);
  }
}
