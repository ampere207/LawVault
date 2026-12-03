"""E1: BlockFECS baseline vs learned correlation on the same pairs, grouped by case (spec §13.4, §22.1).

    make eval-e1     (= cd services/ai && uv run --inexact --group correlation python ../../eval/harness/correlation/run_learned.py)

Outer 5-fold GroupKFold over cases. In each fold every model (and the baseline) is scored on the pairs whose two
items are both in the test cases; models are fitted (grid, calibration, thresholds) on the training cases only.
Variants: learned metadata-only, learned metadata+content, and the ablation without missing-field flags.
"""

from __future__ import annotations

import argparse
import json
import time
from pathlib import Path
from typing import Any

import matplotlib as mpl

mpl.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from dataset import ROOT, build, gen, to_meta

from lawvault_ai.correlation.baseline_blockfecs import BaselineConfig, classify
from lawvault_ai.correlation.features import FEATURES, METADATA_FEATURES
from lawvault_ai.correlation.learned import (
    LABELS,
    Dataset,
    LearnedModel,
    _folds,
    fit,
    prf,
    reasons,
)

FLOOR = 0.75  # ADR-007: Supplementary precision floor, fixed before this evaluation was run
VARIANTS = {
    "learned-metadata": (METADATA_FEATURES, True),
    "learned-full": (FEATURES, True),
    "ablation-no-missing-flags": (FEATURES, False),
}


def metrics(pred: np.ndarray, y: np.ndarray) -> dict[str, Any]:
    per = {}
    for c, name in enumerate(LABELS):
        p, r, f1 = prf(pred, y, c)
        per[name] = {"precision": p, "recall": r, "f1": f1, "support": int(np.sum(y == c))}
    conf = {LABELS[t]: {LABELS[p]: int(np.sum((y == t) & (pred == p))) for p in range(4)} for t in range(4)}
    return {
        "per_class": per,
        "macro_f1": float(np.mean([v["f1"] for v in per.values()])),
        "accuracy": float(np.mean(pred == y)),
        "confusion": conf,
        "pairs": len(y),
    }


