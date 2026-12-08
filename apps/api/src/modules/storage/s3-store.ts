import {
  CreateBucketCommand,
  GetObjectCommand,
  GetObjectLockConfigurationCommand,
  HeadObjectCommand,
  HeadBucketCommand,
  PutObjectCommand,
  PutObjectLockConfigurationCommand,
  S3Client,
} from '@aws-sdk/client-s3';
import { Logger } from '@nestjs/common';
import { createReadStream } from 'node:fs';
import type { Readable } from 'node:stream';
import { BlobStore, ObjectMissing, StoreUnavailable } from './ports';

const notFound = (e: unknown) => {
  const x = e as { name?: string; $metadata?: { httpStatusCode?: number } };
  return x.name === 'NoSuchKey' || x.name === 'NotFound' || x.$metadata?.httpStatusCode === 404;
};

export interface S3StoreOptions {
  endpoint: string;
  region: string;
  bucket: string;
  accessKeyId: string;
  secretAccessKey: string;
  lockDays: number;
}

/**
 * Replica store: S3-compatible bucket (MinIO in development) with versioning and object lock in GOVERNANCE mode
 * (spec §10.4). The bucket is created here on first use (ADR-003: no `mc` init container). Object lock can only be
 * enabled at bucket creation, so an existing bucket without it is reported loudly rather than silently used.
 */
export class S3Store extends BlobStore {
  readonly backend = 'S3' as const;
  private readonly log = new Logger('S3Store');
  private readonly s3: S3Client;
  private prepared?: Promise<void>;

  constructor(private readonly o: S3StoreOptions) {
    super();
    this.s3 = new S3Client({
      endpoint: o.endpoint,
      region: o.region,
      forcePathStyle: true,
      credentials: { accessKeyId: o.accessKeyId, secretAccessKey: o.secretAccessKey },
    });
  }

  ready(): Promise<void> {
    this.prepared ??= this.prepare().catch((e: unknown) => {
      this.prepared = undefined;
      throw e instanceof StoreUnavailable ? e : new StoreUnavailable('S3', (e as Error).name);
    });
    return this.prepared;
  }

  private async prepare() {
    const Bucket = this.o.bucket;
    const exists = await this.s3.send(new HeadBucketCommand({ Bucket })).then(
      () => true,
      (e: { $metadata?: { httpStatusCode?: number } }) => {
        if (e.$metadata?.httpStatusCode === 404) return false;
        throw e;
      },
    );
    if (!exists) {
      await this.s3.send(new CreateBucketCommand({ Bucket, ObjectLockEnabledForBucket: true }));
      await this.s3.send(
        new PutObjectLockConfigurationCommand({
          Bucket,
          ObjectLockConfiguration: {
            ObjectLockEnabled: 'Enabled',
            Rule: { DefaultRetention: { Mode: 'GOVERNANCE', Days: this.o.lockDays } },
          },
        }),
      );
      this.log.log(`created replica bucket ${Bucket} (versioning + object lock, GOVERNANCE)`);
      return;
    }
    const lock = await this.s3
      .send(new GetObjectLockConfigurationCommand({ Bucket }))
      .catch(() => null);
    if (lock?.ObjectLockConfiguration?.ObjectLockEnabled !== 'Enabled')
      this.log.error(`replica bucket ${Bucket} exists without object lock (spec §10.4)`);
  }

  async put(file: string, size: number, key: string): Promise<string> {
    await this.ready();
    try {
      await this.s3.send(
        new PutObjectCommand({
          Bucket: this.o.bucket,
          Key: key,
          Body: createReadStream(file),
          ContentLength: size,
          ContentType: 'application/octet-stream',
        }),
      );
    } catch (e) {
      throw new StoreUnavailable('S3', `put failed: ${(e as Error).name}`);
    }
    return key;
  }

  async get(key: string): Promise<AsyncIterable<Uint8Array>> {
    try {
      const r = await this.s3.send(new GetObjectCommand({ Bucket: this.o.bucket, Key: key }));
      if (!r.Body) throw new Error('empty body');
      return r.Body as Readable;
    } catch (e) {
      if (notFound(e)) throw new ObjectMissing('S3');
      throw new StoreUnavailable('S3', `get failed: ${(e as Error).name}`);
    }
  }

  async stat(key: string): Promise<void> {
    try {
      await this.s3.send(new HeadObjectCommand({ Bucket: this.o.bucket, Key: key }));
    } catch (e) {
      if (notFound(e)) throw new ObjectMissing('S3');
      throw new StoreUnavailable('S3', `head failed: ${(e as Error).name}`);
    }
  }
}
