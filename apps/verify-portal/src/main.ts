import './style.css';
import {
  base64urlDecode,
  checkDossierManifest,
  hashesEqual,
  parseQrToken,
  QrTokenError,
  sha256Hex,
  verifyQrToken,
} from '@lawvault/lv-crypto-ts';
import {
  ApiError,
  fetchDossierVerification,
  fetchKeys,
  fetchVerification,
  type PublicDossierVerification,
  type PublicKey,
  type PublicVerification,
} from './api';

const app = document.getElementById('app') ?? document.body;

type Child = Node | string | null | false | undefined;
/** Tiny element builder: text only goes through textContent, never HTML. */
function h(tag: string, attrs: Record<string, string> = {}, ...children: Child[]): HTMLElement {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v);
  for (const c of children) if (c) el.append(c);
  return el;
}
const show = (...nodes: Child[]) =>
  app.replaceChildren(...nodes.filter((n): n is Node | string => !!n));

function result(kind: 'ok' | 'bad' | 'wait' | 'off', title: string, body: string) {
  return h(
    'section',
    { class: `result ${kind}`, role: kind === 'bad' ? 'alert' : 'status' },
    h('h2', {}, title),
    h('p', {}, body),
  );
}

function home(note?: string) {
  document.title = 'LawVault · Verify a record';
  const input = h('input', {
    type: 'text',
    name: 'token',
    'aria-label': 'Verification link or code',
    placeholder: 'Paste the link under the QR code',
  }) as HTMLInputElement;
  const form = h('form', {}, input, h('button', { type: 'submit' }, 'Check'));
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const raw = input.value.trim();
    const token = raw.includes('/v/') ? raw.slice(raw.lastIndexOf('/v/') + 3) : raw;
    if (token) {
      history.pushState(null, '', `/v/${token}`);
      void route();
    }
  });
  show(
    h('h1', {}, 'Verify a LawVault record'),
    h(
      'p',
      {},
      'Scan the QR code on an evidence label or dossier, or paste its link here. You can then check a copy of the file against the fingerprint registered on the ledger — no account needed.',
    ),
    note ? result('bad', 'That code could not be read', note) : null,
    form,
  );
}

const fmtBytes = (n: number) =>
  n < 1024
    ? `${n} B`
    : n < 1024 ** 2
      ? `${(n / 1024).toFixed(1)} KB`
      : n < 1024 ** 3
        ? `${(n / 1024 ** 2).toFixed(1)} MB`
        : `${(n / 1024 ** 3).toFixed(2)} GB`;
const fmtDate = (iso: string | null) =>
  iso ? new Date(iso).toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' }) : '—';

const LEDGER_TEXT: Record<PublicVerification['ledger']['state'], [string, string]> = {
  CONFIRMED: ['ok', 'Ledger record confirmed'],
  DIFFERS: ['bad', 'Ledger record differs'],
  UNAVAILABLE: ['off', 'Ledger unreachable right now'],
  NOT_REGISTERED: ['wait', 'Not registered on the ledger yet'],
};

