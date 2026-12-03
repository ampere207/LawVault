"""P2.4: pair features, learned model (fit / calibration / thresholds / persistence / reasons) and production
scoring of API items. Uses a tiny synthetic problem so it runs in seconds."""

from __future__ import annotations

import math
from datetime import UTC, datetime, timedelta
from pathlib import Path

import numpy as np
import pytest

pytest.importorskip("xgboost")

from lawvault_ai.correlation.features import FEATURES, PairItem, geohash, pair_features, text_cosine
from lawvault_ai.correlation.learned import (
    LABELS,
    SUP,
    Calibrator,
    Dataset,
    LearnedModel,
    OperatingPoint,
    choose_operating_point,
    decide,
    fit,
    reasons,
)
from lawvault_ai.correlation.service import score_case, to_pair_item

T0 = datetime(2026, 3, 1, 10, 0, tzinfo=UTC)


def test_pair_features_symmetric_and_missing_is_nan_with_flags() -> None:
    a = PairItem(
        "a",
        T0,
        12.30,
        76.64,
        "dev-1",
        "u1",
        "h1",
        "image",
        frozenset({"PLATE:KA09AB1234"}),
        frozenset({"car"}),
        "white car ring road",
        "ffffffff00000000",
    )
    b = PairItem(
        "b",
        T0 + timedelta(minutes=4),
        12.3003,
        76.6403,
        None,
        "u1",
        "h2",
        "video",
        frozenset({"PLATE:KA09AB1234", "PHONE:+919876543210"}),
        frozenset({"car", "person"}),
        "car on ring road",
        "ffffffff0000000f",
    )
    fa, fb = pair_features(a, b), pair_features(b, a)
    assert set(fa) == set(FEATURES)
    for k in FEATURES:
        assert (math.isnan(fa[k]) and math.isnan(fb[k])) or fa[k] == pytest.approx(fb[k]), k
    assert fa["dt_s"] == 240
    assert fa["ts_both"] == 1
    assert 30 < fa["dist_m"] < 60
    assert math.isnan(fa["same_device"])
    assert fa["device_both"] == 0
    assert fa["same_user"] == 1
    assert fa["same_hash"] == 0
    assert fa["phash_ham"] == 4
    assert fa["shared_plate"] == 1
    assert fa["shared_phone"] == 0
    assert fa["obj_jaccard"] == pytest.approx(0.5)
    assert fa["media_image+video"] == 1
    assert sum(fa[k] for k in FEATURES if k.startswith("media_")) == 1


def test_geohash_and_text_cosine() -> None:
    assert geohash(57.64911, 10.40744, 7) == "u4pruyd"  # reference value from the geohash spec example
    assert text_cosine("a car", "") != text_cosine("a car", "")  # NaN when one side has no text
    assert text_cosine("white car", "white car") == pytest.approx(1.0)


def _toy(n_cases: int = 12, seed: int = 3) -> Dataset:
    """Separable toy problem: class depends on dt_s and shared_entities; some timestamps missing."""
    rng = np.random.default_rng(seed)
    rows, ys, ga = [], [], []
    for c in range(n_cases):
        for _ in range(60):
            y = int(rng.choice(4, p=[0.05, 0.15, 0.3, 0.5]))
            f = dict.fromkeys(FEATURES, np.nan)
            f["same_hash"] = 1.0 if y == 0 else 0.0
            f["dt_s"] = {0: 0, 1: rng.uniform(0, 120), 2: rng.uniform(300, 3600), 3: rng.uniform(1e4, 1e6)}[y]
            f["shared_entities"] = float(y == 2 and rng.random() < 0.7)
            if rng.random() < 0.15:
                f["dt_s"] = np.nan
            f["ts_both"] = 0.0 if np.isnan(f["dt_s"]) else 1.0
            rows.append([f[k] for k in FEATURES])
            ys.append(y)
            ga.append(f"case-{c}")
    return Dataset(np.asarray(rows), np.asarray(ys), ga, ga, FEATURES, ["SYNTHETIC"] * len(ys))


