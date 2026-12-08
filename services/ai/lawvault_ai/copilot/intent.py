"""Rule-based intent and slot extraction (deterministic; no model involved).

Intents (spec §16.2): BRIEFING · QA · EXPLAIN · PLAN · LEGAL · DRAFT, plus OUT_OF_SCOPE for questions about
another case, which are refused without calling any tool.
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field

CASE_CODE = re.compile(r"\bLV-CASE-\d{4}-\d{4,}\b", re.I)
EV_CODE = re.compile(r"\bLV-EV-\d{4}-\d{6}\b", re.I)
TASK_REF = re.compile(r"\bLV-TSK-[0-9a-f]{8}\b", re.I)
COR_REF = re.compile(r"\bLV-COR-[0-9a-f]{8}\b", re.I)
# Indian registration plates, e.g. KA-09-AB-1234, KA09AB1234, DL 3C AB 1234.
PLATE = re.compile(r"\b[A-Z]{2}[ -]?\d{1,2}[ -]?[A-Z]{0,3}[ -]?\d{3,4}\b", re.I)
# For question slots, stricter than PLATE (the redactor's, which may over-match): upper case as typed, or
# written without spaces in any case. Otherwise "on 2026-11-21" would read as a plate.
PLATE_SLOT = re.compile(
    r"\b[A-Z]{2}[ -]?\d{1,2}[ -]?[A-Z]{0,3}[ -]?\d{3,4}\b|\b(?i:[a-z]{2}-?\d{1,2}-?[a-z]{0,3}-?\d{3,4})\b"
)
PHONE = re.compile(r"(?<!\d)(?:\+91[ -]?)?[6-9]\d{9}(?!\d)")
QUOTED = re.compile(r"[\"“”']([^\"“”']{3,60})[\"“”']")
LEGAL_REF = re.compile(r"\b(BNSS|BNS|BSA|IPC|CrPC|IEA)\b\s*(?:§|s\.|section)?\s*\d+", re.I)

_T = r"(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm|hrs|h)?"
TIME_RANGE = re.compile(rf"(?:between|from)\s+{_T}\s*(?:and|to|-|\u2013)\s*{_T}", re.I)
TIME_DASH = re.compile(rf"\b{_T}\s*[-\u2013]\s*{_T}\b", re.I)
DATE = re.compile(r"\b(\d{4})-(\d{2})-(\d{2})\b")

_WORDS: list[tuple[str, tuple[str, ...]]] = [
    (
        "LEGAL",
        (
            "section",
            "punishment",
            "offence under",
            "which law",
            "legal provision",
            "bnss",
            "bsa ",
            "ipc",
            "crpc",
            "statute",
            "act say",
        ),
    ),
    ("DRAFT", ("draft", "narrative", "write up", "write a summary", "dossier summary")),
    (
        "EXPLAIN",
        (
            "correlat",
            "why are",
            "why is",
            "linked",
            "related to",
            "duplicate",
            "connection between",
            "explain the link",
        ),
    ),
    (
        "PLAN",
        (
            "next step",
            "what should",
            "missing",
            "gaps",
            "plan",
            "to do next",
            "suggest",
            "what else",
            "follow up",
            "follow-up",
        ),
    ),
    ("BRIEFING", ("brief", "summar", "overview", "status of the case", "what is this case", "catch me up")),
]


@dataclass
class Intent:
    kind: str
    other_cases: list[str] = field(default_factory=list)
    evidence: list[str] = field(default_factory=list)
    tasks: list[str] = field(default_factory=list)
    correlations: list[str] = field(default_factory=list)
    entities: list[str] = field(default_factory=list)
    day_from: str | None = None
    day_to: str | None = None
    date: str | None = None
    wants_custody: bool = False


def _hhmm(h: str, m: str | None, mer: str | None, other_mer: str | None = None) -> str | None:
    hh, mm = int(h), int(m or 0)
    mer = (mer or other_mer or "").lower()
    if mer == "pm" and hh < 12:
        hh += 12
    if mer == "am" and hh == 12:
        hh = 0
    if hh > 23 or mm > 59:
        return None
    return f"{hh:02d}:{mm:02d}"


def classify(question: str, case_code: str) -> Intent:
    q = question.strip()
    low = q.lower()
    others = sorted({c.upper() for c in CASE_CODE.findall(q)} - {case_code.upper()})
    it = Intent(kind="QA")
    it.other_cases = others
    it.evidence = sorted({c.upper() for c in EV_CODE.findall(q)})
    it.tasks = sorted({c.upper() for c in TASK_REF.findall(q)})
    it.correlations = sorted({c.upper() for c in COR_REF.findall(q)})
    ents = [m.group(0) for m in PLATE_SLOT.finditer(q) if any(ch.isdigit() for ch in m.group(0))]
    ents += PHONE.findall(q)
    ents += [m.group(1) for m in QUOTED.finditer(q)]
    codes = set(it.evidence) | set(it.tasks) | set(it.correlations) | {case_code.upper()} | set(others)
    it.entities = [e for e in dict.fromkeys(ents) if e.upper() not in codes and not CASE_CODE.search(e)]
    m = TIME_RANGE.search(q) or TIME_DASH.search(q)
    if m:
        a = _hhmm(m.group(1), m.group(2), m.group(3), m.group(6))
        b = _hhmm(m.group(4), m.group(5), m.group(6), m.group(3))
        if a and b:
            it.day_from, it.day_to = a, b
    d = DATE.search(q)
    if d:
        it.date = d.group(0)
    it.wants_custody = any(
        w in low for w in ("custody", "who handled", "who has", "transferred", "holder", "chain of")
    )
    if others:
        it.kind = "OUT_OF_SCOPE"
        return it
    if LEGAL_REF.search(q):
        it.kind = "LEGAL"
        return it
    for kind, words in _WORDS:
        if any(w in low for w in words):
            it.kind = kind
            break
    if it.kind == "EXPLAIN" and it.day_from:
        it.kind = "QA"
    return it
