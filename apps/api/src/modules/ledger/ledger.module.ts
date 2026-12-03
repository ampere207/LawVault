import { Global, Module } from '@nestjs/common';
import { config } from '../../common/config';
import { FabricLedger } from './fabric-ledger';
import { LedgerStatusController } from './ledger-status.controller';
import { LedgerService } from './ledger.service';
import { MockLedger } from './mock-ledger';
import { LedgerPort } from './ports';

@Global()
@Module({
  controllers: [LedgerStatusController],
  providers: [
    {
      provide: LedgerPort,
      useFactory: () => {
        const c = config();
        if (c.LEDGER_MODE === 'mock') {
          if (c.NODE_ENV === 'production')
            throw new Error('LEDGER_MODE=mock is refused in production');
          return new MockLedger();
        }
        return new FabricLedger({
          cryptoDir: c.FABRIC_CRYPTO_DIR,
          channel: c.FABRIC_CHANNEL,
          chaincode: c.FABRIC_CHAINCODE,
          peers: {
            POLICE: c.FABRIC_PEER_POLICE,
            FSL: c.FABRIC_PEER_FSL,
            COURT: c.FABRIC_PEER_COURT,
          },
        });
      },
    },
    LedgerService,
  ],
  exports: [LedgerPort, LedgerService],
})
export class LedgerModule {}
