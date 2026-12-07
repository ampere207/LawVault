import { describe, expect, it } from 'vitest';
import { complianceRules, evaluate, type CaseSnapshot, type SnapEvidence } from './engine';

const NOW = new Date('2026-12-08T12:00:00Z');
const H = 3600_000;
const item = (id: string, over: Partial<SnapEvidence> = {}): SnapEvidence => ({
  id,
  code: `LV-EV-${id}`,
  title: id,
  kind: 'ORIGINAL',
  mediaType: 'IMAGE',
  sensitivity: 'NORMAL',
  sha256: id.padEnd(64, '0'),
  parentId: null,
  deviceId: 'dev-1',
  currentHolderOrg: 'POLICE',
  currentHolderUserId: 'u1',
  pendingSeq: null,
  capturedAt: NOW,
  capturedAtSource: 'TSA',
  hasLocation: true,
  hasTsa: true,
  createdAt: new Date(NOW.getTime() - 10 * H),
  ...over,
});
const snap = (over: Partial<CaseSnapshot> = {}): CaseSnapshot => ({
  now: NOW,
  evidence: [],
  custody: [],
  checks: [],
  certificates: [],
  tasks: [],
  approvals: [],
  derivatives: [],
  ...over,
});
const run = (s: CaseSnapshot, id: string) => {
  const r = evaluate(complianceRules(), s).find((x) => x.rule.id === id);
  if (!r) throw new Error(`no rule ${id}`);
  return r;
};

