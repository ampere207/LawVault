"""Entity extraction from text (spec §13.3): phone numbers, vehicle numbers, IMEI, emails, UPI IDs, IP
and MAC.

Regex based: every hit keeps its source offsets and a confidence label; nothing here is a finding.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Any

from lawvault_ai.content.plates import find_plates

_EMAIL = re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}\b")
# UPI virtual payment address: handle@psp, where the PSP part has no dot (unlike an email domain).
_UPI = re.compile(r"\b[A-Za-z0-9._-]{2,64}@[A-Za-z][A-Za-z0-9]{1,30}\b(?!\.[A-Za-z])")
# Indian mobile numbers: optional +91 / 91 / 0 prefix, then 10 digits starting 6-9.
_PHONE = re.compile(r"(?<![\d+])(?:\+?91[\s-]?|0)?([6-9]\d{4})[\s-]?(\d{5})(?!\d)")
_IMEI = re.compile(r"(?<!\d)(\d{15})(?!\d)")
_IPV4 = re.compile(r"(?<![\d.])(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)(?!\d|\.\d)")
_MAC = re.compile(r"(?<![0-9A-Fa-f:-])(?:[0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}(?![0-9A-Fa-f:-])")


def luhn_ok(digits: str) -> bool:
    total = 0
    for i, ch in enumerate(reversed(digits)):
        d = int(ch)
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return total % 10 == 0


@dataclass(frozen=True)
class Entity:
    type: str
    value: str
    normalized: str
    start: int
    end: int
    confidence: str
    source: str

    def as_json(self) -> dict[str, Any]:
        return {
            "type": self.type,
            "value": self.value,
            "normalized": self.normalized,
            "start": self.start,
            "end": self.end,
            "confidence": self.confidence,
            "source": self.source,
        }


def extract_entities(text: str, source: str) -> list[Entity]:
    out: list[Entity] = []
    emails: list[tuple[int, int]] = []
    for m in _EMAIL.finditer(text):
        emails.append(m.span())
        out.append(Entity("EMAIL", m.group(0), m.group(0).lower(), *m.span(), "HIGH", source))
    for m in _UPI.finditer(text):
        if any(s <= m.start() < e for s, e in emails):
            continue
        out.append(Entity("UPI_ID", m.group(0), m.group(0).lower(), *m.span(), "MEDIUM", source))
    for m in _PHONE.finditer(text):
        digits = m.group(1) + m.group(2)
        out.append(Entity("PHONE", m.group(0), f"+91{digits}", *m.span(), "MEDIUM", source))
    for m in _IMEI.finditer(text):
        if luhn_ok(m.group(1)):
            out.append(Entity("IMEI", m.group(1), m.group(1), *m.span(), "HIGH", source))
    for m in _IPV4.finditer(text):
        out.append(Entity("IP_ADDRESS", m.group(0), m.group(0), *m.span(), "HIGH", source))
    for m in _MAC.finditer(text):
        out.append(
            Entity("MAC_ADDRESS", m.group(0), m.group(0).replace("-", ":").upper(), *m.span(), "HIGH", source)
        )
    for p in find_plates(text):
        out.append(
            Entity(
                "VEHICLE_NUMBER",
                p.raw,
                p.normalized,
                p.start,
                p.end,
                "MEDIUM" if p.corrected else "HIGH",
                source,
            )
        )
    out.sort(key=lambda e: (e.start, e.type))
    return out
