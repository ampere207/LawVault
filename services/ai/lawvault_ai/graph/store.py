"""Neo4j evidence graph (spec §13.5): written only by the AI worker, read only by the AI service (the API
proxies).

Every relationship carries ``provenance`` ∈ {OBSERVED, ALGORITHMIC, HUMAN_CONFIRMED} and a pointer to where
it came from (``source`` field name, ``analysisRunId``, ``suggestionId`` / reviewer), so each edge shown in
the workspace is traceable. A case's evidence and event nodes are rewritten on every update; shared nodes
(devices, people, places, entities) are merged so cross-case links appear naturally."""

from __future__ import annotations

import json
import os
from typing import Any

from neo4j import Driver, GraphDatabase, ManagedTransaction
from neo4j.graph import Node

CONSTRAINTS = (
    "CREATE CONSTRAINT lv_evidence IF NOT EXISTS FOR (n:Evidence) REQUIRE n.id IS UNIQUE",
    "CREATE CONSTRAINT lv_case IF NOT EXISTS FOR (n:Case) REQUIRE n.id IS UNIQUE",
    "CREATE CONSTRAINT lv_device IF NOT EXISTS FOR (n:Device) REQUIRE n.id IS UNIQUE",
    "CREATE CONSTRAINT lv_person IF NOT EXISTS FOR (n:Person) REQUIRE n.id IS UNIQUE",
    "CREATE CONSTRAINT lv_location IF NOT EXISTS FOR (n:Location) REQUIRE n.geohash7 IS UNIQUE",
    "CREATE CONSTRAINT lv_entity IF NOT EXISTS FOR (n:Entity) REQUIRE n.key IS UNIQUE",
    "CREATE CONSTRAINT lv_event IF NOT EXISTS FOR (n:Event) REQUIRE n.id IS UNIQUE",
    "CREATE INDEX lv_evidence_case IF NOT EXISTS FOR (n:Evidence) ON (n.caseId)",
    "CREATE INDEX lv_event_case IF NOT EXISTS FOR (n:Event) ON (n.caseId)",
)


def driver_from_env(env: dict[str, str] | None = None, host: bool = False) -> Driver:
    """NEO4J_URL / USER / PASSWORD; ``host`` uses the published port instead of the service name."""
    env = env or {}
    url = os.environ.get("NEO4J_URL") or env.get("NEO4J_URL") or "bolt://neo4j:7687"
    if host:
        url = url.replace("//neo4j:", "//127.0.0.1:")
    user = os.environ.get("NEO4J_USER") or env.get("NEO4J_USER") or "neo4j"
    password = os.environ.get("NEO4J_PASSWORD") or env.get("NEO4J_PASSWORD") or ""
    return GraphDatabase.driver(url, auth=(user, password))


def ensure_schema(drv: Driver) -> None:
    with drv.session() as s:
        for c in CONSTRAINTS:
            s.run(c)


# Each statement takes one parameter list and is run in one write transaction (UNWIND batches).
WRITE = (
    ("MATCH (e:Evidence {caseId: $case}) DETACH DELETE e", None),
    ("MATCH (ev:Event {caseId: $case}) DETACH DELETE ev", None),
    ("MERGE (c:Case {id: $case})", None),
    (
        """UNWIND $rows AS r MATCH (c:Case {id: $case})
        CREATE (e:Evidence {id: r.id, caseId: $case, code: r.code, title: r.title, mediaType: r.mediaType,
                sha256: r.sha256, capturedAt: r.capturedAt, kind: r.kind, communityId: r.communityId})
        CREATE (e)-[:IN_CASE {provenance: 'OBSERVED', source: 'Evidence.caseId'}]->(c)""",
        "evidence",
    ),
    (
        """UNWIND $rows AS r MATCH (e:Evidence {id: r.e}) MERGE (d:Device {id: r.device})
        CREATE (e)-[:CAPTURED_BY {provenance: 'OBSERVED', source: 'Evidence.deviceId'}]->(d)""",
        "devices",
    ),
    (
        """UNWIND $rows AS r MATCH (e:Evidence {id: r.e})
        MERGE (p:Person {id: r.person}) SET p.name = r.name, p.role = 'OFFICER'
        CREATE (e)-[:COLLECTED_BY {provenance: 'OBSERVED', source: 'Evidence.uploadedById'}]->(p)""",
        "people",
    ),
    (
        """UNWIND $rows AS r MATCH (e:Evidence {id: r.e})
        MERGE (l:Location {geohash7: r.gh7}) SET l.lat = r.lat, l.lon = r.lon
        CREATE (e)-[:AT {provenance: 'OBSERVED', source: r.source, accuracyM: r.accuracyM}]->(l)""",
        "places",
    ),
    (
        """UNWIND $rows AS r MATCH (e:Evidence {id: r.e})
        MERGE (n:Entity {key: r.key}) SET n.type = r.type, n.value = r.value
        CREATE (e)-[:MENTIONS {provenance: 'ALGORITHMIC', source: r.source, confidence: r.confidence,
                analysisRunId: r.runId}]->(n)""",
        "mentions",
    ),
    (
        """UNWIND $rows AS r MATCH (p:Evidence {id: r.parent}) MATCH (c:Case {id: $case})
        CREATE (d:Evidence {id: r.id, caseId: $case, code: r.code, title: r.name, mediaType: r.mediaType,
                kind: 'DERIVATIVE'})
        CREATE (d)-[:DERIVED_FROM {provenance: 'ALGORITHMIC', transform: r.pipeline, analysisJobId: r.jobId,
                source: 'DerivativeLink'}]->(p)""",
        "derived",
    ),
    (
        """UNWIND $rows AS r MATCH (a:Evidence {id: r.a}) MATCH (b:Evidence {id: r.b})
        CREATE (a)-[:SAME_HASH {provenance: 'OBSERVED', source: 'Evidence.sha256'}]->(b)""",
        "same_hash",
    ),
    (
        """UNWIND $rows AS r MATCH (a:Evidence {id: r.a}) MATCH (b:Evidence {id: r.b})
        CREATE (a)-[:NEAR_DUPLICATE {provenance: 'ALGORITHMIC', hamming: r.hamming, source: 'PHASH',
                analysisRunId: r.runId}]->(b)""",
        "near_dup",
    ),
    (
        """UNWIND $rows AS r MATCH (a:Evidence {id: r.a}) MATCH (b:Evidence {id: r.b})
        CREATE (a)-[:TEMPORAL_NEAR {provenance: 'OBSERVED', deltaSec: r.deltaSec,
                source: 'EvidenceMetadata.capturedAt'}]->(b)""",
        "temporal",
    ),
    (
        """UNWIND $rows AS r MATCH (a:Evidence {id: r.a}) MATCH (b:Evidence {id: r.b})
        CREATE (a)-[:CORRELATED {provenance: r.provenance, class: r.relation, confidence: r.confidence,
                engine: r.engine, modelVersion: r.modelVersion, status: r.status, suggestionId: r.id,
                reviewedBy: r.reviewedBy, reasons: r.reasons}]->(b)""",
        "correlated",
    ),
    (
        """UNWIND $rows AS r
        CREATE (ev:Event {id: r.id, caseId: $case, label: r.label, start: r.start, end: r.end,
                confidence: r.confidence, community: r.community, chainJson: r.chainJson})
        WITH ev, r UNWIND range(0, size(r.steps) - 1) AS i
        MATCH (e:Evidence {id: r.steps[i]}) CREATE (e)-[:PART_OF {order: i, provenance: 'ALGORITHMIC',
                source: 'event chain (Louvain community ordered by time)'}]->(ev)""",
        "events",
    ),
)


