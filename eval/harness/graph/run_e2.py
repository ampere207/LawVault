"""E2: does candidate retrieval + graph scale better than all-pairs? (spec §13.5, §22.1)

    make eval-e2

For N = 10, 100, 500, 1000, 2000 synthetic items (generator v2, `paper` profile, whole cases in generation order):
candidate reduction ratio and true-pair recall retained, end-to-end scoring time (features + calibrated model),
peak memory, and Neo4j write / read latency for the resulting graph (one synthetic case per N, removed afterwards).
All-pairs timing is measured up to 500 items and extrapolated per pair beyond that (marked).
"""

from __future__ import annotations

import argparse
import json
import statistics
import sys
import time
import tracemalloc
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "eval" / "harness" / "correlation"))
sys.path.insert(0, str(ROOT / "services" / "ai"))

import numpy as np  # noqa: E402
from dataset import gen, group_of, to_pair_item  # noqa: E402
from lawvault_ai.content.worker import _env_file  # noqa: E402
from lawvault_ai.correlation.features import pair_features, vector  # noqa: E402
from lawvault_ai.correlation.learned import LABELS, LearnedModel, decide  # noqa: E402
from lawvault_ai.correlation.service import MODELS_DIR  # noqa: E402
from lawvault_ai.graph.build import build  # noqa: E402
from lawvault_ai.graph.candidates import TIME_BUCKET_S, candidates  # noqa: E402
from lawvault_ai.graph.store import delete_case, driver_from_env, ensure_schema, read_case, write_case  # noqa: E402

SIZES = (10, 100, 500, 1000, 2000)
WIDE_BUCKET_S = 1800  # sensitivity: the spec example window (±30-60 min) instead of the ±4-8 h default
ALL_PAIRS_MEASURED_MAX = 500


def take(n: int, seed: int) -> list[gen.Item]:
    items = gen.generate(seed=seed, profile="paper", cases_per_template=60)
    out: list[gen.Item] = []
    for it in items:  # generation order keeps a case's items together (duplicates come last)
        if len(out) == n:
            break
        out.append(it)
    return out


def score(model: LearnedModel, pis: list[Any], pairs: list[tuple[int, int]]) -> np.ndarray:
    if not pairs:
        return np.zeros((0, 4))
    x = np.asarray([vector(pair_features(pis[i], pis[j]), model.features) for i, j in pairs])
    return model.proba(x)


def api_item(it: gen.Item) -> dict[str, Any]:
    """Generator item in the API's internal-items shape (what the worker sees in production)."""
    ents = [
        {"type": {"PLATE": "VEHICLE_NUMBER", "PHONE": "PHONE", "UPI": "UPI_ID"}[e.split(":", 1)[0]],
         "normalized": e.split(":", 1)[1], "source": "SIMULATED"}
        for e in it.entities
    ]
    extracted: list[dict[str, Any]] = [{"kind": "ENTITIES", "text": None, "content": {"entities": ents},
                                        "runId": "synthetic"}]
    if it.phash:
        extracted.append({"kind": "PHASH", "text": None, "content": {"phash": it.phash}, "runId": "synthetic"})
    if it.objects:
        extracted.append({"kind": "OBJECTS", "text": None, "content": {"counts": dict.fromkeys(it.objects, 1)}})
    if it.text:
        extracted.append({"kind": "OCR_TEXT", "text": it.text, "content": {}})
    return {
        "id": it.evidence_id, "code": it.evidence_id, "title": it.template, "mediaType": it.media_type.upper(),
        "sha256": it.file_hash, "capturedAt": it.timestamp, "lat": it.lat, "lon": it.lon, "deviceId": it.device_id,
        "collectorId": it.user_id, "collectorName": it.user_id, "locationSource": "GPS", "accuracyM": 5.0,
        "extracted": extracted, "derivatives": [],
    }


