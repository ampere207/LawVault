"""
Post-verification (spec §16.2 step 5). Every citation must be in the retrieved set; a factual sentence without
a citation, with an unknown citation, or naming a number, time, plate or code that none of its cited records
contains, is removed. If nothing survives: "Not found in available records."
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field

from lawvault_ai.copilot.records import Record, Retrieved, norm_ref

NOT_FOUND = "Not found in available records."
_CITE = re.compile(r"\[([^\[\]]{2,80})\]")
_SPLIT = re.compile(r"(?<=[.!?\]])\s+(?=[A-Z\"“(])|\n+")
# Tokens that must appear in a cited record: numbers with ≥2 digits, clock times, LV codes and plate-like
# tokens.
_HARD = re.compile(
    r"\b(?:\d{1,2}:\d{2}|LV-[A-Z]+-[\w-]+|[A-Z]{2}[ -]?\d{1,2}[ -]?[A-Z]{0,3}[ -]?\d{3,4}|\d{2,})\b"
)
_BANNED = re.compile(
    r"\b(is|are|was|were)\s+(guilty|innocent)\b|\bproven\b|\bproves\b"
    r"|\bis fake\b|\bare fake\b|\badmissible\b",
    re.I,
)
_MARK = re.compile(r"^\s*(inference|suggestion)\s*:\s*", re.I)


@dataclass
class Segment:
    text: str
    truth: str  # FACT | INFERENCE | SUGGESTION
    citations: list[str]


@dataclass
class Verified:
    segments: list[Segment] = field(default_factory=list)
    cited: list[str] = field(default_factory=list)
    dropped: int = 0
    not_found: bool = False
    reasons: list[str] = field(default_factory=list)


def _refs_in(s: str) -> list[str]:
    out: list[str] = []
    for m in _CITE.finditer(s):
        for part in re.split(r"[;,]", m.group(1)):
            p = part.strip()
            if p:
                out.append(norm_ref(p))
    return out


def _norm(s: str) -> str:
    return re.sub(r"[^A-Z0-9:]", "", s.upper())


def verify(text: str, retrieved: Retrieved) -> Verified:
    known = retrieved.refs()
    out = Verified()
    raw = [s.strip(" -*•\t") for s in _SPLIT.split(text.strip())]
    for s in (x for x in raw if x):
        if _CITE.sub("", s).strip().rstrip(".").strip().lower() == NOT_FOUND.rstrip(".").lower():
            continue
        m = _MARK.match(s)
        truth = m.group(1).upper() if m else "FACT"
        refs = list(dict.fromkeys(_refs_in(s)))
        body = _CITE.sub("", s).strip()
        body = re.sub(r"\s+([.,;:])", r"\1", body)
        if not body or not _MARK.sub("", body).strip(" .:"):
            continue
        if _BANNED.search(body):
            out.dropped += 1
            out.reasons.append("BANNED_CLAIM")
            continue
        unknown = [r for r in refs if r not in known]
        if unknown:
            out.dropped += 1
            out.reasons.append("UNKNOWN_CITATION")
            continue
        if not refs and truth != "SUGGESTION":
            out.dropped += 1
            out.reasons.append("UNCITED")
            continue
        if refs:
            support = _norm(" ".join(r.text + " " + r.ref for ref in refs for r in known[ref]))
            hard = [t for t in _HARD.findall(_MARK.sub("", body)) if _norm(t) not in support]
            if hard:
                out.dropped += 1
                out.reasons.append("UNSUPPORTED_DETAIL")
                continue
        out.segments.append(Segment(text=body, truth=truth, citations=refs))
        out.cited += [r for r in refs if r not in out.cited]
    if not any(s.truth != "SUGGESTION" for s in out.segments):
        out.not_found = True
        out.segments = []
        out.cited = []
    return out


def citation_records(cited: list[str], retrieved: Retrieved) -> list[Record]:
    known = retrieved.refs()
    return [known[r][0] for r in cited if r in known]
