import { generateKeyPairSync, X509Certificate } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { Problem } from '../../../common/problem';
import {
  checkAttestation,
  loadGoogleRoots,
  statusKey,
  type PinnedRoot,
  type StatusList,
} from './attestation';

// Real chains from Google's android/keyattestation test data (see test/fixtures/attestation/README.md).
const FIX = join(__dirname, '../../../../test/fixtures/attestation');
const chain = (f: string) =>
  readFileSync(join(FIX, f), 'utf8').match(
    /-----BEGIN CERTIFICATE-----[\s\S]+?-----END CERTIFICATE-----/g,
  ) ?? [];
const FACTORY = chain('akita_sdk34_TEE_EC_NONE.pem');
const RKP = chain('caiman_sdk36_TEE_EC_RKP.pem');
const CA1 = chain('frankel_sdk37_TEE_EC_2026.pem');
const keyOf = (pem: string) =>
  new X509Certificate(pem).publicKey.export({ type: 'spki', format: 'pem' }).toString();
const leafKey = (c: string[]) => keyOf(c[0] as string);

const roots = loadGoogleRoots();
// Inside the validity of every certificate in the fixtures (the 2026 chain's intermediates: 7–21 Nov 2026).
const NOW = new Date('2026-11-15T00:00:00Z');
const EMPTY: StatusList = {};
/** The problem detail a refused chain gives (the title is generic; the detail says why). */
const refusal = (fn: () => unknown): string => {
  try {
    fn();
  } catch (e) {
    expect(e).toBeInstanceOf(Problem);
    expect((e as Problem).code).toBe('KEY_INVALID');
    return `${(e as Problem).message}: ${(e as Problem).detail}`;
  }
  throw new Error('chain was accepted');
};

describe('pinned Google attestation roots', () => {
  it('holds the two published roots, with the fingerprints checked on load', () => {
    expect(roots.map((r) => r.name)).toEqual([
      'Google RSA root (serialNumber=f92009e853b6b045)',
      'Key Attestation CA1 (P-384)',
    ]);
    expect(roots.map((r) => r.ignoreValidity)).toEqual([true, false]);
  });
});

describe('real device chains', () => {
  it.each([
    [
      'factory-provisioned key (Android 14)',
      FACTORY,
      'Google RSA root (serialNumber=f92009e853b6b045)',
    ],
    [
      'remotely provisioned key (Android 16)',
      RKP,
      'Google RSA root (serialNumber=f92009e853b6b045)',
    ],
    ['2026 chain', CA1, 'Key Attestation CA1 (P-384)'],
  ])('%s ends in a pinned root', (_label, c, rootName) => {
    const r = checkAttestation(leafKey(c), c, roots, EMPTY, NOW);
    expect(r).toMatchObject({ state: 'ROOT_VERIFIED', root: rootName, revocation: 'NOT_LISTED' });
    expect(r.note).toContain('is not checked');
  });

  it('says so when Google’s revocation list could not be read', () => {
    expect(checkAttestation(leafKey(FACTORY), FACTORY, roots, null, NOW)).toMatchObject({
      state: 'ROOT_VERIFIED',
      revocation: 'NOT_CHECKED',
    });
  });

  it('refuses a chain with a revoked or suspended certificate', () => {
    for (const status of ['REVOKED', 'SUSPENDED']) {
      const listed = {
        [statusKey(new X509Certificate(FACTORY[1] as string))]: {
          status,
          reason: 'KEY_COMPROMISE',
        },
      };
      expect(
        refusal(() => checkAttestation(leafKey(FACTORY), FACTORY, roots, listed, NOW)),
      ).toMatch(/revoked/);
    }
  });

  it('keeps trusting chains to the RSA root after their validity, but not chains to the newer root', () => {
    const later = new Date('2049-01-01T00:00:00Z');
    expect(checkAttestation(leafKey(FACTORY), FACTORY, roots, EMPTY, later).state).toBe(
      'ROOT_VERIFIED',
    );
    expect(refusal(() => checkAttestation(leafKey(CA1), CA1, roots, EMPTY, later))).toMatch(
      /expired/,
    );
  });
});

describe('validity of remotely provisioned chains', () => {
  it('refuses the 2026 chain today: its remotely provisioned intermediates lived two weeks', () => {
    const today = new Date('2026-12-13T00:00:00Z');
    expect(refusal(() => checkAttestation(leafKey(CA1), CA1, roots, EMPTY, today))).toMatch(
      /Certificate 1 is outside its validity period/,
    );
  });
});

describe('forged and broken chains', () => {
  it('refuses a chain for a different key', () => {
    const other = generateKeyPairSync('ec', { namedCurve: 'prime256v1' })
      .publicKey.export({ type: 'spki', format: 'pem' })
      .toString();
    expect(refusal(() => checkAttestation(other, FACTORY, roots, EMPTY, NOW))).toMatch(
      /different key/,
    );
  });

  it('refuses a chain whose links do not verify', () => {
    const spliced = [FACTORY[0], ...CA1.slice(1)] as string[];
    expect(refusal(() => checkAttestation(leafKey(FACTORY), spliced, roots, EMPTY, NOW))).toMatch(
      /broken/,
    );
  });

  it('a consistent chain to any other root is UNKNOWN_ROOT, never verified', () => {
    // The real chain without its last certificate: it now ends at an intermediate no pinned root signed.
    const own: PinnedRoot[] = roots.filter((r) => !r.ignoreValidity);
    expect(checkAttestation(leafKey(FACTORY), FACTORY, own, EMPTY, NOW)).toMatchObject({
      state: 'UNKNOWN_ROOT',
      root: null,
    });
  });

  it('no chain is NO_CHAIN', () => {
    expect(checkAttestation(leafKey(FACTORY), [], roots, EMPTY, NOW).state).toBe('NO_CHAIN');
  });

  it('an unreadable certificate is refused', () => {
    expect(
      refusal(() => checkAttestation(leafKey(FACTORY), ['not a cert'], roots, EMPTY, NOW)),
    ).toMatch(/could not be read/);
  });
});
