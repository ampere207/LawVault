/**
 * Storage ports (spec §10.3, §10.4). Services depend on these abstract classes; the storage module binds either the
 * live adapters (Vault Transit, IPFS Cluster, S3/MinIO) or the in-memory fakes used by tests.
 */

/** A fresh data-encryption key. `dek` is plaintext: callers must zeroise it (`dek.fill(0)`) after use. */
export interface DataKey {
  dek: Buffer;
  /** Vault Transit ciphertext of the DEK ("vault:vN:…"). */
  wrapped: string;
  /** `transit/keys/case-<caseId>`. */
  kekId: string;
  kekVersion: number;
}

export abstract class KeyService {
  /** Creates the case KEK if needed and returns a new wrapped DEK plus its plaintext for immediate use. */
  abstract newDataKey(caseId: string): Promise<DataKey>;
  /** Unwraps a DEK. Callers decide key release (policy) and audit it before calling. */
  abstract unwrap(caseId: string, wrapped: string): Promise<Buffer>;
}

export type BackendName = 'IPFS' | 'S3';

/** The object could not be reached (network, timeout, missing). Distinct from tampering, which LVENC1 reports. */
export class StoreUnavailable extends Error {
  constructor(
    readonly backend: BackendName,
    detail: string,
  ) {
    super(`${backend} unavailable: ${detail}`);
    this.name = 'StoreUnavailable';
  }
}

/**
 * The backend answered, and the object is not there (spec §17: MISSING, distinct from an outage). A subclass of
 * StoreUnavailable so content reads treat it as "not available", never as an integrity failure.
 */
export class ObjectMissing extends StoreUnavailable {
  constructor(backend: BackendName, detail = 'object not found') {
    super(backend, detail);
    this.name = 'ObjectMissing';
  }
}

export abstract class BlobStore {
  abstract readonly backend: BackendName;
  /** Prepares the backend (bucket, object lock). Safe to call repeatedly. */
  abstract ready(): Promise<void>;
  /** Stores a ciphertext file; `key` is a suggested object key (S3 uses it, IPFS returns the CID). */
  abstract put(file: string, size: number, key: string): Promise<string>;
  /** Opens a stored object for reading; throws {@link StoreUnavailable} if it cannot be reached. */
  abstract get(locator: string): Promise<AsyncIterable<Uint8Array>>;
  /**
   * Cheap presence probe without reading the content: resolves when the object is there, throws
   * {@link ObjectMissing} when the backend answered without it, {@link StoreUnavailable} when it did not answer.
   */
  abstract stat(locator: string): Promise<void>;
}

export const PRIMARY_STORE = Symbol('PRIMARY_STORE');
export const REPLICA_STORE = Symbol('REPLICA_STORE');

export const kekIdFor = (caseId: string) => `transit/keys/case-${caseId}`;
