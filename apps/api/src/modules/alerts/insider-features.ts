/**
 * Insider-threat features (spec §13.7): one row per user per IST day, computed from audit-log metadata only
 * (actions, results, reason codes, resource ids, time, ip/user agent). Never content. Pure functions so the
 * extraction can be tested with fixed timestamps (the live audit log is server-timestamped and append-only, so a
 * 02:00 scenario cannot be replayed into it).
 */

export const FEATURE_NAMES = [
  'views',
  'content_reads',
  'downloads',
  'distinct_cases',
  'cross_org',
  'denies',
  'off_hours_ratio',
  'sensitive',
  'burst',
  'new_device',
] as const;
export type FeatureName = (typeof FEATURE_NAMES)[number];
export type Features = Record<FeatureName, number>;

export interface AuditRow {
  actorUserId: string | null;
  actorOrg: string | null;
  action: string;
  result: string;
  reason: string | null;
  resourceType: string | null;
  resourceId: string | null;
  caseId: string | null;
  ip: string | null;
  userAgent: string | null;
  at: Date;
}

export interface Lookups {
  /** Evidence id → sensitivity (NORMAL / RESTRICTED / SEALED). */
  evidenceSensitivity: Map<string, string>;
  /** Case id → owning org code. */
  caseOrg: Map<string, string>;
  /** User id → device fingerprints (ip + user agent) seen before the scored window. */
  knownDevices: Map<string, Set<string>>;
}

export interface UserDay {
  userId: string;
  day: string;
  features: Features;
  events: number;
}

const IST_OFFSET_MS = 330 * 60_000; // India Standard Time, UTC+05:30, no daylight saving.
const TEN_MIN = 10 * 60_000;
const VIEWS = new Set(['evidence.viewMeta', 'evidence.viewContent']);
const DOWNLOADS = new Set(['evidence.download', 'dossier.downloadPdf', 'dossier.downloadManifest']);
/** Scoring and alert handling are not user activity. */
const IGNORED = new Set(['alert.list', 'alert.view', 'alert.ack', 'insider.run', 'insider.review']);

export const istDay = (d: Date) => new Date(d.getTime() + IST_OFFSET_MS).toISOString().slice(0, 10);
export const istHour = (d: Date) => new Date(d.getTime() + IST_OFFSET_MS).getUTCHours();
/** IST 22:00–06:00 (spec §13.7). */
export const offHours = (d: Date) => {
  const h = istHour(d);
  return h >= 22 || h < 6;
};
export const deviceKey = (r: Pick<AuditRow, 'ip' | 'userAgent'>) =>
  `${r.ip ?? '-'}|${(r.userAgent ?? '-').slice(0, 120)}`;

/** Most events in any 10-minute window. `times` must be sorted ascending. */
export function maxInWindow(times: number[], windowMs = TEN_MIN): number {
  let best = 0;
  let lo = 0;
  for (let hi = 0; hi < times.length; hi++) {
    while ((times[hi] as number) - (times[lo] as number) >= windowMs) lo++;
    best = Math.max(best, hi - lo + 1);
  }
  return best;
}

function sensitive(r: AuditRow, l: Lookups): boolean {
  if (r.resourceType === 'Evidence' && r.resourceId) {
    const s = l.evidenceSensitivity.get(r.resourceId);
    if (s === 'SEALED' || s === 'RESTRICTED') return true;
  }
  return /SEALED|RESTRICTED/.test(r.reason ?? '');
}

function crossOrg(r: AuditRow, l: Lookups): boolean {
  if (r.reason === 'NOT_SHARED') return true;
  if (!r.caseId || !r.actorOrg) return false;
  const org = l.caseOrg.get(r.caseId);
  return org !== undefined && org !== r.actorOrg;
}

/** Group rows by (user, IST day) and compute the features. Rows without a user (system jobs) are skipped. */
export function extract(rows: AuditRow[], l: Lookups): UserDay[] {
  const groups = new Map<string, AuditRow[]>();
  for (const r of rows) {
    if (!r.actorUserId || IGNORED.has(r.action)) continue;
    const k = `${r.actorUserId}|${istDay(r.at)}`;
    const g = groups.get(k);
    if (g) g.push(r);
    else groups.set(k, [r]);
  }
  const out: UserDay[] = [];
  for (const [k, g] of groups) {
    const [userId, day] = k.split('|') as [string, string];
    g.sort((a, b) => a.at.getTime() - b.at.getTime());
    const known = l.knownDevices.get(userId);
    const devices = new Set(g.map(deviceKey));
    const viewed = new Set<string>();
    let reads = 0;
    let downloads = 0;
    let xorg = 0;
    let denies = 0;
    let off = 0;
    let sens = 0;
    const cases = new Set<string>();
    for (const r of g) {
      if (VIEWS.has(r.action) && r.result === 'ALLOW' && r.resourceId) viewed.add(r.resourceId);
      if (r.action === 'KEY_RELEASE' && r.result === 'ALLOW') reads++;
      if (DOWNLOADS.has(r.action)) downloads++;
      if (r.caseId) cases.add(r.caseId);
      if (crossOrg(r, l)) xorg++;
      if (r.result === 'DENY') denies++;
      if (offHours(r.at)) off++;
      if (sensitive(r, l)) sens++;
    }
    out.push({
      userId,
      day,
      events: g.length,
      features: {
        views: viewed.size,
        content_reads: reads,
        downloads,
        distinct_cases: cases.size,
        cross_org: xorg,
        denies,
        off_hours_ratio: Math.round((off / g.length) * 1000) / 1000,
        sensitive: sens,
        burst: maxInWindow(g.map((r) => r.at.getTime())),
        // With no earlier activity there is nothing to compare against: a first day is not "new device".
        new_device: known && known.size > 0 ? [...devices].filter((d) => !known.has(d)).length : 0,
      },
    });
  }
  return out.sort((a, b) =>
    a.day === b.day ? a.userId.localeCompare(b.userId) : a.day < b.day ? -1 : 1,
  );
}

/** Users with ≥ `min` DENY results within any 10 minutes (spec §11.7). Returns the first such window per user. */
export function denyBursts(
  rows: Pick<AuditRow, 'actorUserId' | 'result' | 'at'>[],
  min = 5,
): { userId: string; start: Date; count: number }[] {
  const byUser = new Map<string, number[]>();
  for (const r of rows)
    if (r.actorUserId && r.result === 'DENY') {
      const t = byUser.get(r.actorUserId) ?? [];
      t.push(r.at.getTime());
      byUser.set(r.actorUserId, t);
    }
  const out: { userId: string; start: Date; count: number }[] = [];
  for (const [userId, ts] of byUser) {
    ts.sort((a, b) => a - b);
    let lo = 0;
    for (let hi = 0; hi < ts.length; hi++) {
      while ((ts[hi] as number) - (ts[lo] as number) >= TEN_MIN) lo++;
      if (hi - lo + 1 >= min) {
        let end = hi;
        while (end + 1 < ts.length && (ts[end + 1] as number) - (ts[lo] as number) < TEN_MIN) end++;
        out.push({ userId, start: new Date(ts[lo] as number), count: end - lo + 1 });
        break;
      }
    }
  }
  return out;
}
