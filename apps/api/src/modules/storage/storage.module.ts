import { Global, Module, type Provider } from '@nestjs/common';
import { config } from '../../common/config';
import { EvidenceVault } from './evidence-vault.service';
import { IpfsClusterStore } from './ipfs-store';
import { MemoryKeyService, MemoryStore } from './memory';
import { KeyService, PRIMARY_STORE, REPLICA_STORE } from './ports';
import { S3Store } from './s3-store';
import { VaultKeyService } from './vault-keys';

function memoryAllowed() {
  if (config().NODE_ENV === 'production')
    throw new Error('STORAGE_MODE=memory is for tests only and is refused in production');
}

const providers: Provider[] = [
  {
    provide: KeyService,
    useFactory: () => {
      const c = config();
      if (c.STORAGE_MODE === 'memory') {
        memoryAllowed();
        return new MemoryKeyService();
      }
      if (!c.VAULT_TOKEN) throw new Error('VAULT_TOKEN is required (STORAGE_MODE=live)');
      return new VaultKeyService(c.VAULT_ADDR, c.VAULT_TOKEN, c.VAULT_TRANSIT_MOUNT);
    },
  },
  {
    provide: PRIMARY_STORE,
    useFactory: () => {
      const c = config();
      if (c.STORAGE_MODE === 'memory') return new MemoryStore('IPFS');
      return new IpfsClusterStore(
        c.IPFS_CLUSTER_URL,
        c.IPFS_API_URLS.split(',')
          .map((u) => u.trim())
          .filter(Boolean),
        c.IPFS_REPLICATION,
      );
    },
  },
  {
    provide: REPLICA_STORE,
    useFactory: () => {
      const c = config();
      if (c.STORAGE_MODE === 'memory') return new MemoryStore('S3');
      if (!c.S3_KEY || !c.S3_SECRET)
        throw new Error('S3_KEY/S3_SECRET are required (STORAGE_MODE=live)');
      return new S3Store({
        endpoint: c.S3_ENDPOINT,
        region: c.S3_REGION,
        bucket: c.S3_BUCKET,
        accessKeyId: c.S3_KEY,
        secretAccessKey: c.S3_SECRET,
        lockDays: c.S3_LOCK_DAYS,
      });
    },
  },
  EvidenceVault,
];

@Global()
@Module({ providers, exports: [KeyService, PRIMARY_STORE, REPLICA_STORE, EvidenceVault] })
export class StorageModule {}
