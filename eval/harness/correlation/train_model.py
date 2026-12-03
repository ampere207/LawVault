"""Train and register a correlation model version (`make correlation-train` / `make retrain`).

Training data = synthetic generator v2 (`paper` profile, its own seed, separate from the E1 evaluation seed) plus,
when the API is reachable, investigator review labels (label_source = INVESTIGATOR, grouped by their case).
Retraining is manual and versioned (spec §13.4 C): every run writes services/ai/models/correlation/<version>/ with
the data snapshot hash, label provenance and out-of-fold metrics, then points CURRENT at it.
"""

from __future__ import annotations

import argparse
import os
import sys
from collections import Counter

import numpy as np
from dataset import ROOT, build, gen

sys.path.insert(0, str(ROOT / "services" / "ai"))
from lawvault_ai.content.worker import _env_file
from lawvault_ai.correlation.features import FEATURES
from lawvault_ai.correlation.learned import LABELS, Dataset, _oof, data_hash, decide, fit, prf
from lawvault_ai.correlation.service import MODELS_DIR, CorrelationApi

FLOOR = 0.75  # ADR-007


def investigator_rows() -> Dataset | None:
    env = _env_file()
    token = os.environ.get("AI_SERVICE_TOKEN") or env.get("AI_SERVICE_TOKEN")
    if not token:
        return None
    try:
        labels = CorrelationApi(os.environ.get("LV_API_URL", "http://127.0.0.1:3000/api/v1"), token).labels()
    except Exception as e:
        print(f"investigator labels not fetched ({type(e).__name__}); training on synthetic labels only")
        return None
    if not labels:
        return None
    x = np.asarray(
        [
            [np.nan if r["features"].get(f) is None else float(r["features"][f]) for f in FEATURES]
            for r in labels
        ],
        dtype=np.float64,
    )
    y = np.asarray([LABELS.index(r["label"]) for r in labels], dtype=np.int64)
    groups = [f"case:{r['caseId']}" for r in labels]
    return Dataset(x, y, groups, groups, FEATURES, ["INVESTIGATOR"] * len(y))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, default=11)
    ap.add_argument("--cases-per-template", type=int, default=12)
    args = ap.parse_args()
    items = gen.generate(seed=args.seed, profile="paper", cases_per_template=args.cases_per_template)
    ds, _ = build(items)
    human = investigator_rows()
    if human is not None:
        ds = Dataset(
            np.vstack([ds.x, human.x]),
            np.concatenate([ds.y, human.y]),
            ds.group_a + human.group_a,
            ds.group_b + human.group_b,
            FEATURES,
            ds.label_source + human.label_source,
        )
    counts = dict(Counter(ds.label_source))
    print(f"training on {len(ds.y)} pairs: {counts}")
    model = fit(ds, floor=FLOOR)
    # Out-of-fold quality of the chosen settings, for the manifest (not a test result: E1 is the evaluation).
    p, y = _oof(ds, int(model.meta["params"]["max_depth"]), int(model.meta["params"]["rounds"]), 4)
    pred = decide(model.calibrator.apply(p), model.op)
    metrics = {
        c: dict(zip(("precision", "recall", "f1"), prf(pred, y, i), strict=True))
        for i, c in enumerate(LABELS)
    }
    out = model.save(MODELS_DIR, data_hash(ds), {"outOfFold": metrics, "pairs": len(ds.y)}, counts)
    print(
        f"registered {out.name} (CURRENT) — Supplementary OOF P/R "
        f"{metrics['SUPPLEMENTARY']['precision']:.2f}/{metrics['SUPPLEMENTARY']['recall']:.2f}"
    )


if __name__ == "__main__":
    main()