async function verifyPage(token: string) {
  document.title = 'LawVault · Checking…';
  show(h('h1', {}, 'Checking the code…'), h('progress', { 'aria-label': 'Checking' }));
  let parsed;
  try {
    parsed = parseQrToken(token);
  } catch (e) {
    return home(
      e instanceof QrTokenError
        ? 'It is not a LawVault verification code, or it was copied incompletely.'
        : String(e),
    );
  }
  if (!navigator.onLine)
    return show(
      result(
        'off',
        'You are offline',
        'Connect to the internet to look up this record. Nothing was checked.',
      ),
    );

  let facts: PublicVerification;
  let keys: PublicKey[];
  try {
    keys = (await fetchKeys()).keys;
    const key = keys.find((k) => k.kid === parsed.payload.k && k.use === 'qr');
    if (!key || !(await verifyQrToken(parsed, base64urlDecode(key.publicKey))))
      return show(
        result(
          'bad',
          'Signature not valid',
          'This code was not signed by LawVault, or it has been altered. Do not rely on it.',
        ),
      );
    if (parsed.payload.t === 'dos') {
      const d = await fetchDossierVerification(token);
      return dossierPage(d, keys);
    }
    facts = await fetchVerification(token);
  } catch (e) {
    if (e instanceof ApiError && e.code === 'TOKEN_INVALID')
      return show(
        result(
          'bad',
          'No matching record',
          'The code is signed, but it no longer refers to a registered record.',
        ),
      );
    if (e instanceof ApiError && e.status === 429)
      return show(result('wait', 'Too many checks', 'Please wait a minute and try again.'));
    return show(
      result(
        'off',
        'Could not reach LawVault',
        'The verification service did not answer. Try again shortly.',
      ),
    );
  }
  if (!hashesEqual(facts.sha256.slice(0, 16), parsed.payload.h))
    return show(
      result(
        'bad',
        'Code and record disagree',
        'The fingerprint in this code does not match the record. Do not rely on it.',
      ),
    );

  document.title = `LawVault · ${facts.code}`;
  const [lk, lt] = LEDGER_TEXT[facts.ledger.state];
  const integrity = facts.lastIntegrityCheck;
  const details = h(
    'section',
    { class: 'card', 'aria-labelledby': 'rec' },
    h('h1', { id: 'rec' }, facts.code),
    h('span', { class: `badge ${lk}` }, lt),
    h(
      'dl',
      {},
      h('dt', {}, 'Type'),
      h('dd', {}, facts.mediaType.toLowerCase()),
      h('dt', {}, 'Size'),
      h('dd', {}, fmtBytes(facts.sizeBytes)),
      h('dt', {}, 'Registered'),
      h('dd', {}, fmtDate(facts.registeredAt)),
      h('dt', {}, 'SHA-256'),
      h('dd', { class: 'mono' }, facts.sha256),
      h('dt', {}, 'Ledger transaction'),
      h('dd', { class: 'mono' }, facts.ledger.txId ?? '—'),
      h('dt', {}, 'Custody events'),
      h('dd', {}, String(facts.custodyEventCount)),
      h('dt', {}, 'Last integrity check'),
      h('dd', {}, integrity ? `${integrity.result} · ${fmtDate(integrity.checkedAt)}` : 'None yet'),
      h('dt', {}, 'Public anchor'),
      h('dd', {}, facts.anchor ?? 'Not anchored yet'),
    ),
    facts.integrity === 'MISMATCH'
      ? result(
          'bad',
          'Stored copies failed a check',
          'LawVault found that its stored copy no longer matches this fingerprint. The registered fingerprint above is still the original.',
        )
      : null,
  );
  show(details, dropZone(facts));
}

