import { Global, Logger, Module } from '@nestjs/common';
import { config } from '../../common/config';
import { EvidenceModule } from '../evidence/evidence.module';
import { LegalModule } from '../legal/legal.module';
import { VerificationModule } from '../verification/verification.module';
import { DossierController } from './dossier.controller';
import { DossierService } from './dossier.service';
import {
  DocRenderer,
  DossierSigner,
  HttpDocRenderer,
  LocalDossierSigner,
  TextDocRenderer,
  VaultDossierSigner,
} from './ports';

/** Renderer and manifest key, global so /public/keys can publish the dossier key. */
@Global()
@Module({
  providers: [
    {
      provide: DocRenderer,
      useFactory: () => {
        const c = config();
        if (c.AI_SERVICE_URL && c.AI_SERVICE_TOKEN)
          return new HttpDocRenderer(c.AI_SERVICE_URL, c.AI_SERVICE_TOKEN);
        if (c.NODE_ENV === 'production')
          throw new Error('AI_SERVICE_URL/AI_SERVICE_TOKEN are required to render dossiers');
        new Logger('DossierModule').warn('no AI service: dossiers use the text test renderer');
        return new TextDocRenderer();
      },
    },
    {
      provide: DossierSigner,
      useFactory: () => {
        const c = config();
        if (c.STORAGE_MODE === 'memory') {
          if (c.NODE_ENV === 'production') throw new Error('memory signer refused in production');
          return new LocalDossierSigner();
        }
        if (!c.VAULT_TOKEN) throw new Error('VAULT_TOKEN is required (STORAGE_MODE=live)');
        return new VaultDossierSigner(c.VAULT_ADDR, c.VAULT_TOKEN, c.VAULT_TRANSIT_MOUNT);
      },
    },
  ],
  exports: [DocRenderer, DossierSigner],
})
export class DossierPortsModule {}

/** Case dossier generation, downloads and public dossier verification (P3.5). */
@Module({
  imports: [DossierPortsModule, EvidenceModule, LegalModule, VerificationModule],
  controllers: [DossierController],
  providers: [DossierService],
})
export class DossierModule {}
