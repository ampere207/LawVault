from datetime import UTC, datetime, timedelta

import pytest

from lawvault_ai.correlation.baseline_blockfecs import (
    BaselineConfig,
    EvidenceMeta,
    Relation,
    classify,
    haversine_m,
)

CFG = BaselineConfig.load()
T0 = datetime(2026, 3, 1, 10, 0, tzinfo=UTC)
LAT, LON = 12.2958, 76.6394


def ev(eid: str, **kw: object) -> EvidenceMeta:
    base: dict[str, object] = {
        "timestamp": T0,
        "lat": LAT,
        "lon": LON,
        "device_id": "d1",
        "user_id": "u1",
        "file_hash": f"h-{eid}",
    }
    base.update(kw)
    return EvidenceMeta(evidence_id=eid, **base)  # type: ignore[arg-type]


def test_config_matches_the_paper() -> None:
    assert (CFG.w_time, CFG.w_location, CFG.w_device, CFG.w_user, CFG.w_hash) == (
        0.40,
        0.30,
        0.15,
        0.10,
        1.00,
    )
    assert CFG.time_tolerance_s == 180
    assert CFG.location_tolerance_m == 30
    assert (CFG.related_min, CFG.supplementary_min) == (0.70, 0.40)


def test_hash_match_is_duplicate_even_without_other_metadata() -> None:
    r = classify(ev("a", file_hash="x"), EvidenceMeta("b", file_hash="x"), CFG)
    assert r.relation is Relation.DUPLICATE
    assert r.reasons[0] == "exact file hash match"


def test_empty_hash_never_matches() -> None:
    r = classify(EvidenceMeta("a", file_hash=""), EvidenceMeta("b", file_hash=""), CFG)
    assert r.relation is Relation.UNRELATED


def test_all_context_matches_is_related() -> None:
    r = classify(ev("a"), ev("b", timestamp=T0 + timedelta(minutes=3)), CFG)
    assert r.score == pytest.approx(0.95)
    assert r.relation is Relation.RELATED
    assert set(r.reasons) == {
        "timestamps within 3 min",
        "locations within 30 m",
        "same device ID",
        "same user ID",
    }


def test_location_decays_linearly_to_zero_at_30_m() -> None:
    lat15 = LAT + 15 / 111_195
    d = haversine_m(LAT, LON, lat15, LON, CFG.earth_radius_m)
    assert d == pytest.approx(15, abs=0.05)
    r = classify(ev("a", device_id="x", user_id="y"), ev("b", lat=lat15), CFG)
    assert r.sim_location == pytest.approx(0.5, abs=0.01)
    assert r.relation is Relation.SUPPLEMENTARY  # 0.40 + 0.15
    far = classify(ev("a"), ev("b", lat=LAT + 40 / 111_195), CFG)
    assert far.sim_location == 0


def test_exact_time_and_place_alone_reach_related_and_3_min_is_inclusive() -> None:
    same_spot = classify(ev("a", device_id="x", user_id="y"), ev("b"), CFG)
    assert same_spot.score == pytest.approx(0.70)
    assert same_spot.relation is Relation.RELATED
    late = classify(ev("a"), ev("b", timestamp=T0 + timedelta(minutes=3, seconds=1)), CFG)
    assert late.sim_time == 0
    assert late.relation is Relation.SUPPLEMENTARY  # 0.30 + 0.15 + 0.10 = 0.55


def test_missing_fields_score_zero_and_classification_is_symmetric() -> None:
    a = EvidenceMeta("a", timestamp=T0, device_id="d1")
    b = EvidenceMeta("b", timestamp=None, lat=LAT, lon=LON, device_id="d1")
    r1, r2 = classify(a, b, CFG), classify(b, a, CFG)
    assert r1 == r2
    assert r1.score == pytest.approx(0.15)
    assert r1.relation is Relation.UNRELATED