def ece(p: np.ndarray, y: np.ndarray, bins: int = 10) -> tuple[float, list[tuple[float, float, int]]]:
    conf, hit = p.max(axis=1), (p.argmax(axis=1) == y).astype(float)
    edges = np.linspace(0, 1, bins + 1)
    total, curve = 0.0, []
    for lo, hi in zip(edges[:-1], edges[1:], strict=True):
        m = (conf > lo) & (conf <= hi)
        if m.any():
            total += m.mean() * abs(conf[m].mean() - hit[m].mean())
            curve.append((float(conf[m].mean()), float(hit[m].mean()), int(m.sum())))
    return float(total), curve


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--cases-per-template", type=int, default=10)
    ap.add_argument("--folds", type=int, default=5)
    args = ap.parse_args()

    items = gen.generate(seed=args.seed, profile="paper", cases_per_template=args.cases_per_template)
    t0 = time.perf_counter()
    ds, idx = build(items)
    feat_us = (time.perf_counter() - t0) / len(ds.y) * 1e6
    cfg = BaselineConfig.load()
    metas = [to_meta(i) for i in items]

    keep: list[int] = []
    preds: dict[str, list[np.ndarray]] = {k: [] for k in ["baseline", *VARIANTS]}
    probs: dict[str, list[np.ndarray]] = {k: [] for k in VARIANTS}
    raw_full: list[np.ndarray] = []
    ops: dict[str, list[dict[str, Any]]] = {k: [] for k in VARIANTS}
    fp_examples: list[dict[str, Any]] = []
    predict_us: list[float] = []
    for f, (train_g, test_g) in enumerate(_folds(ds, args.folds)):
        test_rows = ds.index(test_g)
        keep += test_rows
        preds["baseline"].append(
            np.asarray(
                [
                    LABELS.index(classify(metas[idx[r][0]], metas[idx[r][1]], cfg).relation.value)
                    for r in test_rows
                ]
            )
        )
        for name, (cols, flags) in VARIANTS.items():
            view = ds.columns(cols, flags)
            model = fit(view.subset(train_g), floor=FLOOR)
            test = view.subset(test_g)
            s = time.perf_counter()
            pred, p = model.predict(test.x)
            predict_us.append((time.perf_counter() - s) / len(test.y) * 1e6)
            preds[name].append(pred)
            probs[name].append(p)
            ops[name].append(model.op.__dict__ | {"params": model.meta["params"]})
            if name == "learned-full":
                import xgboost as xgb

                raw_full.append(
                    np.asarray(
                        model.booster.predict(xgb.DMatrix(test.x, feature_names=list(test.features))),
                        dtype=np.float64,
                    )
                )
                fp_examples += false_positives(model, test, pred, p, [idx[r] for r in test_rows], items, f)
        print(f"fold {f + 1}/{args.folds}: {len(test_rows)} test pairs")

    y = ds.y[keep]
    results: dict[str, Any] = {
        "seed": args.seed,
        "items": len(items),
        "cases": len(ds.groups),
        "pairs_scored": len(y),
        "class_balance": {LABELS[c]: int(np.sum(y == c)) for c in range(4)},
        "precision_floor": FLOOR,
        "feature_us_per_pair": feat_us,
        "predict_us_per_pair": float(np.mean(predict_us)),
        "variants": {},
    }
    for name, pl in preds.items():
        m = metrics(np.concatenate(pl), y)
        if name in probs:
            p = np.vstack(probs[name])
            m["ece"], m["reliability"] = ece(p, y)
            m["operating_points"] = ops[name]
        results["variants"][name] = m
    results["variants"]["learned-full"]["ece_uncalibrated"], rel_raw = ece(np.vstack(raw_full), y)
    results["false_positive_examples"] = sorted(fp_examples, key=lambda e: -e["confidence"])[:6]

    base, full = results["variants"]["baseline"], results["variants"]["learned-full"]
    results["success"] = {
        "supplementary_recall_above_baseline": full["per_class"]["SUPPLEMENTARY"]["recall"]
        > base["per_class"]["SUPPLEMENTARY"]["recall"],
        "supplementary_precision_at_floor": full["per_class"]["SUPPLEMENTARY"]["precision"] >= FLOOR,
        "no_duplicate_regression": full["per_class"]["DUPLICATE"]["f1"]
        >= base["per_class"]["DUPLICATE"]["f1"],
        "no_related_regression": full["per_class"]["RELATED"]["f1"] >= base["per_class"]["RELATED"]["f1"],
    }

    out = ROOT / "eval" / "results" / f"e1_learned_seed{args.seed}.json"
    out.write_text(json.dumps(results, indent=2), encoding="utf-8")
    fig = ROOT / "docs" / "evaluation" / "e1-reliability.png"
    plot(results, rel_raw, fig)
    report = ROOT / "docs" / "evaluation" / "E1-learned-correlation.md"
    report.write_text(render(results, args), encoding="utf-8")
    for name, m in results["variants"].items():
        s = m["per_class"]["SUPPLEMENTARY"]
        print(f"{name:28s} macro-F1 {m['macro_f1']:.3f}  Supp P/R {s['precision']:.2f}/{s['recall']:.2f}")
    print("success:", results["success"])
    print(f"report -> {report.relative_to(ROOT)}")


def false_positives(
    model: LearnedModel,
    test: Dataset,
    pred: np.ndarray,
    p: np.ndarray,
    pairs: list[tuple[int, int]],
    items: list[gen.Item],
    fold: int,
) -> list[dict[str, Any]]:
    wrong = [i for i in range(len(pred)) if pred[i] != test.y[i] and pred[i] != LABELS.index("UNRELATED")]
    wrong = sorted(wrong, key=lambda i: -p[i, pred[i]])[:3]
    if not wrong:
        return []
    contrib = model.contributions(test.x[wrong])
    out = []
    for k, i in enumerate(wrong):
        a, b = items[pairs[i][0]], items[pairs[i][1]]
        row = dict(zip(test.features, test.x[i].tolist(), strict=True))
        out.append(
            {
                "fold": fold + 1,
                "a": a.evidence_id,
                "b": b.evidence_id,
                "truth": LABELS[test.y[i]],
                "predicted": LABELS[pred[i]],
                "confidence": float(p[i, pred[i]]),
                "why_wrong": f"{a.case_id}/{a.phase}/{a.source_id} vs {b.case_id}/{b.phase}/{b.source_id}",
                "reasons": [r["label"] for r in reasons(row, contrib[k], test.features, int(pred[i]))],
            }
        )
    return out


