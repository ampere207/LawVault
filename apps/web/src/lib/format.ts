// Display formatting. Times are stored in UTC and shown in Asia/Kolkata by default (spec §8.3, §23.3).
export const DEFAULT_TZ = 'Asia/Kolkata';

export function formatInstant(
  iso: string,
  opts: { compact?: boolean; timeZone?: string } = {},
): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return 'invalid time';
  const timeZone = opts.timeZone ?? DEFAULT_TZ;
  const time = new Intl.DateTimeFormat('en-GB', {
    timeZone,
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
    hourCycle: 'h23',
  }).format(d);
  if (opts.compact) return time;
  const date = new Intl.DateTimeFormat('en-GB', {
    timeZone,
    day: '2-digit',
    month: 'short',
    year: 'numeric',
  }).format(d);
  return `${date}, ${time} ${zoneAbbrev(timeZone)}`;
}

function zoneAbbrev(timeZone: string): string {
  if (timeZone === 'Asia/Kolkata') return 'IST';
  if (timeZone === 'UTC') return 'UTC';
  return timeZone;
}

/** ±2 s · ±3 min · ±1 h */
export function formatUncertainty(sec: number | undefined): string | null {
  if (sec === undefined || !Number.isFinite(sec) || sec < 0) return null;
  if (sec < 90) return `±${Math.round(sec)} s`;
  if (sec < 3600) return `±${Math.round(sec / 60)} min`;
  return `±${Math.round(sec / 3600)} h`;
}
