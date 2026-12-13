/**
 * Orphaned-storage classification (open work plan step 8). Pure: the report script gathers the inputs and this
 * decides what each stored object is. Nothing here, or in the script, deletes anything.
 *
 * An object is referenced when any StorageObject row (originals, derivatives, and quarantined copies kept after a
 * recovery) or any dossier's storage record names its locator. Unreferenced objects younger than the minimum age
 * may belong to an upload that is still being sealed, so they are reported as too new, never as orphans.
 */
import type { BackendName } from './ports';

export interface StoredItem {
  backend: BackendName;
  locator: string;
  /** S3 object version; absent for IPFS pins. */
  versionId?: string;
  /** Pin time (IPFS) or version write time (S3). */
  at: Date;
  size?: number;
  /** S3 object-lock retention end, if any. */
  retainUntil?: Date | null;
  legalHold?: boolean;
}

export type OrphanStatus = 'REFERENCED' | 'TOO_NEW' | 'ORPHAN';

export interface Classified extends StoredItem {
  status: OrphanStatus;
  ageDays: number;
  /** For an ORPHAN: whether a later deletion run could remove it now without bypassing a lock. */
  deletableNow: boolean;
  /** Why it is not deletable now, in words (lock, legal hold). */
  heldBy: string | null;
  /** S3 replica keys carry the plaintext SHA-256: is that file registered as evidence under another copy? */
  sameFileRegistered: boolean | null;
}

const DAY = 86_400_000;
const REPLICA_KEY = /^sha256\/([0-9a-f]{64})\/[^/]+\.lvenc$/;

export function referencedLocators(
  storageObjects: Array<{ backend: string; locator: string }>,
  dossierStorage: unknown[],
): Set<string> {
  const refs = new Set<string>();
  for (const s of storageObjects) refs.add(`${s.backend}:${s.locator}`);
  for (const d of dossierStorage) {
    const objects = (d as { objects?: unknown } | null)?.objects;
    if (!Array.isArray(objects)) continue;
    for (const o of objects as Array<{ backend?: unknown; locator?: unknown }>)
      if (typeof o.backend === 'string' && typeof o.locator === 'string')
        refs.add(`${o.backend}:${o.locator}`);
  }
  return refs;
}

export function classify(
  items: StoredItem[],
  refs: Set<string>,
  registeredSha256: Set<string>,
  now: Date,
  minAgeDays: number,
): Classified[] {
  return items.map((it) => {
    const ageDays = Math.max(0, (now.getTime() - it.at.getTime()) / DAY);
    const referenced = refs.has(`${it.backend}:${it.locator}`);
    const status: OrphanStatus = referenced
      ? 'REFERENCED'
      : ageDays < minAgeDays
        ? 'TOO_NEW'
        : 'ORPHAN';
    const locked = it.retainUntil && it.retainUntil.getTime() > now.getTime();
    const heldBy = it.legalHold
      ? 'legal hold'
      : locked
        ? `object lock until ${it.retainUntil?.toISOString()}`
        : null;
    const sha = it.backend === 'S3' ? REPLICA_KEY.exec(it.locator)?.[1] : undefined;
    return {
      ...it,
      status,
      ageDays: Math.round(ageDays * 10) / 10,
      deletableNow: status === 'ORPHAN' && heldBy === null,
      heldBy,
      sameFileRegistered: sha ? registeredSha256.has(sha) : null,
    };
  });
}