def write_case(drv: Driver, case_id: str, rows: dict[str, list[dict[str, Any]]]) -> None:
    def tx_fn(tx: ManagedTransaction) -> None:
        for stmt, key in WRITE:
            tx.run(stmt, case=case_id, rows=rows.get(key, []) if key else [])

    with drv.session() as s:
        s.execute_write(tx_fn)


READ = """
MATCH (e:Evidence {caseId: $case})
OPTIONAL MATCH (e)-[r]-(n)
WHERE NOT n:Case
RETURN e, r, n
"""

EVENTS = "MATCH (ev:Event {caseId: $case}) RETURN ev ORDER BY ev.start"


def _node(n: Node | None) -> dict[str, Any]:
    if n is None:
        return {"id": "", "type": "OTHER", "label": "", "props": {}}
    labels = set(n.labels)
    p = dict(n)
    if "Evidence" in labels:
        return {"id": p["id"], "type": "EVIDENCE", "label": p.get("code") or p["id"], "props": p}
    if "Device" in labels:
        return {"id": f"device:{p['id']}", "type": "DEVICE", "label": p["id"], "props": p}
    if "Person" in labels:
        return {"id": f"person:{p['id']}", "type": "PERSON", "label": p.get("name") or "Officer", "props": p}
    if "Location" in labels:
        return {"id": f"loc:{p['geohash7']}", "type": "LOCATION", "label": p["geohash7"], "props": p}
    if "Entity" in labels:
        return {"id": f"entity:{p['key']}", "type": "ENTITY", "label": p.get("value", ""), "props": p}
    if "Event" in labels:
        return {"id": p["id"], "type": "EVENT", "label": p.get("label", ""), "props": p}
    return {"id": n.element_id, "type": "OTHER", "label": "", "props": p}


def read_case(drv: Driver, case_id: str) -> dict[str, Any]:
    nodes: dict[str, dict[str, Any]] = {}
    edges: dict[str, dict[str, Any]] = {}
    with drv.session() as s:
        for rec in s.run(READ, case=case_id):
            e = _node(rec["e"])
            nodes[e["id"]] = e
            r, n = rec["r"], rec["n"]
            if r is None or n is None:
                continue
            other = _node(n)
            nodes[other["id"]] = other
            start = _node(r.start_node)["id"]
            end = _node(r.end_node)["id"]
            props = dict(r)
            edges[r.element_id] = {
                "id": r.element_id,
                "type": r.type,
                "source": start,
                "target": end,
                "provenance": props.pop("provenance", "OBSERVED"),
                "props": props,
            }
        chains = [
            json.loads(rec["ev"]["chainJson"]) | {"id": rec["ev"]["id"]}
            for rec in s.run(EVENTS, case=case_id)
        ]
    for n in nodes.values():
        n["props"] = {k: v for k, v in n["props"].items() if k not in ("chainJson",)}
    return {"caseId": case_id, "nodes": list(nodes.values()), "edges": list(edges.values()), "chains": chains}


def delete_case(drv: Driver, case_id: str) -> None:
    with drv.session() as s:
        s.run("MATCH (e:Evidence {caseId: $case}) DETACH DELETE e", case=case_id)
        s.run("MATCH (ev:Event {caseId: $case}) DETACH DELETE ev", case=case_id)
        s.run("MATCH (c:Case {id: $case}) DETACH DELETE c", case=case_id)