describe('compliance rule set', () => {
  it('loads, every rule unverified by counsel, statutory ones cite a section', () => {
    const rules = complianceRules();
    expect(rules.ruleSet).toMatch(/^compliance-/);
    expect(rules.rules.map((r) => r.id)).toEqual([
      'R-BSA63-A',
      'R-BSA63-B',
      'R-BNSS105',
      'R-BNSS176',
      'R-CUST-GAP',
      'R-CUST-ACK',
      'R-INT-RECENT',
      'R-INT-FAIL',
      'R-TS-TRUST',
      'R-APPROVAL',
      'R-DERIV-PROV',
      'R-META-MISSING',
    ]);
    expect(rules.rules.every((r) => !r.verifiedByCounsel)).toBe(true);
    for (const id of ['R-BSA63-A', 'R-BSA63-B', 'R-BNSS105', 'R-BNSS176'])
      expect(rules.rules.find((r) => r.id === id)?.legalRef).toBeDefined();
  });

  it('R-BNSS105: a completed search/seizure task with no video is flagged; linking a video clears it', () => {
    const photo = item('a');
    const video = item('b', { mediaType: 'VIDEO' });
    const task = {
      id: 't1',
      title: 'Search of the godown',
      kind: 'SEARCH_SEIZURE' as const,
      status: 'DONE' as const,
      evidenceIds: ['a'],
    };
    const flagged = run(snap({ evidence: [photo, video], tasks: [task] }), 'R-BNSS105');
    expect(flagged.status).toBe('FLAG');
    expect(flagged.rule.severity).toBe('WARN');
    expect(flagged.findings).toEqual([
      expect.objectContaining({ taskIds: ['t1'], evidenceIds: ['a'] }),
    ]);
    const ok = run(
      snap({ evidence: [photo, video], tasks: [{ ...task, evidenceIds: ['a', 'b'] }] }),
      'R-BNSS105',
    );
    expect(ok.status).toBe('PASS');
    // General and still-open tasks are not checked.
    expect(
      run(
        snap({
          tasks: [
            { ...task, kind: 'GENERAL' },
            { ...task, id: 't2', status: 'OPEN' },
          ],
        }),
        'R-BNSS105',
      ).status,
    ).toBe('PASS');
  });

  it('R-BNSS176 is never decided by the system', () => {
    expect(run(snap(), 'R-BNSS176').status).toBe('NOT_EVALUATED');
  });

  it('R-BSA63-A/B need final certificates; Part B only for items that reached FSL', () => {
    const a = item('a');
    const custody = [
      {
        evidenceId: 'a',
        seq: 2,
        type: 'TRANSFER_INITIATED',
        actorRole: 'INVESTIGATOR',
        fromOrg: 'POLICE',
        toOrg: 'FSL',
        refSeq: null,
        occurredAt: NOW,
      },
      {
        evidenceId: 'a',
        seq: 3,
        type: 'TRANSFER_ACCEPTED',
        actorRole: 'FORENSIC_ANALYST',
        fromOrg: 'POLICE',
        toOrg: 'FSL',
        refSeq: 2,
        occurredAt: NOW,
      },
    ];
    const draft = snap({
      evidence: [a],
      custody,
      certificates: [{ evidenceId: 'a', part: 'A', status: 'DRAFT' }],
    });
    expect(run(draft, 'R-BSA63-A').status).toBe('FLAG');
    expect(run(draft, 'R-BSA63-B').status).toBe('FLAG');
    const done = snap({
      evidence: [a],
      custody,
      certificates: [
        { evidenceId: 'a', part: 'A', status: 'FINAL' },
        { evidenceId: 'a', part: 'B', status: 'FINAL' },
      ],
    });
    expect(run(done, 'R-BSA63-A').status).toBe('PASS');
    expect(run(done, 'R-BSA63-B').status).toBe('PASS');
    expect(run(snap({ evidence: [a] }), 'R-BSA63-B').status).toBe('PASS');
  });

  it('custody: a transfer pending beyond 48 h is a gap and is unacknowledged', () => {
    const a = item('a', { pendingSeq: 2 });
    const s = snap({
      evidence: [a],
      custody: [
        {
          evidenceId: 'a',
          seq: 2,
          type: 'TRANSFER_INITIATED',
          actorRole: 'INVESTIGATOR',
          fromOrg: 'POLICE',
          toOrg: 'FSL',
          refSeq: null,
          occurredAt: new Date(NOW.getTime() - 50 * H),
        },
      ],
    });
    expect(run(s, 'R-CUST-GAP').findings[0]?.detail).toMatch(/pending for 50 h/);
    expect(run(s, 'R-CUST-ACK').status).toBe('FLAG');
    const recent = snap({ ...s, now: new Date(NOW.getTime() - 10 * H) });
    expect(run(recent, 'R-CUST-GAP').status).toBe('PASS');
  });

  it('integrity: a FAIL is a blocker even after a later PASS; stale or missing checks warn', () => {
    const s = snap({
      evidence: [item('a'), item('b')],
      checks: [
        { evidenceId: 'a', result: 'FAIL', checkedAt: new Date(NOW.getTime() - 5 * H) },
        { evidenceId: 'a', result: 'PASS', checkedAt: new Date(NOW.getTime() - 1 * H) },
      ],
    });
    const fail = run(s, 'R-INT-FAIL');
    expect(fail.rule.severity).toBe('BLOCKER');
    expect(fail.findings.map((f) => f.evidenceIds)).toEqual([['a']]);
    expect(run(s, 'R-INT-RECENT').findings.map((f) => f.detail)).toEqual([
      'LV-EV-b: never checked',
    ]);
  });

  it('device-only times without a TSA token, and missing metadata, are listed', () => {
    const s = snap({
      evidence: [
        item('a', { capturedAtSource: 'DEVICE', hasTsa: false }),
        item('b', { capturedAt: null, capturedAtSource: null, hasLocation: false, deviceId: null }),
      ],
    });
    expect(run(s, 'R-TS-TRUST').findings.map((f) => f.evidenceIds)).toEqual([['a']]);
    expect(run(s, 'R-META-MISSING').findings[0]?.detail).toBe(
      'LV-EV-b: missing capture time, location, device',
    );
  });

  it('R-APPROVAL: a sealed item leaving police custody needs the executed approval for that transfer', () => {
    const a = item('a', { sensitivity: 'SEALED' });
    const custody = [
      {
        evidenceId: 'a',
        seq: 4,
        type: 'TRANSFER_INITIATED',
        actorRole: 'INVESTIGATOR',
        fromOrg: 'POLICE',
        toOrg: 'FSL',
        refSeq: null,
        occurredAt: NOW,
      },
    ];
    expect(run(snap({ evidence: [a], custody }), 'R-APPROVAL').status).toBe('FLAG');
    const approved = snap({
      evidence: [a],
      custody,
      approvals: [{ evidenceId: 'a', kind: 'TRANSFER', status: 'EXECUTED', executedSeq: 4 }],
    });
    expect(run(approved, 'R-APPROVAL').status).toBe('PASS');
  });

  it('R-DERIV-PROV: a derivative needs its link, run and matching hashes', () => {
    const parent = item('p');
    const d = item('d', { kind: 'DERIVATIVE', parentId: 'p' });
    expect(run(snap({ evidence: [parent, d] }), 'R-DERIV-PROV').findings[0]?.detail).toMatch(
      /derivation link/,
    );
    const full = snap({
      evidence: [parent, d],
      derivatives: [
        {
          evidenceId: 'd',
          parentId: 'p',
          run: {
            toolVersion: '1.0',
            configSha256: 'c'.repeat(64),
            inputSha256: [parent.sha256],
            outputSha256: [d.sha256],
          },
        },
      ],
    });
    expect(run(full, 'R-DERIV-PROV').status).toBe('PASS');
  });
});
