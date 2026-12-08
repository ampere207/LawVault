import { Global, Logger, Module } from '@nestjs/common';
import { config } from '../../common/config';
import { AnchorController } from './anchor.controller';
import { AnchorService } from './anchor.service';
import {
  ANCHOR_FALLBACK,
  AnchorPort,
  NoopAnchor,
  OpenTimestampsAnchor,
  PolygonAnchor,
} from './ports';

/** Public anchoring (P3.6, spec §9.8). Global so verification and dossiers can show anchor proofs. */
@Global()
@Module({
  controllers: [AnchorController],
  providers: [
    {
      provide: AnchorPort,
      useFactory: (): AnchorPort => {
        const c = config();
        const log = new Logger('AnchorModule');
        if (c.ANCHOR_MODE === 'amoy') {
          if (c.AMOY_RPC_URL && c.ANCHOR_PRIVATE_KEY && c.ANCHOR_CONTRACT)
            return new PolygonAnchor(
              c.AMOY_RPC_URL,
              c.ANCHOR_PRIVATE_KEY,
              c.ANCHOR_CONTRACT,
              c.ANCHOR_CONFIRMATIONS,
            );
          if (c.NODE_ENV === 'production')
            throw new Error(
              'ANCHOR_MODE=amoy needs AMOY_RPC_URL, ANCHOR_PRIVATE_KEY and ANCHOR_CONTRACT',
            );
          log.warn(
            'ANCHOR_MODE=amoy but the contract or key is not set (make anchor-deploy): roots are not published',
          );
          return new NoopAnchor();
        }
        if (c.ANCHOR_MODE === 'ots') return new OpenTimestampsAnchor(c.OTS_CALENDAR_URL);
        return new NoopAnchor();
      },
    },
    {
      provide: ANCHOR_FALLBACK,
      useFactory: (): AnchorPort | null => {
        const c = config();
        return c.ANCHOR_FALLBACK === 'ots' && c.ANCHOR_MODE !== 'ots'
          ? new OpenTimestampsAnchor(c.OTS_CALENDAR_URL)
          : null;
      },
    },
    AnchorService,
  ],
  exports: [AnchorService],
})
export class AnchorModule {}
