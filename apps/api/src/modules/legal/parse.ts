/**
 * Splits the plain text of an official Act (India Code / Gazette layout, extracted from the registered PDF) into
 * one chunk per section (spec §14.1). Long sections are split by sub-section so a citation can point at "(2)".
 *
 * Layout handled: an arrangement-of-sections table first (skipped: the body starts at "BE it enacted"), `CHAPTER IV`
 * lines followed by the chapter title, and sections that start a line as `103. Title.—(1) Text…`. Numbers must
 * increase (gaps up to a few sections are allowed for repealed/omitted ones), which keeps numbered lists inside
 * sections from being taken as new sections. The ingest prints the warnings so a person checks them against the
 * printed Act before the corpus is used.
 */

export interface ParsedSection {
  section: string;
  subsection: string | null;
  chapter: string | null;
  title: string;
  text: string;
  ordinal: number;
}

export interface ParseResult {
  sections: ParsedSection[];
  warnings: string[];
}

const CHAPTER = /^\s*CHAPTER\s+([IVXLCDM]+[A-Z]?)\b\.?\s*(.*)$/;
// Some printings put the dash straight after the number ("255.—Public servant …"). India Code marks a substituted
// or inserted section with its amendment footnote number: "1[24.  Public Prosecutors.—".
// Some older sections are numbered with a hyphen ("171-I."); stored without it ("171I"), as NCRB writes them.
const SECTION =
  /^\s*(?:\d{1,2}\[)?(\d{1,3})(?:-(?=[A-Z]))?([A-Z]{0,3})\.(?:\s+|\s*[—–]+\s*|(?=[[A-Z]))(\S.*)$/;
const LOOSE = /^\s*(\d{1,2}\[)?(\d{1,5})([A-Z]{0,3})\.?\s+(\S.*)$/;
const STATE_AMENDMENT = /^\s*STATE\s+AMENDMENTS?\s*$/i;
// Body start: the enacting formula, or the preamble of older Acts ("Preamble.—WHEREAS it is expedient …").
const BODY_START = /BE\s+it\s+enacted|Preamble\.\s*[—–-]+\s*WHEREAS/i;
/** First line of a page that pdftext could read only in plain (not layout) mode. */
export const PLAIN_PAGE = '[[plain-page]]';
export const BODY_END = /^\s*THE\s+(FIRST\s+|SECOND\s+|THIRD\s+)?SCHEDULE\b/;
const DASH = /\s*(?:\.?[—–]+|\.-|:-)\s*/;
/** Above this many characters a section is split by sub-section. */
export const SPLIT_AT = 1800;
/** Largest jump in section numbers accepted (repealed/omitted sections). */
const MAX_GAP = 6;

const clean = (s: string) =>
  s
    .replace(/(\w)-\s*\n\s*(\w)/g, '$1$2')
    .replace(/\s+/g, ' ')
    .trim();

export function parseAct(raw: string): ParseResult {
  const warnings: string[] = [];
  const all = raw
    .replace(/\r\n?/g, '\n')
    .split('\n')
    .filter((l) => l.trim() !== PLAIN_PAGE);
  const start = all.findIndex((l) => BODY_START.test(l));
  const body = start >= 0 ? all.slice(start + 1) : all;
  if (start < 0) warnings.push('No "BE it enacted" line: parsed from the top of the file.');
  // India Code prints indent section starts and put numbered footnotes ("5. Subs. by Act 10 of 1927 …") at
  // column 0. When most section-like lines are indented, a numbered line at column 0 is a footnote: dropped.
  const candidates = all.filter((l) => SECTION.test(l)); // whole file: the body alone can be footnote-heavy
  const indented =
    candidates.length >= 20 &&
    candidates.filter((l) => /^\s/.test(l)).length / candidates.length > 0.6;
  const lines = indented ? body.filter((l) => !(SECTION.test(l) && /^\S/.test(l))) : body;
  // India Code consolidated prints also carry STATE AMENDMENT blocks, whose inserted sections ("379A. Snatching"
  // for Gujarat) are not part of the central Act. The arrangement of sections before the body lists only the
  // central sections: when there is one, only its sections can start a section, and a state block is skipped
  // up to the next of them.
  const toc = new Set<string>();
  for (const l of start > 0 ? all.slice(0, start) : []) {
    const t = SECTION.exec(l);
    if (t?.[1]) toc.add(`${t[1]}${t[2] ?? ''}`);
  }
  const central = (sec: string) => toc.size < 20 || toc.has(sec);
  let stateBlock = false;

  type Open = { num: number; suffix: string; chapter: string | null; head: string; body: string[] };
  const out: Open[] = [];
  let chapter: string | null = null;
  let pendingChapterTitle = false;
  let cur: Open | null = null;
  let last = 0;
  let lastSuffix = '';

  for (const line of lines) {
    if (BODY_END.test(line)) break;
    if (STATE_AMENDMENT.test(line)) {
      stateBlock = true;
      continue;
    }
    const ch = CHAPTER.exec(line);
    if (ch?.[1]) {
      chapter = `CHAPTER ${ch[1]}${ch[2] ? ` — ${clean(ch[2])}` : ''}`;
      pendingChapterTitle = !ch[2];
      continue;
    }
    if (pendingChapterTitle && line.trim()) {
      const t = line.trim();
      if (t === t.toUpperCase() && !SECTION.test(line)) {
        chapter = `${chapter ?? ''} — ${clean(t)}`;
        pendingChapterTitle = false;
        continue;
      }
      pendingChapterTitle = false;
    }
    const m = SECTION.exec(line);
    if (m?.[1] && m[3] !== undefined) {
      const num = Number(m[1]);
      const suffix = m[2] ?? '';
      const next =
        (num > last && num <= last + MAX_GAP) ||
        (num === last && suffix > lastSuffix) ||
        (last === 0 && num <= MAX_GAP);
      if (next && central(`${num}${suffix}`)) {
        stateBlock = false;
        if (num > last + 1 && last > 0)
          warnings.push(`Section numbers jump from ${last} to ${num}: check the printed Act.`);
        cur = { num, suffix, chapter, head: m[3], body: [] };
        out.push(cur);
        last = num;
        lastSuffix = suffix;
        continue;
      }
    }
    // Print quirks, accepted only for the very next section (next number, or next letter of the same number):
    // a footnote mark glued to the number ("1161. Right of …" for 161, "1138A." for 138A) or a missing full
    // stop after an amendment bracket ("1[17 “Government”").
    const loose = LOOSE.exec(line);
    if (loose?.[2] && loose[4] !== undefined && /^\s/.test(line) && last > 0) {
      const [, bracket, digits, suffix = ''] = loose;
      const found = [1, 2, 3]
        .map((k) => digits.slice(-k))
        .filter((d) => (bracket ? d === digits : d.length < digits.length) && !d.startsWith('0'))
        .map(Number)
        .find(
          (n) =>
            ((n === last + 1 && suffix === '') || (n === last && suffix > lastSuffix)) &&
            central(`${n}${suffix}`),
        );
      if (found !== undefined) {
        stateBlock = false;
        cur = { num: found, suffix, chapter, head: loose[4], body: [] };
        out.push(cur);
        last = found;
        lastSuffix = suffix;
        continue;
      }
    }
    if (cur && !stateBlock) cur.body.push(line);
  }

  const sections: ParsedSection[] = [];
  for (const s of out) {
    const joined = clean([s.head, ...s.body].join('\n'));
    const dash = DASH.exec(joined);
    let title: string;
    let text: string;
    if (dash && dash.index < 300) {
      title = joined.slice(0, dash.index).replace(/\.$/, '').trim();
      text = joined.slice(dash.index + dash[0].length).trim();
    } else {
      const dot = joined.indexOf('. ');
      title = (dot > 0 && dot < 200 ? joined.slice(0, dot) : joined.slice(0, 120)).trim();
      text = joined;
      warnings.push(`Section ${s.num}${s.suffix}: no "Title.—" separator; title guessed.`);
    }
    const section = `${s.num}${s.suffix}`;
    for (const part of splitSubsections(text)) {
      sections.push({
        section,
        subsection: part.sub,
        chapter: s.chapter,
        title,
        text: part.text,
        ordinal: sections.length,
      });
    }
  }
  if (sections.length === 0) warnings.push('No sections found.');
  return { sections, warnings };
}

/** Whole section when short; otherwise one chunk per "(n)" sub-section (text before "(1)" stays with it). */
export function splitSubsections(text: string): Array<{ sub: string | null; text: string }> {
  if (text.length <= SPLIT_AT) return [{ sub: null, text }];
  const marks = [...text.matchAll(/(?:^|[\s.:—–;])\((\d{1,2}[A-Z]?)\)\s/g)];
  const parts: Array<{ sub: string | null; text: string }> = [];
  let expect = 1;
  const cuts: Array<{ at: number; sub: string }> = [];
  for (const mk of marks) {
    const sub = mk[1] ?? '';
    if (Number.parseInt(sub, 10) !== expect && !/[A-Z]$/.test(sub)) continue;
    if (!/[A-Z]$/.test(sub)) expect++;
    cuts.push({ at: (mk.index ?? 0) + mk[0].indexOf('('), sub });
  }
  if (cuts.length < 2) return [{ sub: null, text }];
  for (const [i, c] of cuts.entries()) {
    const from = i === 0 ? 0 : c.at;
    const to = cuts[i + 1]?.at ?? text.length;
    parts.push({ sub: c.sub, text: text.slice(from, to).trim() });
  }
  return parts;
}

/** A legacy→new correspondence row from a registered CSV: `fromAct,fromSection,toAct,toSection,note`. */
export interface MappingRow {
  fromAct: string;
  fromSection: string;
  toAct: string;
  toSection: string;
  note: string | null;
}

export function parseMappingCsv(raw: string): { rows: MappingRow[]; warnings: string[] } {
  const warnings: string[] = [];
  const rows: MappingRow[] = [];
  const lines = raw.replace(/\r\n?/g, '\n').split('\n');
  const header = (lines[0] ?? '').split(',').map((h) => h.trim());
  const want = ['fromAct', 'fromSection', 'toAct', 'toSection', 'note'];
  if (want.some((w, i) => header[i] !== w))
    return { rows, warnings: [`Header must be: ${want.join(',')}`] };
  for (const [i, line] of lines.slice(1).entries()) {
    if (!line.trim()) continue;
    const cells = splitCsv(line);
    const [fromAct, fromSection, toAct, toSection, note] = cells.map((c) => c.trim());
    if (!fromAct || !fromSection || !toAct || !toSection) {
      warnings.push(`Line ${i + 2}: missing a column; skipped.`);
      continue;
    }
    rows.push({
      fromAct: fromAct.toUpperCase(),
      fromSection,
      toAct: toAct.toUpperCase(),
      toSection,
      note: note || null,
    });
  }
  return { rows, warnings };
}

function splitCsv(line: string): string[] {
  const out: string[] = [];
  let cur = '';
  let q = false;
  for (let i = 0; i < line.length; i++) {
    const ch = line[i];
    if (q) {
      if (ch === '"' && line[i + 1] === '"') {
        cur += '"';
        i++;
      } else if (ch === '"') q = false;
      else cur += ch;
    } else if (ch === '"') q = true;
    else if (ch === ',') {
      out.push(cur);
      cur = '';
    } else cur += ch;
  }
  out.push(cur);
  return out;
}

/** "BNS 303(2)", "s. 65B IEA", "§173 BNSS", "IPC302" → { act, section, subsection }. */
export function parseCitation(
  q: string,
): { act: string | null; section: string; subsection: string | null } | null {
  const ACTS = '[A-Z]{2,8}';
  const s = q
    .trim()
    .toUpperCase()
    .replace(/SECTION|SEC\.?|S\.|§/g, ' ');
  const a = new RegExp(`^(${ACTS})\\s*(\\d{1,3}[A-Z]{0,3})\\s*(?:\\((\\d{1,2}[A-Z]?)\\))?$`).exec(
    s.replace(/\s+/g, ' ').trim(),
  );
  if (a?.[2]) return { act: a[1] ?? null, section: a[2], subsection: a[3] ?? null };
  const b = new RegExp(`^(\\d{1,3}[A-Z]{0,3})\\s*(?:\\((\\d{1,2}[A-Z]?)\\))?\\s*(${ACTS})?$`).exec(
    s.replace(/\s+/g, ' ').trim(),
  );
  if (b?.[1]) return { act: b[3] ?? null, section: b[1], subsection: b[2] ?? null };
  return null;
}
