import { Controller, Get, Logger } from '@nestjs/common';
import { config } from '../../common/config';
import { PrismaService } from '../../infra/prisma.service';
import { LedgerPort, LedgerRuleError } from './ports';

const PROBE_ID = '00000000-0000-4000-8000-000000000000';
const CACHE_MS = 10_000;
const TIMEOUT_MS = 4_000;

/** Ledger connection indicator for the top bar (spec §19.4). A chaincode answer, even "not found", means reachable. */
@Controller('ledger')
export class LedgerStatusController {
  private readonly log = new Logger(LedgerStatusController.name);
  private cached: { at: number; state: 'CONNECTED' | 'UNAVAILABLE' } | null = null;

  constructor(
    private readonly ledger: LedgerPort,
    private readonly db: PrismaService,
  ) {}

  private async probe(): Promise<'CONNECTED' | 'UNAVAILABLE'> {
    if (this.cached && Date.now() - this.cached.at < CACHE_MS) return this.cached.state;
    let state: 'CONNECTED' | 'UNAVAILABLE';
    try {
      await Promise.race([
        this.ledger.evaluate('POLICE', 'GetEvidence', PROBE_ID),
        new Promise((_, reject) => setTimeout(() => reject(new Error('timeout')), TIMEOUT_MS)),
      ]);
      state = 'CONNECTED';
    } catch (e) {
      state = e instanceof LedgerRuleError ? 'CONNECTED' : 'UNAVAILABLE';
      if (state === 'UNAVAILABLE') this.log.warn(`ledger probe failed (${(e as Error).name})`);
    }
    this.cached = { at: Date.now(), state };
    return state;
  }

  @Get('status')
  async status() {
    const c = config();
    const [state, pending, failed] = await Promise.all([
      this.probe(),
      this.db.ledgerOutbox.count({ where: { state: 'PENDING' } }),
      this.db.ledgerOutbox.count({ where: { state: 'FAILED' } }),
    ]);
    return {
      mode: c.LEDGER_MODE,
      state,
      channel: c.FABRIC_CHANNEL,
      checkedAt: new Date(this.cached?.at ?? Date.now()).toISOString(),
      pendingSubmissions: pending,
      failedSubmissions: failed,
    };
  }
}
