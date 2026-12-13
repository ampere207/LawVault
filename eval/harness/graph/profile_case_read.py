"""Neo4j case read profile (open work plan step 8): the old undirected read vs the current one, same graph.

    make neo4j-profile

Builds the E2 synthetic case at N = 2 000 (generator v2, seed 7, same model and candidates as E2), writes it
to the dev Neo4j, then for each query: PROFILE (rows, db hits) and wall time of the full read into the API's
graph shape (median of 9 after 2 warm-ups). Checks both reads return exactly the same nodes and edges, then
removes the case.
Results: eval/results/neo4j_case_read.json and docs/evaluation/neo4j-case-read.md.
"""

from __future__ import annotations

import json
import statistics
import sys
import time
from collections.abc import Callable
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

from neo4j import Driver

ROOT = Path(__file__).resolve().parents[2].parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
import run_e2 as e2  # noqa: E402

from lawvault_ai.graph import store  # noqa: E402
from lawvault_ai.graph.build import build  # noqa: E402

N, SEED, RUNS, WARM = 2000, 7, 9, 2

OLD_READ = """
MATCH (e:Evidence {caseId: $case})
OPTIONAL MATCH (e)-[r]-(n)
WHERE NOT n:Case
RETURN e, r, n
"""


def old_read_case(drv: Driver, case_id: str) -> dict[str, Any]:
    """The read as it was before this change (kept here only for the comparison)."""
    nodes: dict[str, dict[str, Any]] = {}
    edges: dict[str, dict[str, Any]] = {}
    with drv.session() as s:
        for rec in s.run(OLD_READ, case=case_id):
            e = store._node(rec["e"])
            nodes[e["id"]] = e
            r, n = rec["r"], rec["n"]
            if r is None or n is None:
                continue
            other = store._node(n)
            nodes[other["id"]] = other
            props = dict(r)
            edges[r.element_id] = {
                "id": r.element_id,
                "type": r.type,
                "source": store._node(r.start_node)["id"],
                "target": store._node(r.end_node)["id"],
                "provenance": props.pop("provenance", "OBSERVED"),
                "props": props,
            }
    for n in nodes.values():  # read_case moves an Event's chain out of its props; do the same here
        n["props"] = {k: v for k, v in n["props"].items() if k != "chainJson"}
    return {"nodes": nodes, "edges": edges}


def new_read_case(drv: Driver, case_id: str) -> dict[str, Any]:
    g = store.read_case(drv, case_id)
    return {"nodes": {n["id"]: n for n in g["nodes"]}, "edges": {e["id"]: e for e in g["edges"]}}


def profile(drv: Driver, query: str, case_id: str) -> dict[str, int]:
    with drv.session() as s:
        res = s.run("PROFILE " + query, case=case_id)
        for _ in res:  # the profiler reports only after every row has been pulled
            pass
        summary = res.consume()
    hits, rows = 0, 0

    def walk(op: dict[str, Any]) -> None:
        nonlocal hits
        hits += int(op.get("dbHits", 0))
        for c in op.get("children", []):
            walk(c)

    plan = summary.profile or {}
    walk(plan)
    rows = int(plan.get("rows", 0))
    return {"dbHits": hits, "rows": rows}


def timed(
    fn: Callable[[Driver, str], dict[str, Any]], drv: Driver, case_id: str
) -> tuple[float, dict[str, Any]]:
    out: dict[str, Any] = {}
    for _ in range(WARM):
        out = fn(drv, case_id)
    times = []
    for _ in range(RUNS):
        t0 = time.perf_counter()
        out = fn(drv, case_id)
        times.append(time.perf_counter() - t0)
    return statistics.median(times) * 1000, out


