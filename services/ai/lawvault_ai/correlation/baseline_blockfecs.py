"""BlockFECS metadata-weighted correlation rule, re-implemented as the research baseline (spec §13.4 A).

Every constant comes from ``config/baseline_blockfecs.yaml``, which cites the paper
(Algorithm 1, §2.3.2, Table 2).
Assumptions for details the paper does not state are recorded in ADR-006.
"""

from __future__ import annotations

import math
from dataclasses import dataclass
from datetime import datetime
from enum import StrEnum
from pathlib import Path
from typing import Any

import yaml

CONFIG_PATH = Path(__file__).resolve().parents[2] / "config" / "baseline_blockfecs.yaml"


class Relation(StrEnum):
    DUPLICATE = "DUPLICATE"
    RELATED = "RELATED"
    SUPPLEMENTARY = "SUPPLEMENTARY"
    UNRELATED = "UNRELATED"


@dataclass(frozen=True)
class EvidenceMeta:
    """The five metadata fields BlockFECS compares; any of them may be missing."""

    evidence_id: str
    timestamp: datetime | None = None
    lat: float | None = None
    lon: float | None = None
    device_id: str | None = None
    user_id: str | None = None
    file_hash: str | None = None


@dataclass(frozen=True)
class BaselineConfig:
    w_time: float
    w_location: float
    w_device: float
    w_user: float
    w_hash: float
    time_tolerance_s: float
    location_tolerance_m: float
    related_min: float
    supplementary_min: float
    location_reason_min_sim: float
    earth_radius_m: float

    @classmethod
    def load(cls, path: Path = CONFIG_PATH) -> BaselineConfig:
        raw: dict[str, Any] = yaml.safe_load(path.read_text(encoding="utf-8"))
        w, tol, cl = raw["weights"], raw["tolerances"], raw["classes"]
        return cls(
            w_time=float(w["time"]),
            w_location=float(w["location"]),
            w_device=float(w["device"]),
            w_user=float(w["user"]),
            w_hash=float(w["hash"]),
            time_tolerance_s=float(tol["time_minutes"]) * 60,
            location_tolerance_m=float(tol["location_metres"]),
            related_min=float(cl["related_min_score"]),
            supplementary_min=float(cl["supplementary_min_score"]),
            location_reason_min_sim=float(raw["reasons"]["location_reason_min_sim"]),
            earth_radius_m=float(raw["assumptions"]["earth_radius_metres"]),
        )


@dataclass(frozen=True)
class BaselineResult:
    relation: Relation
    score: float
    reasons: tuple[str, ...]
    sim_time: float
    sim_location: float
    sim_device: float
    sim_user: float
    sim_hash: float


def haversine_m(lat1: float, lon1: float, lat2: float, lon2: float, radius_m: float) -> float:
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * radius_m * math.asin(min(1.0, math.sqrt(a)))


def _same(a: str | None, b: str | None) -> float:
    return 1.0 if a is not None and b is not None and a != "" and a == b else 0.0


def classify(a: EvidenceMeta, b: EvidenceMeta, cfg: BaselineConfig) -> BaselineResult:
    """Algorithm 1, lines 8-39, for one pair. Symmetric in a and b."""
    sim_time = 0.0
    if a.timestamp is not None and b.timestamp is not None:
        dt = abs((a.timestamp - b.timestamp).total_seconds())
        sim_time = 1.0 if dt <= cfg.time_tolerance_s else 0.0
    sim_loc = 0.0
    if a.lat is not None and a.lon is not None and b.lat is not None and b.lon is not None:
        dist = haversine_m(a.lat, a.lon, b.lat, b.lon, cfg.earth_radius_m)
        sim_loc = max(0.0, 1.0 - dist / cfg.location_tolerance_m)
    sim_dev = _same(a.device_id, b.device_id)
    sim_user = _same(a.user_id, b.user_id)
    sim_hash = _same(a.file_hash, b.file_hash)
    score = (
        cfg.w_time * sim_time
        + cfg.w_location * sim_loc
        + cfg.w_device * sim_dev
        + cfg.w_user * sim_user
        + cfg.w_hash * sim_hash
    )
    if sim_hash == 1.0:
        relation = Relation.DUPLICATE
    elif score >= cfg.related_min:
        relation = Relation.RELATED
    elif score >= cfg.supplementary_min:
        relation = Relation.SUPPLEMENTARY
    else:
        relation = Relation.UNRELATED
    reasons: list[str] = []
    if sim_hash:
        reasons.append("exact file hash match")
    if sim_time:
        reasons.append(f"timestamps within {cfg.time_tolerance_s / 60:g} min")
    if sim_loc > cfg.location_reason_min_sim:
        reasons.append(f"locations within {cfg.location_tolerance_m:g} m")
    if sim_dev:
        reasons.append("same device ID")
    if sim_user:
        reasons.append("same user ID")
    return BaselineResult(
        relation, round(score, 6), tuple(reasons), sim_time, sim_loc, sim_dev, sim_user, sim_hash
    )