def plot(results: dict[str, Any], rel_raw: list[tuple[float, float, int]], path: Path) -> None:
    fig, ax = plt.subplots(figsize=(5, 5), dpi=120)
    ax.plot([0, 1], [0, 1], color="#999", lw=1, ls="--", label="perfect")
    series = [
        ("learned-full", results["variants"]["learned-full"]["reliability"], "#1f5f8b"),
        ("learned-metadata", results["variants"]["learned-metadata"]["reliability"], "#b07d2b"),
        ("learned-full, before calibration", rel_raw, "#a33"),
    ]
    for label, curve, color in series:
        xs, ys = [c[0] for c in curve], [c[1] for c in curve]
        ax.plot(xs, ys, marker="o", color=color, label=label)
    ax.set_xlabel("confidence (top class)")
    ax.set_ylabel("accuracy")
    ax.set_title("E1 reliability (all outer test folds)")
    ax.legend(loc="lower right", fontsize=8)
    fig.tight_layout()
    fig.savefig(path)


def render(r: dict[str, Any], args: argparse.Namespace) -> str:
    names = ["baseline", *VARIANTS]

    def cell(n: str, c: str, k: str) -> str:
        return f"{r['variants'][n]['per_class'][c][k]:.2f}"

    rows = [
        "| Model | " + " | ".join(f"{c.title()} P / R / F1" for c in LABELS) + " | Macro-F1 | ECE |",
        "|---" * (len(LABELS) + 3) + "|",
    ]
    for n in names:
        v = r["variants"][n]
        rows.append(
            f"| {n} | "
            + " | ".join(
                f"{cell(n, c, 'precision')} / {cell(n, c, 'recall')} / {cell(n, c, 'f1')}" for c in LABELS
            )
            + f" | **{v['macro_f1']:.2f}** | {v['ece']:.3f} |"
            if "ece" in v
            else f"| {n} | "
            + " | ".join(
                f"{cell(n, c, 'precision')} / {cell(n, c, 'recall')} / {cell(n, c, 'f1')}" for c in LABELS
            )
            + f" | **{v['macro_f1']:.2f}** | — |"
        )

    def confusion(n: str) -> str:
        c = r["variants"][n]["confusion"]
        lines = ["| true \\ predicted | " + " | ".join(x.title() for x in LABELS) + " |", "|---" * 5 + "|"]
        lines += [f"| {t.title()} | " + " | ".join(str(c[t][p]) for p in LABELS) + " |" for t in LABELS]
        return "\n".join(lines)

    ops = r["variants"]["learned-full"]["operating_points"]
    op_rows = "\n".join(
        f"| {i + 1} | {o['params']['max_depth']} / {o['params']['rounds']} | {o['related_min']:.3f} | "
        f"{o['supplementary_min']:.3f} | {'yes' if o['floor_met'] else 'no'} |"
        for i, o in enumerate(ops)
    )
    fps = "\n".join(
        f"- {e['a']} ↔ {e['b']}: predicted **{e['predicted'].title()}** ({e['confidence']:.2f}), truth "
        f"{e['truth'].title()} — {e['why_wrong']}. Reasons: {'; '.join(e['reasons'])}"
        for e in r["false_positive_examples"]
    )
    ok = r["success"]
    verdict = "met" if all(ok.values()) else "NOT met"
    fsup = r["variants"]["learned-full"]["per_class"]["SUPPLEMENTARY"]
    bsup = r["variants"]["baseline"]["per_class"]["SUPPLEMENTARY"]
    bal = ", ".join(f"{k.title()} {v}" for k, v in r["class_balance"].items())
    return f"""# E1 — Learned correlation vs the BlockFECS baseline

_Generated by `make eval-e1` (seed {r["seed"]}, {args.cases_per_template} cases per template, {args.folds}-fold GroupKFold by
case). Do not edit by hand._

## Set-up

- **Data:** synthetic generator v2, `paper` noise profile (BlockFECS §3.1.1 stress tests; see
  `E1-baseline-blockfecs.md`), {r["items"]} items in {r["cases"]} cases. v2 adds *simulated* content-analysis outputs
  (entities, objects, OCR/transcript tokens, pHash) with missed mentions, OCR corruption, template-wide shared
  entities and look-alike decoy backgrounds; metadata is identical to v1. Labels come from how items were generated.
- **Scored pairs:** {r["pairs_scored"]} (pairs whose two items are in the same outer test fold; every model and the
  baseline see exactly these). Class balance: {bal}. Label provenance: synthetic only (no investigator labels yet).
- **Leakage control:** folds are by case (a decoy goes with the case it was planted beside); model selection,
  isotonic calibration and thresholds use inner grouped CV on the training cases only. Same-case is not a feature.
- **Learned model:** XGBoost `multi:softprob`, tempered class weights, grid (depth/rounds) by out-of-fold log loss,
  per-class isotonic calibration, decision order Duplicate ≥ 0.5 → Related ≥ τ_R (max Related F1) → Supplementary
  ≥ τ_S (max recall with precision ≥ {r["precision_floor"]}, ADR-007) → Unrelated.

## Results (all outer test folds)

{chr(10).join(rows)}

**Success criteria (ADR-007, fixed before this run): {verdict}.**

| Criterion | Result |
|---|---|
| Supplementary recall above baseline | {ok["supplementary_recall_above_baseline"]} ({fsup["recall"]:.3f} vs {bsup["recall"]:.3f}) |
| Supplementary precision ≥ {r["precision_floor"]} | {ok["supplementary_precision_at_floor"]} ({fsup["precision"]:.4f}) |
| No Duplicate regression (F1) | {ok["no_duplicate_regression"]} |
| No Related regression (F1) | {ok["no_related_regression"]} |

Thresholds are chosen on validation folds only; on the test folds precision can land either side of the floor. The
result is reported as measured — thresholds were not re-tuned on test data.

### Confusion — baseline

{confusion("baseline")}

### Confusion — learned (metadata + content)

{confusion("learned-full")}

### Calibration

ECE (10 bins, top-class confidence): learned-full {r["variants"]["learned-full"]["ece"]:.3f} after isotonic
calibration vs {r["variants"]["learned-full"]["ece_uncalibrated"]:.3f} before; learned-metadata
{r["variants"]["learned-metadata"]["ece"]:.3f}.

![Reliability diagram](e1-reliability.png)

### Operating points per fold (learned-full)

| Fold | depth / rounds | τ Related | τ Supplementary | floor met on validation |
|---|---|---|---|---|
{op_rows}

### Highest-confidence false links (learned-full)

{fps}

### Latency

Feature extraction {r["feature_us_per_pair"]:.1f} µs per pair (pure Python); calibrated prediction
{r["predict_us_per_pair"]:.1f} µs per pair (batched, 4 threads).

## Reading the numbers

- The baseline's fixed weights only see metadata agreement inside 3 min / 30 m, so links between different sources
  or later phases of the same incident (Supplementary) are mostly missed; the learned model combines graded
  distances, missingness and content overlap (shared plates/phones, text, pHash) to recover many of them.
- Metadata-only vs metadata + content isolates what the P2.3 signals add; the no-flags ablation shows the cost of
  treating missing values as zero.
- Label rule artefact (P1.7 generator): two items of the *same* follow-up source (same device and collector, a
  few seconds apart) are labelled Supplementary, not Related — Related is reserved for the core moment. Several of
  the highest-confidence "false" Related links above are such pairs; the model's answer is arguably right. The rule
  is kept unchanged so the baseline and learned numbers stay comparable with the P1.7 report.
- Content signals are simulated (stand-ins for P2.3 output); results on real case data need investigator-reviewed
  labels, which the review queue now collects (`label_source = INVESTIGATOR`, kept separate from synthetic labels).
"""


if __name__ == "__main__":
    main()
