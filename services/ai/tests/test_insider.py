"""Insider-threat scoring (spec §13.7): deterministic, flags the insider with reasons, not normal days."""

from __future__ import annotations

import numpy as np
from fastapi.testclient import TestClient

from lawvault_ai.anomaly import insider
from lawvault_ai.main import app

NORMAL_INVESTIGATOR = {
    "views": 14,
    "content_reads": 7,
    "downloads": 0,
    "distinct_cases": 2,
    "cross_org": 0,
    "denies": 0,
    "off_hours_ratio": 0.05,
    "sensitive": 0,
    "burst": 4,
    "new_device": 0,
}
# The spec §13.7 demo scenario: bulk viewing of unrelated sealed items at 02:00.
INSIDER = {
    "views": 64,
    "content_reads": 40,
    "downloads": 3,
    "distinct_cases": 11,
    "cross_org": 0,
    "denies": 12,
    "off_hours_ratio": 0.95,
    "sensitive": 9,
    "burst": 45,
    "new_device": 1,
}


def test_synthetic_population_is_deterministic() -> None:
    a = insider.synthetic_normal(200)
    b = insider.synthetic_normal(200)
    assert np.array_equal(a, b)
    assert a.shape == (200, len(insider.FEATURES))


def test_insider_flagged_with_reasons_and_normal_day_not() -> None:
    out = insider.score(
        [
            {"key": "u1", "day": "2026-12-12", "features": INSIDER},
            {"key": "u2", "day": "2026-12-12", "features": NORMAL_INVESTIGATOR},
        ]
    )
    bad, ok = out["results"]
    assert bad["flagged"] is True
    assert ok["flagged"] is False
    assert bad["score"] > out["threshold"] > ok["score"]
    names = [r["feature"] for r in bad["reasons"]]
    assert len({"views", "distinct_cases", "denies", "burst", "sensitive"} & set(names)) >= 3
    assert len(names) == 5
    first = bad["reasons"][0]
    assert first["value"] > first["typical"]
    assert out["modelVersion"].startswith("insider-iforest")
    assert "not a finding of misconduct" in out["limitations"]


def test_short_night_session_on_a_new_device_is_not_flagged() -> None:
    # Regression for the first live run (generator v1): a 4-action night session flagged an admin.
    night = dict.fromkeys(insider.NAMES, 0.0) | {"burst": 4, "off_hours_ratio": 1.0, "new_device": 1}
    assert (
        insider.score([{"key": "a", "day": "2026-12-12", "features": night}])["results"][0]["flagged"]
        is False
    )


def test_same_input_same_scores() -> None:
    rows = [{"key": "u1", "day": "2026-12-12", "features": INSIDER}]
    assert insider.score(rows) == insider.score(rows)


def test_false_positive_rate_on_fresh_normal_days_is_small() -> None:
    fresh = insider.synthetic_normal(2000, seed=7)
    rows = [
        {"key": str(i), "day": "2026-12-12", "features": dict(zip(insider.NAMES, map(float, r), strict=True))}
        for i, r in enumerate(fresh)
    ]
    flagged = sum(r["flagged"] for r in insider.score(rows)["results"])
    assert flagged / len(rows) < 0.02


def test_history_is_added_to_training() -> None:
    out = insider.score(
        [{"key": "u1", "day": "2026-12-12", "features": INSIDER}], history=[NORMAL_INVESTIGATOR] * 50
    )
    assert out["trainedOn"] == {"synthetic": insider.N_SYNTHETIC, "history": 50}
    assert out["results"][0]["flagged"] is True


def test_route_needs_service_token(monkeypatch) -> None:  # type: ignore[no-untyped-def]
    monkeypatch.setenv("AI_SERVICE_TOKEN", "t" * 32)
    c = TestClient(app)
    body = {"rows": [{"key": "u1", "day": "2026-12-12", "features": INSIDER}]}
    assert c.post("/insider/score", json=body).status_code == 401
    r = c.post("/insider/score", json=body, headers={"x-lv-service-token": "t" * 32})
    assert r.status_code == 200
    assert r.json()["results"][0]["flagged"] is True