def main() -> None:
    model = e2.LearnedModel.load(e2.MODELS_DIR)
    items = e2.take(N, SEED)
    pis = [e2.to_pair_item(i) for i in items]
    groups: dict[str, list[int]] = {}
    for k, it in enumerate(items):
        groups.setdefault(e2.group_of(it), []).append(k)
    cand: list[tuple[int, int]] = []
    for g in groups.values():
        sub = [pis[k] for k in g]
        cand += [(g[a], g[b]) for (a, b) in e2.candidates(sub, time_bucket_s=e2.TIME_BUCKET_S)]
    p = e2.score(model, pis, cand)
    pred = e2.decide(p, model.op)
    case_id = f"profile-synthetic-{N}"
    suggestions = [
        {
            "id": f"s-{k}",
            "aId": items[i].evidence_id,
            "bId": items[j].evidence_id,
            "relation": e2.LABELS[pred[k]],
            "confidence": float(p[k, pred[k]]),
            "status": "SUGGESTED",
            "engine": "xgb",
            "modelVersion": model.meta["version"],
            "reasons": [],
        }
        for k, (i, j) in enumerate(cand)
        if e2.LABELS[pred[k]] != "UNRELATED"
    ]
    rows, _, _ = build(
        {"caseId": case_id, "items": [e2.api_item(i) for i in items], "suggestions": suggestions}
    )
    drv = store.driver_from_env(e2._env_file(), host=True)
    store.ensure_schema(drv)
    store.write_case(drv, case_id, rows)
    try:
        before_ms, old = timed(old_read_case, drv, case_id)
        after_ms, new = timed(new_read_case, drv, case_id)
        same = old == new
        prof_old = profile(drv, OLD_READ, case_id)
        queries = {"READ_ITEMS": store.READ_ITEMS, "READ_OUT": store.READ_OUT, "READ_IN": store.READ_IN}
        prof_new = {q: profile(drv, text, case_id) for q, text in queries.items()}
    finally:
        store.delete_case(drv, case_id)
        drv.close()
    if not same:
        raise SystemExit("the two reads returned different graphs: not recording a result")
    result = {
        "date": datetime.now(UTC).isoformat(timespec="seconds"),
        "n": N,
        "seed": SEED,
        "runs": RUNS,
        "nodes": len(new["nodes"]),
        "edges": len(new["edges"]),
        "sameGraph": same,
        "before": {"query": "undirected", "median_ms": round(before_ms, 1), "profile": prof_old},
        "after": {"query": "items + directed out + in", "median_ms": round(after_ms, 1), "profile": prof_new},
        "speedup": round(before_ms / after_ms, 2),
    }
    (ROOT / "eval" / "results" / "neo4j_case_read.json").write_text(json.dumps(result, indent=2) + "\n")
    new_rows = sum(v["rows"] for v in prof_new.values())
    new_hits = sum(v["dbHits"] for v in prof_new.values())
    before = f"{prof_old['rows']} | {prof_old['dbHits']} | {before_ms:.0f} ms"
    after = f"{new_rows} | {new_hits} | {after_ms:.0f} ms"
    md = [
        "# Neo4j case read: profile before and after",
        "",
        f"Open work plan step 8. Produced by `make neo4j-profile` on {result['date'][:10]}",
        "(dev laptop, Neo4j in Docker; one run, so treat the times as indicative).",
        f"Synthetic case from E2 (generator v2, seed {SEED}): N = {N} items,",
        f"{result['nodes']} graph nodes, {result['edges']} edges. Wall time is the full read into",
        f"the API's graph shape, median of {RUNS} after {WARM} warm-ups. Both reads were checked",
        "to return exactly the same nodes (with their properties) and edges.",
        "",
        "| | Query | Rows | DB hits | Median read |",
        "|---|---|---:|---:|---:|",
        f"| Before | one undirected `(e)-[r]-(n)` from every item | {before} |",
        f"| After | items, then their edges outward, then edges into items | {after} |",
        "",
        f"Speed-up: {result['speedup']}x.",
        "",
        "Why: every relationship the graph writer creates starts at an Evidence node. The undirected pattern",
        "returned each item-to-item edge twice (once from each end) and shipped the far node in full every",
        "time. The directed read returns each edge once and names the far item by id. The indexes were",
        "already in place (`Evidence.caseId`, unique `Evidence.id`) and both plans use them, so no index was",
        "added.",
        "",
    ]
    (ROOT / "docs" / "evaluation" / "neo4j-case-read.md").write_text("\n".join(md))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
