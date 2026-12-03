"""P2.5: candidate retrieval, communities / event chains, graph rows, and a Neo4j round trip (skipped without
Neo4j on the host)."""

from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta

import pytest

pytest.importorskip("networkx")

from lawvault_ai.correlation.features import PairItem
from lawvault_ai.graph.build import build
from lawvault_ai.graph.candidates import candidates, reduction_ratio
from lawvault_ai.graph.reconstruct import Link, Node, chains, communities

T0 = datetime(2026, 3, 1, 10, 0, tzinfo=UTC)


def test_candidates_block_by_time_place_entity_and_phash() -> None:
    items = [
        PairItem("a", T0, 12.30, 76.64),
        PairItem("b", T0 + timedelta(minutes=20), 13.50, 77.90),  # time block only
        PairItem("c", T0 + timedelta(days=3), 12.3001, 76.6401),  # place block only (with a)
        PairItem("d", T0 + timedelta(days=9), None, None, entities=frozenset({"PLATE:KA09AB1234"})),
        PairItem("e", None, None, None, entities=frozenset({"PLATE:KA09AB1234"})),  # entity with d
        PairItem("f", None, None, None, phash="ffff000000000000"),
        PairItem("g", None, None, None, phash="ffff0000000000ff"),  # shares 3 of 4 bands with f
        PairItem("h", T0 + timedelta(days=40), 20.0, 70.0),  # isolated
    ]
    c = candidates(items)
    assert c[(0, 1)] == {"time"}
    assert c[(0, 2)] == {"place"}
    assert c[(3, 4)] == {"entity"}
    assert c[(5, 6)] == {"phash"}
    assert not any(7 in k for k in c)
    assert reduction_ratio(len(items), len(c)) > 0.8


def test_communities_and_chain_with_impossible_travel() -> None:
    nodes = [
        Node("a", "EV-1", T0, 12.30, 76.64),
        Node("b", "EV-2", T0 + timedelta(minutes=3), 12.31, 76.64),
        Node("c", "EV-3", T0 + timedelta(minutes=5), 13.30, 77.64),  # ~150 km in 2 min
        Node("d", "EV-4", None, None, None),
        Node("x", "EV-9", T0, 12.0, 76.0),
    ]
    links = [
        Link("a", "b", "RELATED", 0.9, "SUGGESTED", "s1", ("Δt = 3 min",)),
        Link("b", "c", "SUPPLEMENTARY", 0.5, "CONFIRMED", "s2"),
        Link("a", "c", "SUPPLEMENTARY", 0.75, "SUGGESTED", "s6"),
        Link("c", "d", "SUPPLEMENTARY", 0.8, "SUGGESTED", "s3"),
        Link("b", "d", "SUPPLEMENTARY", 0.8, "SUGGESTED", "s7"),
        Link("a", "x", "SUPPLEMENTARY", 0.95, "REJECTED", "s4"),  # rejected links never group items
        Link("b", "x", "SUPPLEMENTARY", 0.4, "SUGGESTED", "s5"),  # below the suggestion threshold
    ]
    m = communities([n.id for n in nodes], links)
    assert m["a"] == m["b"] == m["c"] == m["d"]
    assert "x" not in m
    (ch,) = chains(nodes, links, m)
    assert [s.code for s in ch.steps] == ["EV-1", "EV-2", "EV-3"]
    assert ch.untimed == ["d"]
    assert ch.steps[1].via is not None
    assert ch.steps[1].via.suggestion_id == "s1"
    assert any(f.startswith("impossible travel") for f in ch.steps[2].flags)
    assert ch.label() == "EV-1 10:00 → EV-2 10:03 → EV-3 10:05"