def run_size(n: int, seed: int, model: LearnedModel, drv: Any) -> dict[str, Any]:
    items = take(n, seed)
    groups: dict[str, list[int]] = {}
    for k, it in enumerate(items):
        groups.setdefault(group_of(it), []).append(k)
    pis = [to_pair_item(i) for i in items]
    total = n * (n - 1) // 2
    case_pairs = sum(len(g) * (len(g) - 1) // 2 for g in groups.values())
    true = {(i, j) for i in range(n) for j in range(i + 1, n) if gen.true_label(items[i], items[j]) != "UNRELATED"}

    def retrieve(bucket_s: int) -> list[tuple[int, int]]:
        out: list[tuple[int, int]] = []
        for g in groups.values():
            sub = [pis[k] for k in g]
            out += [(g[a], g[b]) for (a, b) in candidates(sub, time_bucket_s=bucket_s)]
        return out

    t0 = time.perf_counter()
    cand = retrieve(TIME_BUCKET_S)
    t_retrieval = time.perf_counter() - t0
    p = score(model, pis, cand)
    t_cand = time.perf_counter() - t0
    tracemalloc.start()  # memory in a separate pass: tracing slows Python down several-fold
    score(model, pis, retrieve(TIME_BUCKET_S))
    _, peak_cand = tracemalloc.get_traced_memory()
    tracemalloc.stop()
    kept = len(true & set(cand))
    pred = decide(p, model.op) if len(p) else np.zeros(0, dtype=int)
    found = {cand[k] for k in range(len(cand)) if LABELS[pred[k]] != "UNRELATED"}
    wide = retrieve(WIDE_BUCKET_S)
    pw = score(model, pis, wide)
    predw = decide(pw, model.op) if len(pw) else np.zeros(0, dtype=int)
    found_w = {wide[k] for k in range(len(wide)) if LABELS[predw[k]] != "UNRELATED"}

    n_feat = len(model.features)
    peak_all = total * n_feat * 8  # lower bound: the float64 feature matrix alone
    if n <= ALL_PAIRS_MEASURED_MAX:
        t0 = time.perf_counter()
        allp = [(i, j) for i in range(n) for j in range(i + 1, n)]
        pa = score(model, pis, allp)
        t_all = time.perf_counter() - t0
        preda = decide(pa, model.op)
        found_all = {allp[k] for k in range(len(allp)) if LABELS[preda[k]] != "UNRELATED"}
        all_measured = True
        recall_all = len(true & found_all) / len(true) if true else 1.0
    else:
        sample = [(i, j) for i in range(300) for j in range(i + 1, 300)]
        t0 = time.perf_counter()
        score(model, pis, sample)
        per = (time.perf_counter() - t0) / len(sample)
        t_all = per * total
        all_measured = False
        recall_all = None

    # Graph: one synthetic case holding the N items, with the suggestions the model makes on candidates.
    neo: dict[str, Any] = {}
    if drv is not None:
        case_id = f"e2-synthetic-{n}"
        suggestions = [
            {"id": f"s-{k}", "aId": items[i].evidence_id, "bId": items[j].evidence_id, "relation": LABELS[pred[k]],
             "confidence": float(p[k, pred[k]]), "status": "SUGGESTED", "engine": "xgb",
             "modelVersion": model.meta["version"], "reasons": []}
            for k, (i, j) in enumerate(cand) if LABELS[pred[k]] != "UNRELATED"
        ]
        t0 = time.perf_counter()
        rows, membership, chains = build({"caseId": case_id, "items": [api_item(i) for i in items],
                                          "suggestions": suggestions})
        t_build = time.perf_counter() - t0
        t0 = time.perf_counter()
        write_case(drv, case_id, rows)
        t_write = time.perf_counter() - t0
        reads = []
        for _ in range(7):
            t0 = time.perf_counter()
            g = read_case(drv, case_id)
            reads.append(time.perf_counter() - t0)
        delete_case(drv, case_id)
        neo = {
            "build_s": t_build, "write_s": t_write, "read_median_ms": statistics.median(reads) * 1000,
            "nodes": len(g["nodes"]), "edges": len(g["edges"]), "communities": len(set(membership.values())),
            "chains": len(chains),
        }
    return {
        "n": n, "cases": len(groups), "all_pairs": total, "same_case_pairs": case_pairs, "candidates": len(cand),
        "reduction_vs_all": 1 - len(cand) / total if total else 0.0,
        "reduction_vs_case": 1 - len(cand) / case_pairs if case_pairs else 0.0,
        "true_pairs": len(true), "true_pair_recall_retained": kept / len(true) if true else 1.0,
        "links_found_candidates": len(true & found) / len(true) if true else 1.0,
        "links_found_all_pairs": recall_all,
        "narrow_window": {
            "candidates": len(wide),
            "reduction_vs_all": 1 - len(wide) / total if total else 0.0,
            "true_pair_recall_retained": len(true & set(wide)) / len(true) if true else 1.0,
            "links_found": len(true & found_w) / len(true) if true else 1.0,
        },
        "time_retrieval_s": t_retrieval, "time_candidates_s": t_cand, "time_all_pairs_s": t_all,
        "all_pairs_measured": all_measured, "peak_mem_candidates_mb": peak_cand / 1e6,
        "peak_mem_all_pairs_mb": peak_all / 1e6, "neo4j": neo,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, default=7)
    args = ap.parse_args()
    model = LearnedModel.load(MODELS_DIR)
    try:
        drv = driver_from_env(_env_file(), host=True)
        drv.verify_connectivity()
        ensure_schema(drv)
    except Exception as e:
        print(f"Neo4j not reachable ({e}); graph latency skipped")
        drv = None
    results = [run_size(n, args.seed, model, drv) for n in SIZES]
    for r in results:
        print(f"N={r['n']:5d} candidates {r['candidates']:7d} / {r['all_pairs']:8d} "
              f"(reduction {r['reduction_vs_all']:.4f}), recall retained {r['true_pair_recall_retained']:.3f}, "
              f"{r['time_candidates_s']:.2f}s vs {r['time_all_pairs_s']:.2f}s")
    out = ROOT / "eval" / "results" / f"e2_graph_seed{args.seed}.json"
    out.write_text(json.dumps({"seed": args.seed, "model": model.meta["version"], "sizes": results}, indent=2),
                   encoding="utf-8")
    report = ROOT / "docs" / "evaluation" / "E2-graph-scale.md"
    report.write_text(render(results, args.seed, str(model.meta["version"])), encoding="utf-8")
    print(f"report -> {report.relative_to(ROOT)}")


def render(rs: list[dict[str, Any]], seed: int, version: str) -> str:
    def t(r: dict[str, Any]) -> str:
        return f"{r['time_all_pairs_s']:.2f}" + ("" if r["all_pairs_measured"] else " (extrap.)")

    rows = [
        "| N | cases | all pairs | same-case pairs | candidates | reduction vs all | vs same-case | true-pair recall "
        "retained | time candidates (s) | time all pairs (s) | peak mem cand. / all (MB) |",
        "|---|---|---|---|---|---|---|---|---|---|---|",
    ]
    for r in rs:
        rows.append(
            f"| {r['n']} | {r['cases']} | {r['all_pairs']} | {r['same_case_pairs']} | {r['candidates']} | "
            f"{r['reduction_vs_all']:.4f} | {r['reduction_vs_case']:.3f} | {r['true_pair_recall_retained']:.3f} | "
            f"{r['time_candidates_s']:.2f} | {t(r)} | {r['peak_mem_candidates_mb']:.0f} / "
            f"{r['peak_mem_all_pairs_mb']:.0f} (est.) |"
        )
    neo = ["| N | nodes | edges | communities | chains | build (s) | Neo4j write (s) | Neo4j read median (ms) |",
           "|---|---|---|---|---|---|---|---|"]
    for r in rs:
        g = r["neo4j"]
        if g:
            neo.append(f"| {r['n']} | {g['nodes']} | {g['edges']} | {g['communities']} | {g['chains']} | "
                       f"{g['build_s']:.2f} | {g['write_s']:.2f} | {g['read_median_ms']:.0f} |")
    found = [
        "| N | links found, candidates (±4-8 h, default) | narrow window (±30-60 min): candidates / recall retained / links "
        "found | links found, all pairs |",
        "|---|---|---|---|",
    ]
    for r in rs:
        la, w = r["links_found_all_pairs"], r["narrow_window"]
        found.append(
            f"| {r['n']} | {r['links_found_candidates']:.3f} | {w['candidates']} / "
            f"{w['true_pair_recall_retained']:.3f} / {w['links_found']:.3f} | {'—' if la is None else f'{la:.3f}'} |"
        )
    return f"""# E2 — Candidate retrieval + graph vs all-pairs

_Generated by `make eval-e2` (seed {seed}, correlation model `{version}`). Do not edit by hand._

## Set-up

- Items: synthetic generator v2, `paper` profile, the first N items in generation order (whole cases; decoys
  counted with the case they were planted beside, as in production where they sit in the same case).
- Candidate retrieval (spec §13.5): same case always required, plus at least one shared block — time bucket
  (4-hour buckets ±1, i.e. ±4-8 h; ADR-008), geohash-6 cell or neighbour, extracted entity, device, collector, pHash LSH band (4 × 16 bits) or
  SHA-256. Embedding ANN neighbours are not implemented (no embeddings yet; ADR-008).
- Scoring = feature extraction + calibrated XGBoost on each pair; "links found" = true non-Unrelated pairs the
  model labels as a link. All-pairs time and memory beyond N = {ALL_PAIRS_MEASURED_MAX} are extrapolated from a
  44 850-pair sample (marked). Peak memory for candidates is measured (tracemalloc, separate pass); for all
  pairs it is the float64 feature matrix alone (a lower bound). Pure Python features, one process, laptop CPU.
- Graph: the N items written to Neo4j 5 Community as one case (evidence, devices, people, places, entities,
  SAME_HASH / NEAR_DUPLICATE / TEMPORAL_NEAR over candidates, CORRELATED suggestions, event chains), then read back
  with the API's case query (median of 7) and deleted.

## Candidate reduction and recall

{chr(10).join(rows)}

## Links found (end to end)

{chr(10).join(found)}

## Graph build and Neo4j latency

{chr(10).join(neo)}

## Reading the numbers

- Reduction vs all pairs is dominated by the same-case rule; the blocks then remove most remaining same-case pairs.
- True pairs that share no block (a later phase far away in space and time, with no shared entity, device or
  collector) are not scored at all — the recall-retained column is the price of blocking; the "links found"
  table shows whether that price matters once the model's own misses are counted.
- Every edge written carries `provenance` and a pointer (source field, analysisRunId, suggestionId), checked live
  by `make graph-check`.
"""


if __name__ == "__main__":
    main()
