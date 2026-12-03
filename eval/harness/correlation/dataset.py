"""Synthetic generator items -> pair features / baseline inputs (shared by E1 and `make correlation-train`)."""

from __future__ import annotations

import sys
from datetime import datetime
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "eval" / "datasets" / "synth"))
sys.path.insert(0, str(ROOT / "services" / "ai"))

import generator as gen  # noqa: E402

from lawvault_ai.correlation.baseline_blockfecs import EvidenceMeta  # noqa: E402
from lawvault_ai.correlation.features import FEATURES, PairItem, pair_features, vector  # noqa: E402
from lawvault_ai.correlation.learned import LABELS, Dataset  # noqa: E402


def group_of(it: gen.Item) -> str:
    """Leakage unit: the case; a decoy belongs to the case it was planted next to."""
    return it.case_id.split("-", 1)[1].rsplit("-", 1)[0] if it.case_id.startswith("DECOY-") else it.case_id


def to_pair_item(it: gen.Item) -> PairItem:
    return PairItem(
        evidence_id=it.evidence_id,
        timestamp=datetime.fromisoformat(it.timestamp) if it.timestamp else None,
        lat=it.lat,
        lon=it.lon,
        device_id=it.device_id,
        user_id=it.user_id,
        file_hash=it.file_hash,
        media_type=it.media_type,
        entities=frozenset(it.entities),
        objects=frozenset(it.objects),
        text=it.text,
        phash=it.phash,
    )


def to_meta(it: gen.Item) -> EvidenceMeta:
    return EvidenceMeta(
        evidence_id=it.evidence_id,
        timestamp=datetime.fromisoformat(it.timestamp) if it.timestamp else None,
        lat=it.lat,
        lon=it.lon,
        device_id=it.device_id,
        user_id=it.user_id,
        file_hash=it.file_hash,
    )


def build(items: list[gen.Item]) -> tuple[Dataset, list[tuple[int, int]]]:
    pis = [to_pair_item(i) for i in items]
    rows, ys, ga, gb, idx = [], [], [], [], []
    for i, a in enumerate(items):
        for j in range(i + 1, len(items)):
            rows.append(vector(pair_features(pis[i], pis[j])))
            ys.append(LABELS.index(gen.true_label(a, items[j])))
            ga.append(group_of(a))
            gb.append(group_of(items[j]))
            idx.append((i, j))
    ds = Dataset(
        np.asarray(rows, dtype=np.float64),
        np.asarray(ys, dtype=np.int64),
        ga,
        gb,
        FEATURES,
        ["SYNTHETIC"] * len(ys),
    )
    return ds, idx