def _payload(case_id: str) -> dict[str, object]:
    ids = [str(uuid.uuid4()) for _ in range(3)]
    ent = {
        "kind": "ENTITIES",
        "text": None,
        "runId": "run-1",
        "content": {"entities": [{"type": "VEHICLE_NUMBER", "normalized": "KA 09 AB 1234", "source": "OCR"}]},
    }
    base = {
        "mediaType": "IMAGE",
        "deviceId": "dev-1",
        "collectorId": "user-1",
        "collectorName": "Meera",
        "locationSource": "GPS",
        "accuracyM": 5.0,
        "derivatives": [],
    }
    items = [
        {
            **base,
            "id": ids[0],
            "code": "EV-1",
            "title": "Gate",
            "sha256": "a" * 64,
            "capturedAt": "2026-03-01T10:00:00Z",
            "lat": 12.3,
            "lon": 76.64,
            "extracted": [ent],
            "derivatives": [
                {
                    "id": str(uuid.uuid4()),
                    "code": "EV-1-D01",
                    "name": "ela.png",
                    "pipeline": "ela",
                    "jobId": "job-1",
                    "mediaType": "IMAGE",
                }
            ],
        },
        {
            **base,
            "id": ids[1],
            "code": "EV-2",
            "title": "Copy",
            "sha256": "a" * 64,
            "capturedAt": "2026-03-01T10:02:00Z",
            "lat": 12.3,
            "lon": 76.64,
            "extracted": [ent],
        },
        {
            **base,
            "id": ids[2],
            "code": "EV-3",
            "title": "Later",
            "sha256": "b" * 64,
            "deviceId": None,
            "capturedAt": None,
            "lat": None,
            "lon": None,
            "extracted": [],
        },
    ]
    suggestions = [
        {
            "id": "s-1",
            "aId": ids[0],
            "bId": ids[1],
            "relation": "DUPLICATE",
            "confidence": 0.99,
            "status": "CONFIRMED",
            "engine": "xgb",
            "modelVersion": "v1",
            "reviewedBy": "Meera",
            "reasons": [{"label": "Identical file hash (+3.0 toward Duplicate)"}],
        },
        {
            "id": "s-2",
            "aId": ids[0],
            "bId": ids[2],
            "relation": "UNRELATED",
            "confidence": 0.6,
            "status": "SUGGESTED",
            "engine": "xgb",
            "modelVersion": "v1",
            "reasons": [],
        },
    ]
    return {"caseId": case_id, "items": items, "suggestions": suggestions}


def test_build_rows_carry_provenance() -> None:
    rows, membership, chain_list = build(_payload("case-1"))
    assert len(rows["evidence"]) == 3
    assert len(rows["same_hash"]) == 1
    assert len(rows["temporal"]) == 1
    assert len(rows["mentions"]) == 2
    assert rows["mentions"][0]["runId"] == "run-1"
    assert len(rows["derived"]) == 1
    (corr,) = rows["correlated"]  # suggested "Unrelated" stays out of the graph
    assert corr["provenance"] == "HUMAN_CONFIRMED"
    assert corr["id"] == "s-1"
    assert len(set(membership.values())) == 1
    assert len(chain_list) == 1


def test_neo4j_round_trip() -> None:
    from lawvault_ai.content.worker import _env_file
    from lawvault_ai.graph.store import delete_case, driver_from_env, ensure_schema, read_case, write_case

    env = _env_file()
    if not env.get("NEO4J_PASSWORD"):
        pytest.skip("no infra/.env")
    case_id = f"test-{uuid.uuid4()}"
    try:
        drv = driver_from_env(env, host=True)
        drv.verify_connectivity()
    except Exception as e:
        pytest.skip(f"Neo4j not reachable: {e}")
    with drv:
        ensure_schema(drv)
        rows, _, _ = build(_payload(case_id))
        try:
            write_case(drv, case_id, rows)
            write_case(drv, case_id, rows)  # idempotent rewrite
            g = read_case(drv, case_id)
            types = {e["type"] for e in g["edges"]}
            assert {
                "SAME_HASH",
                "CORRELATED",
                "MENTIONS",
                "DERIVED_FROM",
                "AT",
                "CAPTURED_BY",
                "PART_OF",
            } <= types
            assert all(e["provenance"] in ("OBSERVED", "ALGORITHMIC", "HUMAN_CONFIRMED") for e in g["edges"])
            corr = next(e for e in g["edges"] if e["type"] == "CORRELATED")
            assert corr["props"]["suggestionId"] == "s-1"
            assert corr["provenance"] == "HUMAN_CONFIRMED"
            assert len([n for n in g["nodes"] if n["type"] == "EVIDENCE"]) == 4  # 3 originals + 1 derivative
            assert len(g["chains"]) == 1
        finally:
            delete_case(drv, case_id)