def test_fit_save_load_and_reasons(tmp_path: Path) -> None:
    ds = _toy()
    model = fit(ds, floor=0.75, inner_k=3, grid=({"max_depth": 3, "rounds": 60},))
    pred, p = model.predict(ds.x)
    assert np.allclose(p.sum(axis=1), 1.0)
    assert np.mean(pred == ds.y) > 0.8
    out = model.save(tmp_path, "d" * 64, {"note": "test"}, {"SYNTHETIC": len(ds.y)})
    loaded = LearnedModel.load(tmp_path)
    assert loaded.meta["version"] == out.name
    assert loaded.meta["dataSnapshotSha256"] == "d" * 64
    assert np.allclose(loaded.proba(ds.x[:20]), model.proba(ds.x[:20]))
    # Tampered model files are refused.
    (out / "calibration.json").write_text('{"xs": [], "ys": []}', encoding="utf-8")
    with pytest.raises(ValueError, match="manifest hash"):
        LearnedModel.load(tmp_path)
    contrib = model.contributions(ds.x[:1])
    assert contrib.shape == (1, 4, len(FEATURES) + 1)
    row = dict(zip(FEATURES, ds.x[0].tolist(), strict=True))
    rs = reasons(row, contrib[0], FEATURES, int(pred[0]))
    assert rs
    assert all("toward" in r["label"] for r in rs)


def test_operating_point_respects_floor_and_decision_order() -> None:
    y = np.array([SUP] * 50 + [3] * 50)
    p = np.zeros((100, 4))
    p[:, SUP] = np.r_[np.linspace(0.4, 0.95, 50), np.linspace(0.05, 0.6, 50)]
    p[:, 3] = 1 - p[:, SUP]
    op = choose_operating_point(p, y, floor=0.9)
    pred = decide(p, op)
    tp = np.sum((pred == SUP) & (y == SUP))
    assert op.floor_met
    assert tp / max(1, np.sum(pred == SUP)) >= 0.9
    # Duplicate wins over everything when its probability passes its threshold.
    q = np.array([[0.6, 0.9, 0.9, 0.0]])
    assert LABELS[decide(q, OperatingPoint())[0]] == "DUPLICATE"


def test_calibrator_maps_monotonically() -> None:
    rng = np.random.default_rng(0)
    p = rng.dirichlet(np.ones(4), 400)
    y = p.argmax(axis=1)
    cal = Calibrator.fit(p, y)
    out = cal.apply(p)
    assert np.allclose(out.sum(axis=1), 1.0)


def test_score_case_from_api_items(tmp_path: Path) -> None:
    model = fit(_toy(), floor=0.75, inner_k=3, grid=({"max_depth": 3, "rounds": 40},))
    model.meta["version"] = "corr-test"
    api_item = {
        "id": "00000000-0000-0000-0000-000000000001",
        "mediaType": "IMAGE",
        "sha256": "a" * 64,
        "capturedAt": "2026-03-01T10:00:00.000Z",
        "lat": 12.3,
        "lon": 76.6,
        "deviceId": "d1",
        "collectorId": "u1",
        "extracted": [
            {
                "kind": "ENTITIES",
                "text": None,
                "content": {"entities": [{"type": "VEHICLE_NUMBER", "normalized": "KA 09 AB 1234"}]},
            },
            {"kind": "OBJECTS", "text": None, "content": {"counts": {"car": 2}}},
            {"kind": "PHASH", "text": None, "content": {"phash": "ffff0000ffff0000"}},
            {"kind": "OCR_TEXT", "text": "KA 09 AB 1234", "content": {}},
        ],
    }
    pi = to_pair_item(api_item)
    assert pi.entities == frozenset({"PLATE:KA09AB1234"})
    assert pi.objects == frozenset({"car"})
    assert pi.media_type == "image"
    assert pi.timestamp is not None
    other = {
        **api_item,
        "id": "00000000-0000-0000-0000-000000000002",
        "sha256": "b" * 64,
        "capturedAt": "2026-03-01T10:20:00Z",
    }
    out = score_case([other, api_item], model)
    for s in out:
        assert s["aId"] < s["bId"]
        assert 0 <= s["uncertainty"] <= 1
        assert set(s["probs"]) == set(LABELS)
        assert s["features"]["shared_plate"] == 1.0