function dropZone(facts: PublicVerification) {
  const input = h('input', {
    type: 'file',
    id: 'file',
    'aria-describedby': 'drop-help',
  }) as HTMLInputElement;
  const out = h('div', { 'aria-live': 'polite' });
  const zone = h(
    'label',
    { class: 'drop', for: 'file' },
    input,
    h('strong', {}, 'Check a file against this record'),
    h(
      'p',
      { id: 'drop-help' },
      'Drop the file here or choose it. It is fingerprinted on this device and never uploaded.',
    ),
  );
  const run = async (file: File) => {
    const bar = h('progress', {
      max: String(file.size || 1),
      value: '0',
      'aria-label': 'Fingerprinting',
    }) as HTMLProgressElement;
    out.replaceChildren(h('p', {}, `Fingerprinting ${file.name}…`), bar);
    try {
      const digest = await sha256Hex(file.stream() as ReadableStream<Uint8Array>, {
        onProgress: (n) => (bar.value = n),
      });
      const match = hashesEqual(digest, facts.sha256);
      out.replaceChildren(
        match
          ? result(
              'ok',
              'Match — this file is the registered original',
              `Its SHA-256 equals the fingerprint registered for ${facts.code}${facts.ledger.state === 'CONFIRMED' ? ' and confirmed on the ledger' : ''}.`,
            )
          : result(
              'bad',
              'Mismatch — this file is not the registered original',
              'Even a one-byte change gives a different fingerprint. This copy differs from what was registered.',
            ),
        h(
          'dl',
          {},
          h('dt', {}, 'This file'),
          h('dd', { class: 'mono' }, digest),
          h('dt', {}, 'Registered'),
          h('dd', { class: 'mono' }, facts.sha256),
        ),
      );
    } catch {
      out.replaceChildren(
        result(
          'off',
          'Could not read the file',
          'Your browser could not read that file. Try choosing it again.',
        ),
      );
    }
  };
  input.addEventListener('change', () => input.files?.[0] && void run(input.files[0]));
  zone.addEventListener('dragover', (e) => {
    e.preventDefault();
    zone.classList.add('over');
  });
  zone.addEventListener('dragleave', () => zone.classList.remove('over'));
  zone.addEventListener('drop', (e) => {
    e.preventDefault();
    zone.classList.remove('over');
    const f = e.dataTransfer?.files[0];
    if (f) void run(f);
  });
  return h('section', { class: 'card' }, zone, out);
}

function dossierPage(d: PublicDossierVerification, keys: PublicKey[]) {
  document.title = `LawVault · ${d.code}`;
  const [lk, lt] = LEDGER_TEXT[d.ledger.state];
  const key = keys.find((k) => k.kid === d.keyId && k.use === 'dossier');
  const details = h(
    'section',
    { class: 'card', 'aria-labelledby': 'rec' },
    h('h1', { id: 'rec' }, `Case dossier ${d.code}`),
    h('span', { class: `badge ${lk}` }, lt),
    h(
      'dl',
      {},
      h('dt', {}, 'Generated'),
      h('dd', {}, fmtDate(d.generatedAt)),
      h('dt', {}, 'Evidence items'),
      h('dd', {}, String(d.evidenceCount)),
      h('dt', {}, 'Compliance flags printed in it'),
      h('dd', {}, `${d.blockers} blocker(s), ${d.warnings} warning(s)`),
      h('dt', {}, 'PDF SHA-256'),
      h('dd', { class: 'mono' }, d.pdfSha256),
      h('dt', {}, 'Manifest SHA-256'),
      h('dd', { class: 'mono' }, d.manifestSha256),
      h('dt', {}, 'Manifest signing key'),
      h('dd', { class: 'mono' }, d.keyId),
      h('dt', {}, 'Ledger transaction'),
      h('dd', { class: 'mono' }, d.ledger.txId ?? '—'),
      h('dt', {}, 'Public anchor'),
      h('dd', {}, d.anchor ?? 'Not anchored yet'),
    ),
    h(
      'p',
      {},
      'The PDF also carries a digital signature from a LawVault demo certificate authority, which is not a CCA-licensed one. A matching hash shows the file has not changed since LawVault registered it; it does not show that its content is true, and it does not decide admissibility.',
    ),
  );
  const pdfCheck = fileCard(
    'Check the dossier PDF',
    'Choose the PDF file. It is fingerprinted on this device and never uploaded.',
    'application/pdf',
    async (file, bar) => {
      const digest = await sha256Hex(file.stream() as ReadableStream<Uint8Array>, {
        onProgress: (n) => (bar.value = n),
      });
      const ok = hashesEqual(digest, d.pdfSha256);
      return [
        ok
          ? result(
              'ok',
              'Match — this is the registered PDF',
              `Its SHA-256 equals the hash registered for ${d.code}.`,
            )
          : result(
              'bad',
              'Mismatch — this PDF is not the registered one',
              'This copy differs from what was registered. Do not rely on it.',
            ),
        h('dl', {}, h('dt', {}, 'This file'), h('dd', { class: 'mono' }, digest)),
      ];
    },
  );
  const manifestCheck = fileCard(
    'Check the manifest',
    'Choose dossier-manifest.json. Its canonical hash and signature are checked on this device.',
    'application/json,.json',
    async (file) => {
      if (!key)
        return [
          result(
            'off',
            'Signing key not published',
            'LawVault does not list the key that signed this dossier, so the signature cannot be checked.',
          ),
        ];
      const c = await checkDossierManifest(await file.text(), d, base64urlDecode(key.publicKey));
      if (!c.readable)
        return [
          result(
            'bad',
            'Not a LawVault manifest',
            'The file could not be read as a dossier manifest.',
          ),
        ];
      const all = c.manifestHashMatches && c.signatureValid && c.keyIdMatches && c.pdfHashMatches;
      const line = (ok: boolean, text: string) => h('li', {}, `${ok ? '✓' : '✗'} ${text}`);
      return [
        all
          ? result(
              'ok',
              'Manifest verified',
              `Its hash is the registered one and LawVault's signature is valid. It lists ${c.itemCount ?? 0} item(s) and ${c.warningCount ?? 0} compliance flag(s).`,
            )
          : result(
              'bad',
              'Manifest does not verify',
              'At least one check failed. Do not rely on this manifest.',
            ),
        h(
          'ul',
          { class: 'checks' },
          line(c.manifestHashMatches, 'Canonical SHA-256 equals the registered manifest hash'),
          line(c.signatureValid, 'Ed25519 signature is valid for the published key'),
          line(c.keyIdMatches, 'Signed by the key registered for this dossier'),
          line(c.pdfHashMatches, 'Names the registered PDF hash'),
        ),
      ];
    },
  );
  show(details, pdfCheck, manifestCheck);
}

