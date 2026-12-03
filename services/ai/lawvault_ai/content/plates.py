"""Indian vehicle registration numbers in text (spec §13.3: the `KA 09 AB 1234` regex family).

Two shapes: the state series (2 letters, 1-2 digit district, 0-3 letter series, 4 digits) and the BH series
(2 digit year, BH, 4 digits, 1-2 letters). OCR confusions (O/0, I/1, S/5, B/8, Z/2) are corrected only
where the
position fixes the character class, and such hits are marked `corrected`.
"""

from __future__ import annotations

import re
from dataclasses import dataclass

_WORD = re.compile(r"[A-Za-z0-9][A-Za-z0-9.\-]*")
_STATE = re.compile(r"^([A-Z]{2})(\d{1,2})([A-Z]{0,3})(\d{4})$")
_BH = re.compile(r"^(\d{2})(BH)(\d{4})([A-Z]{1,2})$")

_TO_DIGIT = {"O": "0", "D": "0", "Q": "0", "I": "1", "L": "1", "Z": "2", "S": "5", "B": "8", "G": "6"}
_TO_LETTER = {"0": "O", "1": "I", "2": "Z", "5": "S", "8": "B", "6": "G"}


@dataclass(frozen=True)
class PlateHit:
    raw: str
    normalized: str
    start: int
    end: int
    corrected: bool


def _fix(s: str, pattern: str) -> str:
    """Coerce characters to the class the pattern position needs (L = letter, D = digit)."""
    out = []
    for ch, want in zip(s, pattern, strict=True):
        if want == "D":
            out.append(_TO_DIGIT.get(ch, ch))
        else:
            out.append(_TO_LETTER.get(ch, ch))
    return "".join(out)


def normalize_plate(token: str) -> tuple[str, bool] | None:
    """`(display form, corrected)` for a plausible plate, else None. Display form: `KA 09 AB 1234`."""
    s = re.sub(r"[ .\-]", "", token.upper())
    if not 6 <= len(s) <= 11:
        return None
    m = _STATE.match(s)
    if m:
        return f"{m[1]} {m[2].zfill(2)} {m[3]} {m[4]}".replace("  ", " "), False
    m = _BH.match(s)
    if m:
        return f"{m[1]} {m[2]} {m[3]} {m[4]}", False
    # Retry with positional OCR corrections (at most two characters, and only after a real two-letter prefix).
    if not s[:2].isalpha():
        return None
    for district in (2, 1):
        for series in (2, 1, 3, 0):
            if 2 + district + series + 4 != len(s):
                continue
            pat = "LL" + "D" * district + "L" * series + "DDDD"
            fixed = _fix(s, pat)
            changed = sum(x != y for x, y in zip(s, fixed, strict=True))
            m = _STATE.match(fixed)
            if m and 0 < changed <= 2:
                return f"{m[1]} {m[2].zfill(2)} {m[3]} {m[4]}".replace("  ", " "), True
    return None


def find_plates(text: str) -> list[PlateHit]:
    """Plates in free text: tries runs of up to 5 space-separated words, longest first, left to right."""
    words = list(_WORD.finditer(text))
    hits: list[PlateHit] = []
    i = 0
    while i < len(words):
        found: tuple[int, PlateHit] | None = None
        for j in range(min(len(words), i + 5) - 1, i - 1, -1):
            gaps = [text[words[k].end() : words[k + 1].start()] for k in range(i, j)]
            if any(g.strip(" ") or len(g) > 2 for g in gaps):
                continue
            s, e = words[i].start(), words[j].end()
            res = normalize_plate(text[s:e])
            if res:
                found = (j, PlateHit(text[s:e], res[0], s, e, res[1]))
                break
        if found:
            hits.append(found[1])
            i = found[0] + 1
        else:
            i += 1
    return hits
