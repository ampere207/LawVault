// NCRB Sankalan "section table" (registry `format: ncrb-html`): the MHA/NCRB correspondence between a new criminal
// law and the Act it replaced, one HTML row per new section or sub-section. The left cell's id is the new section
// ("179") or sub-section ("2.1" = 2(1)); each <p> in the right cell is one old reference ("237. Title.",
// "120B(1)", "Explanation to 489A", "New Section", "Deleted"). Only the downloaded file is parsed: nothing is
// typed in by hand.
import type { MappingRow } from './parse';

const ACTS: Array<[RegExp, string]> = [
  [/BHARATIYA\s+NYAYA\s+SANHITA/i, 'BNS'],
  [/BHARATIYA\s+NAGARIK\s+SURAKSHA\s+SANHITA/i, 'BNSS'],
  [/BHARATIYA\s+SAKSHYA\s+ADHINIYAM/i, 'BSA'],
  [/INDIAN\s+PENAL\s+CODE/i, 'IPC'],
  [/CODE\s+OF\s+CRIMINAL\s+PROCEDURE/i, 'CRPC'],
  [/INDIAN\s+EVIDENCE\s+ACT/i, 'IEA'],
];
const NO_OLD = /^(new section|new sub-?\s?section|deleted|omitted)\.?$/i;
// "237.", "120B(1)", "171-I." (printed with a hyphen), "Explanation to 489A", "Explanation of S. 90A".
const OLD_REF =
  /^(?:(Explanation|Proviso|Illustration)s?\s+(?:\w+\s+)?(?:to|of)\s+(?:section\s+|S\.\s*)?)?(\d{1,3})-?([A-Z]{0,3})\s*(?:\((\d{1,2}[A-Z]?)\))?(?=[.\s(,]|$)/i;

const text = (h: string) =>
  h
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&[lr]squo;|&#8217;|&#8216;/g, "'")
    .replace(/&[lr]dquo;|&quot;/g, '"')
    .replace(/&ndash;|&mdash;/g, '—')
    .replace(/\s+/g, ' ')
    .trim();

export function parseNcrbSectionTable(raw: string): { rows: MappingRow[]; warnings: string[] } {
  const warnings: string[] = [];
  const rows: MappingRow[] = [];
  const seen = new Set<string>();
  let newAct: string | null = null;
  let oldAct: string | null = null;
  let section: string | null = null;

  // The page carries the same correspondence twice: new → old, then old → new. Only the first table is read.
  const first = /<table[\s>][\s\S]*?<\/table>/i.exec(raw)?.[0] ?? raw;
  for (const tr of first.match(/<tr[\s>][\s\S]*?<\/tr>/gi) ?? []) {
    const cells = [...tr.matchAll(/<t[dh]([^>]*)>([\s\S]*?)<\/t[dh]>/gi)];
    const [left, right] = cells;
    if (!left || !right) continue;
    const leftText = text(left[2] ?? '');
    if (!newAct || !oldAct) {
      newAct = ACTS.find(([re]) => re.test(leftText))?.[1] ?? null;
      oldAct = ACTS.find(([re]) => re.test(text(right[2] ?? '')))?.[1] ?? null;
      continue;
    }
    const id = /\bid="(\d{1,3}[A-Z]{0,3})(?:\.(\d{1,2}[A-Z]?))?"/i.exec(left[1] ?? '');
    if (id?.[1]) section = id[1];
    else if (/^CHAPTER\b/i.test(leftText) || !/^\d/.test(leftText)) continue; // headings
    if (!section) continue;
    const sub = id?.[2] ?? /^\d{1,3}[A-Z]{0,3}\s*\((\d{1,2}[A-Z]?)\)/.exec(leftText)?.[1] ?? null;
    const target = `${newAct} ${section}${sub ? `(${sub})` : ''}`;

    for (const p of (right[2] ?? '').match(/<p[\s>][\s\S]*?<\/p>/gi) ?? [right[2] ?? '']) {
      const t = text(p);
      if (!t || NO_OLD.test(t) || /^CHAPTER\b/i.test(t)) continue;
      const m = OLD_REF.exec(t);
      if (!m?.[2]) {
        warnings.push(`${target}: old reference not understood: "${t.slice(0, 60)}"`);
        continue;
      }
      const from = `${m[2]}${m[3] ?? ''}`.toUpperCase();
      const qualifier = m[1] ? `${m[1]} to ${from}` : m[4] ? `${from}(${m[4]})` : null;
      const parts = [sub ? target : null, qualifier ? `from ${oldAct} ${qualifier}` : null].filter(
        Boolean,
      );
      const row: MappingRow = {
        fromAct: oldAct,
        fromSection: from,
        toAct: newAct,
        toSection: section,
        note: parts.length ? parts.join('; ') : null,
      };
      const key = JSON.stringify(row);
      if (!seen.has(key)) {
        seen.add(key);
        rows.push(row);
      }
    }
  }
  if (!newAct || !oldAct) warnings.push('Table header naming both Acts not found.');
  return { rows, warnings };
}
