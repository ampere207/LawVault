"""Communities and candidate event chains (spec §13.5).

Communities: Louvain (NetworkX ``louvain_communities``, fixed seed) on a weighted graph of CONFIRMED links
(weight 1.0) and high-confidence SUGGESTED links (weight = confidence, only when ≥ ``SUGGESTED_MIN``).
Rejected and Unrelated links are never used. Singletons are not communities.

Event chains: inside each community, items with a time claim are ordered by it; each step cites the link
that connects it to the chain (strongest link to any earlier item). Items without a time are listed as gaps;
consecutive located items that would need an impossible speed (> ``MAX_SPEED_KMH``) are flagged as
conflicts."""

from __future__ import annotations

import math
from dataclasses import dataclass, field
from datetime import datetime
from typing import Any

import networkx as nx

from lawvault_ai.correlation.features import haversine_m

SUGGESTED_MIN = 0.7
MAX_SPEED_KMH = 150.0
SEED = 7


@dataclass(frozen=True)
class Link:
    a: str
    b: str
    relation: str
    confidence: float
    status: str  # SUGGESTED / CONFIRMED / REJECTED / INCONCLUSIVE
    suggestion_id: str | None = None
    reasons: tuple[str, ...] = ()


@dataclass(frozen=True)
class Node:
    id: str
    code: str
    time: datetime | None
    lat: float | None
    lon: float | None


@dataclass
class Step:
    evidence_id: str
    code: str
    time: datetime | None
    via: Link | None  # the link that ties this step to an earlier one (None for the first)
    flags: list[str] = field(default_factory=list)


@dataclass
class Chain:
    community: int
    steps: list[Step]
    untimed: list[str]  # evidence ids with no time claim (gaps)
    confidence: float

    @property
    def start(self) -> datetime | None:
        return next((s.time for s in self.steps if s.time), None)

    @property
    def end(self) -> datetime | None:
        return next((s.time for s in reversed(self.steps) if s.time), None)

    def label(self) -> str:
        parts = [f"{s.code} {s.time:%H:%M}" if s.time else s.code for s in self.steps]
        return " → ".join(parts)


def usable(link: Link) -> float:
    """Edge weight for community detection; 0 = not used."""
    if link.relation == "UNRELATED" or link.status in ("REJECTED", "INCONCLUSIVE"):
        return 0.0
    if link.status == "CONFIRMED":
        return 1.0
    return link.confidence if link.confidence >= SUGGESTED_MIN else 0.0


def communities(node_ids: list[str], links: list[Link]) -> dict[str, int]:
    g = nx.Graph()
    g.add_nodes_from(node_ids)
    for lk in links:
        w = usable(lk)
        if w > 0 and lk.a in g and lk.b in g:
            g.add_edge(lk.a, lk.b, weight=max(w, g.get_edge_data(lk.a, lk.b, {}).get("weight", 0)))
    found = nx.community.louvain_communities(g, weight="weight", seed=SEED)
    groups = sorted((sorted(c) for c in found if len(c) > 1), key=lambda c: (-len(c), c[0]))
    return {n: i for i, c in enumerate(groups) for n in c}


def chains(nodes: list[Node], links: list[Link], membership: dict[str, int]) -> list[Chain]:
    by_id = {n.id: n for n in nodes}
    out = []
    for cid in sorted(set(membership.values())):
        members = [by_id[m] for m in membership if membership[m] == cid and m in by_id]
        timed = sorted((m for m in members if m.time), key=lambda m: (m.time, m.code))
        untimed = sorted(m.id for m in members if not m.time)
        steps: list[Step] = []
        weights: list[float] = []
        for k, m in enumerate(timed):
            via = None
            if k:
                earlier = {p.id for p in timed[:k]}
                cand = [
                    lk
                    for lk in links
                    if usable(lk) > 0 and {lk.a, lk.b} & {m.id} and ({lk.a, lk.b} - {m.id}) & earlier
                ]
                via = max(cand, key=usable, default=None)
                if via:
                    weights.append(usable(via))
            step = Step(m.id, m.code, m.time, via)
            prev = steps[-1] if steps else None
            if prev and via is None:
                step.flags.append("no direct link to an earlier step")
            if prev:
                p = by_id[prev.evidence_id]
                if None not in (p.lat, p.lon, m.lat, m.lon) and p.time and m.time:
                    if p.lat is None or p.lon is None or m.lat is None or m.lon is None:
                        continue
                    km = haversine_m(p.lat, p.lon, m.lat, m.lon) / 1000
                    hours = max((m.time - p.time).total_seconds(), 1) / 3600
                    if km > 0.5 and km / hours > MAX_SPEED_KMH:
                        step.flags.append(f"impossible travel: {km:.1f} km in {hours * 60:.0f} min")
            steps.append(step)
        conf = sum(weights) / len(weights) if weights else 0.0
        out.append(Chain(cid, steps, untimed, round(conf, 3)))
    return out


def chain_json(c: Chain) -> dict[str, Any]:
    def iso(t: datetime | None) -> str | None:
        return t.isoformat() if t else None

    return {
        "community": c.community,
        "label": c.label(),
        "start": iso(c.start),
        "end": iso(c.end),
        "confidence": c.confidence if not math.isnan(c.confidence) else 0.0,
        "untimed": c.untimed,
        "steps": [
            {
                "evidenceId": s.evidence_id,
                "code": s.code,
                "time": iso(s.time),
                "flags": s.flags,
                "via": None
                if s.via is None
                else {
                    "suggestionId": s.via.suggestion_id,
                    "relation": s.via.relation,
                    "status": s.via.status,
                    "confidence": s.via.confidence,
                    "reasons": list(s.via.reasons),
                },
            }
            for s in c.steps
        ],
    }
