"""Records returned by the API's read-only copilot tools, and the retrieved set the answer may cite."""

from __future__ import annotations

import re
from dataclasses import dataclass, field

from pydantic import BaseModel, ConfigDict, Field


class Record(BaseModel):
    model_config = ConfigDict(populate_by_name=True)

    ref: str
    kind: str  # CASE | EVIDENCE | TASK | CORRELATION | LEGAL
    source: str
    untrusted: bool
    case_id: str | None = Field(alias="caseId")
    target_id: str | None = Field(alias="targetId")
    label: str
    at: str | None = None
    lat: float | None = None
    lon: float | None = None
    text: str


_LEGAL = re.compile(
    r"^\s*(BNSS|BNS|BSA|IPC|CRPC|CR\.?P\.?C\.?|IEA)\s*(?:§|S\.?|SEC(?:TION)?\.?)?\s*([0-9]+[A-Z]?(?:\(\d+\))*)\s*$",
    re.I,
)


def norm_ref(ref: str) -> str:
    """Canonical form of a citation: LV codes upper-cased; legal citations as `ACT §N`."""
    r = ref.strip().strip(".,;:")
    m = _LEGAL.match(r)
    if m:
        act = m.group(1).upper().replace(".", "")
        return f"{'CRPC' if act.startswith('CR') else act} §{m.group(2).upper()}"
    return r.upper()


@dataclass
class Retrieved:
    """Everything the tools returned for this question, in retrieval order, deduplicated."""

    records: list[Record] = field(default_factory=list)
    notes: list[str] = field(default_factory=list)
    _seen: set[tuple[str, str, str]] = field(default_factory=set)

    def add(self, recs: list[Record]) -> None:
        for r in recs:
            k = (r.ref, r.source, r.text)
            if k not in self._seen:
                self._seen.add(k)
                self.records.append(r)

    def refs(self) -> dict[str, list[Record]]:
        out: dict[str, list[Record]] = {}
        for r in self.records:
            out.setdefault(norm_ref(r.ref), []).append(r)
        return out