/** A file picker / drop target whose result is computed locally by `check`. */
function fileCard(
  title: string,
  help: string,
  accept: string,
  check: (file: File, bar: HTMLProgressElement) => Promise<Node[]>,
) {
  const id = `f-${title.replace(/\W+/g, '-').toLowerCase()}`;
  const input = h('input', {
    type: 'file',
    id,
    accept,
    'aria-describedby': `${id}-help`,
  }) as HTMLInputElement;
  const out = h('div', { 'aria-live': 'polite' });
  const zone = h(
    'label',
    { class: 'drop', for: id },
    input,
    h('strong', {}, title),
    h('p', { id: `${id}-help` }, help),
  );
  const run = async (file: File) => {
    const bar = h('progress', {
      max: String(file.size || 1),
      value: '0',
      'aria-label': 'Checking',
    }) as HTMLProgressElement;
    out.replaceChildren(h('p', {}, `Checking ${file.name}…`), bar);
    try {
      out.replaceChildren(...(await check(file, bar)));
    } catch {
      out.replaceChildren(
        result(
          'off',
          'Could not read the file',
          'Your browser could not read that file. Try choosing it again.',
        ),
      );
    }
  };
  input.addEventListener('change', () => input.files?.[0] && void run(input.files[0]));
  zone.addEventListener('dragover', (e) => {
    e.preventDefault();
    zone.classList.add('over');
  });
  zone.addEventListener('dragleave', () => zone.classList.remove('over'));
  zone.addEventListener('drop', (e) => {
    e.preventDefault();
    zone.classList.remove('over');
    const f = e.dataTransfer?.files[0];
    if (f) void run(f);
  });
  return h('section', { class: 'card' }, zone, out);
}

async function route() {
  const m = /^\/v\/([A-Za-z0-9_-]+)\/?$/.exec(location.pathname);
  if (m?.[1]) await verifyPage(m[1]);
  else home();
}

window.addEventListener('popstate', () => void route());
void route();
