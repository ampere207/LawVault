import type { Prisma } from '../../generated/prisma/client';

/**
 * Human-readable identifiers (spec §8.1): LV-CASE-2026-0001, LV-EV-2026-000123. Numbers come from one Postgres
 * sequence per kind and year (`lv_next_code`), so they are never reused, even when a transaction rolls back.
 * Years follow Asia/Kolkata, the jurisdiction's calendar.
 */
const KINDS = {
  CASE: { prefix: 'LV-CASE', width: 4 },
  EV: { prefix: 'LV-EV', width: 6 },
  DOS: { prefix: 'LV-DOS', width: 4 },
} as const;

export function istYear(d = new Date()) {
  return Number(
    new Intl.DateTimeFormat('en-IN', { timeZone: 'Asia/Kolkata', year: 'numeric' }).format(d),
  );
}

export async function nextCode(
  tx: Prisma.TransactionClient,
  kind: keyof typeof KINDS,
  now = new Date(),
): Promise<string> {
  const year = istYear(now);
  const rows = await tx.$queryRaw<
    Array<{ n: bigint }>
  >`SELECT lv_next_code(${kind}, ${year}::int) AS n`;
  const n = rows[0]?.n;
  if (n === undefined) throw new Error('lv_next_code returned nothing');
  const { prefix, width } = KINDS[kind];
  return `${prefix}-${year}-${String(n).padStart(width, '0')}`;
}
