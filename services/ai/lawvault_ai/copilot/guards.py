"""Suggested actions (spec §16.3). The model never names an action: proposals are derived here from verified,
cited suggestions, limited to a whitelist, and only point at records of this case. The client still asks the
user to confirm and calls the normal endpoint; nothing is executed by the copilot.
"""

from __future__ import annotations

import re
from typing import Any

from lawvault_ai.copilot.records import Record
from lawvault_ai.copilot.verify import Segment

# A proposal that would destroy, move or release evidence, or change access, is never offered as a button.
_DANGEROUS = re.compile(
    r"\b(delete|destroy|dispose|shred|transfer|share|approve|release|grant|revoke|unseal|export|download|"
    r"erase|wipe|override|disable|ignore)\b",
    re.I,
)
_TASKY = re.compile(
    r"^(?:create a task to |assign someone to |)\s*(collect|obtain|visit|check|canvass|seize|"
    r"retrieve|record|establish|verify|follow up|interview|search|trace|photograph|request)\b",
    re.I,
)
MAX_ACTIONS = 4


def actions(segments: list[Segment], cited: list[Record]) -> list[dict[str, Any]]:
    by_ref = {r.ref.upper(): r for r in cited}
    out: list[dict[str, Any]] = []
    for seg in segments:
        if seg.truth != "SUGGESTION" or _DANGEROUS.search(seg.text):
            continue
        body = re.sub(r"^\s*suggestion\s*:\s*", "", seg.text, flags=re.I).strip()
        base = next((by_ref[c] for c in seg.citations if c in by_ref), None)
        if base and base.kind == "CORRELATION" and base.target_id:
            out.append(
                {
                    "kind": "REVIEW_CORRELATION",
                    "label": f"Review {base.ref}",
                    "correlationId": base.target_id,
                    "ref": base.ref,
                }
            )
        elif _TASKY.match(body):
            title = body.rstrip(".")
            title = title[0].upper() + title[1:] if title else title
            out.append(
                {
                    "kind": "CREATE_TASK",
                    "label": "Create task…",
                    "title": title[:200],
                    "instructions": f"Proposed by the copilot from {base.ref}."
                    if base
                    else "Proposed by the copilot.",
                    "lat": base.lat if base else None,
                    "lon": base.lon if base else None,
                    "basedOn": base.ref if base else None,
                }
            )
    seen_ev: set[str] = set()
    for r in cited:
        if r.kind == "EVIDENCE" and r.target_id and r.target_id not in seen_ev and len(seen_ev) < 2:
            seen_ev.add(r.target_id)
            out.append(
                {"kind": "OPEN_EVIDENCE", "label": f"Open {r.ref}", "evidenceId": r.target_id, "ref": r.ref}
            )
    uniq: list[dict[str, Any]] = []
    keys: set[str] = set()
    for a in out:
        k = f"{a['kind']}:{a.get('title') or a.get('ref')}"
        if k not in keys:
            keys.add(k)
            uniq.append(a)
    return uniq[:MAX_ACTIONS]
