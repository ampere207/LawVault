// Insider-threat features (spec §13.7) from audit metadata, with fixed timestamps. The live audit log is
// server-timestamped and append-only, so the spec's "02:00 bulk viewing" scenario is exercised here.
import { describe, expect, it } from 'vitest';
import {
  type AuditRow,
  denyBursts,
  extract,
  istDay,
  type Lookups,
  maxInWindow,
  offHours,
} from './insider-features';

const U = 'user-insider';
const N = 'user-normal';
const ist = (s: string) => new Date(`${s}+05:30`);

const row = (over: Partial<AuditRow> & { at: Date }): AuditRow => ({
  actorUserId: U,
  actorOrg: 'POLICE',
  action: 'evidence.viewMeta',
  result: 'ALLOW',
  reason: null,
  resourceType: 'Evidence',
  resourceId: null,
  caseId: null,
  ip: '10.0.0.5',
  userAgent: 'browser',
  ...over,
});

const lookups = (over: Partial<Lookups> = {}): Lookups => ({
  evidenceSensitivity: new Map(),
  caseOrg: new Map(),
  knownDevices: new Map(),
  ...over,
});

describe('IST day and hours', () => {
  it('uses UTC+05:30 for the day boundary', () => {
    expect(istDay(new Date('2026-12-11T18:29:59Z'))).toBe('2026-12-11');
    expect(istDay(new Date('2026-12-11T18:30:00Z'))).toBe('2026-12-12');
  });
  it('off hours are 22:00 to 06:00 IST', () => {
    expect(offHours(ist('2026-12-12T02:00:00'))).toBe(true);
    expect(offHours(ist('2026-12-12T22:00:00'))).toBe(true);
    expect(offHours(ist('2026-12-12T05:59:59'))).toBe(true);
    expect(offHours(ist('2026-12-12T06:00:00'))).toBe(false);
    expect(offHours(ist('2026-12-12T21:59:59'))).toBe(false);
  });
});

describe('maxInWindow', () => {
  it('counts the busiest 10 minutes', () => {
    const t = (m: number) => m * 60_000;
    expect(maxInWindow([])).toBe(0);
    expect(maxInWindow([t(0), t(1), t(2), t(30), t(31)])).toBe(3);
    expect(maxInWindow([t(0), t(9.99), t(10)])).toBe(2);
  });
});

describe('extract', () => {
  it('turns 02:00 bulk viewing of unrelated sealed items into the expected features', () => {
    const rows: AuditRow[] = [];
    for (let i = 0; i < 30; i++) {
      const at = new Date(ist('2026-12-12T02:00:00').getTime() + i * 15_000);
      rows.push(row({ at, resourceId: `ev-${i}`, caseId: `case-${i % 10}` }));
      rows.push(
        row({ at, action: 'KEY_RELEASE', resourceId: `ev-${i}`, caseId: `case-${i % 10}` }),
      );
    }
    for (let i = 0; i < 6; i++)
      rows.push(
        row({
          at: new Date(ist('2026-12-12T02:20:00').getTime() + i * 10_000),
          action: 'evidence.viewContent',
          result: 'DENY',
          reason: 'SEALED_NEEDS_APPROVAL',
          resourceId: `sealed-${i}`,
          caseId: 'case-x',
          ip: '203.0.113.9',
          userAgent: 'curl',
        }),
      );
    rows.push(
      row({ at: ist('2026-12-12T11:00:00'), actorUserId: N, resourceId: 'ev-n', caseId: 'case-n' }),
    );
    const sealed = new Map(
      Array.from({ length: 30 }, (_, i) => [`ev-${i}`, i < 8 ? 'SEALED' : 'NORMAL']),
    );
    const out = extract(
      rows,
      lookups({
        evidenceSensitivity: sealed,
        caseOrg: new Map([['case-x', 'FSL']]),
        knownDevices: new Map([[U, new Set(['10.0.0.5|browser'])]]),
      }),
    );
    expect(out.map((d) => d.userId)).toEqual([U, N]);
    const f = out.find((d) => d.userId === U)?.features;
    expect(f).toEqual({
      views: 30,
      content_reads: 30,
      downloads: 0,
      distinct_cases: 11,
      cross_org: 6,
      denies: 6,
      off_hours_ratio: 1,
      // 8 sealed items × (view + key release) + 6 denied sealed requests
      sensitive: 22,
      // 60 events in 02:00–02:07; the denied requests come at 02:20.
      burst: 60,
      new_device: 1,
    });
    const n = out.find((d) => d.userId === N)?.features;
    expect(n?.off_hours_ratio).toBe(0);
    expect(n?.new_device).toBe(0);
  });

  it('skips system rows and alert handling, and splits users by IST day', () => {
    const out = extract(
      [
        row({ at: ist('2026-12-12T10:00:00'), actorUserId: null }),
        row({ at: ist('2026-12-12T10:00:00'), action: 'alert.ack', resourceType: 'Alert' }),
        row({ at: ist('2026-12-11T23:59:00') }),
        row({ at: ist('2026-12-12T00:01:00') }),
      ],
      lookups(),
    );
    expect(out.map((d) => `${d.userId}@${d.day}:${d.events}`)).toEqual([
      `${U}@2026-12-11:1`,
      `${U}@2026-12-12:1`,
    ]);
  });

  it('does not call a first-ever day "new device"', () => {
    const [d] = extract([row({ at: ist('2026-12-12T10:00:00') })], lookups());
    expect(d?.features.new_device).toBe(0);
  });
});

describe('denyBursts (spec §11.7: ≥ 5 DENY in 10 min)', () => {
  const at = (m: number) => new Date(ist('2026-12-12T10:00:00').getTime() + m * 60_000);
  it('fires at 5 within 10 minutes and reports the whole burst', () => {
    const rows = [0, 1, 2, 3, 4, 5].map((m) => ({ actorUserId: U, result: 'DENY', at: at(m) }));
    expect(denyBursts(rows)).toEqual([{ userId: U, start: at(0), count: 6 }]);
  });
  it('does not fire for 4, or for 5 spread over more than 10 minutes, or for ALLOW', () => {
    expect(
      denyBursts([0, 1, 2, 3].map((m) => ({ actorUserId: U, result: 'DENY', at: at(m) }))),
    ).toEqual([]);
    expect(
      denyBursts([0, 3, 6, 9, 12].map((m) => ({ actorUserId: U, result: 'DENY', at: at(m) }))),
    ).toEqual([]);
    expect(
      denyBursts([0, 1, 2, 3, 4].map((m) => ({ actorUserId: U, result: 'ALLOW', at: at(m) }))),
    ).toEqual([]);
  });
});
