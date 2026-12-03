"""Learned evidence-pair correlation (spec §13.4 C): XGBoost multiclass + isotonic calibration + decision
thresholds + TreeSHAP reasons, saved as a versioned model directory (no pickles).

Training (``fit``):
  1. Inner GroupKFold over *cases* on the training pairs gives out-of-fold raw probabilities.
  2. Per-class isotonic regression (one-vs-rest, then renormalised) is fitted on those out-of-fold scores.
  3. Decision thresholds are chosen on the calibrated out-of-fold scores (operating point: ADR-007).
  4. The booster is refitted on all training pairs.
Groups are case ids: a pair is in a fold only when both of its items are, so no case straddles train
and test.

Explanations use XGBoost's exact TreeSHAP (``pred_contribs``) — the same algorithm as
``shap.TreeExplainer``, without the extra dependency — and are turned into short human reasons."""

from __future__ import annotations

import hashlib
import json
import math
from dataclasses import dataclass, field
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import numpy as np
import xgboost as xgb
from numpy.typing import NDArray
from sklearn.isotonic import IsotonicRegression
from sklearn.model_selection import GroupKFold

from .features import FEATURES, FLAG_FEATURES

LABELS = ("DUPLICATE", "RELATED", "SUPPLEMENTARY", "UNRELATED")
DUP, REL, SUP, UNR = range(4)
Array = NDArray[np.float64]

DEFAULT_PARAMS: dict[str, Any] = {
    "objective": "multi:softprob",
    "num_class": 4,
    "eval_metric": "mlogloss",
    "tree_method": "hist",
    "eta": 0.08,
    "subsample": 0.85,
    "colsample_bytree": 0.85,
    "min_child_weight": 2,
    "lambda": 1.0,
    "nthread": 4,
    "seed": 7,
}
GRID = ({"max_depth": 3, "rounds": 250}, {"max_depth": 5, "rounds": 250}, {"max_depth": 5, "rounds": 500})


@dataclass(frozen=True)
class OperatingPoint:
    """Decision rule over calibrated probabilities, applied in this order (ADR-007)."""

    duplicate_min: float = 0.5
    related_min: float = 0.5
    supplementary_min: float = 0.5
    supplementary_precision_floor: float = 0.75
    floor_met: bool = True


@dataclass
class Dataset:
    x: Array  # (n, len(features)), NaN = missing
    y: NDArray[np.int64]  # label index
    group_a: list[str]  # case (group) of item a
    group_b: list[str]
    features: tuple[str, ...] = FEATURES
    label_source: list[str] = field(default_factory=list)

    def index(self, groups: set[str]) -> list[int]:
        """Rows whose two items both belong to ``groups``."""
        return [
            i
            for i, (a, b) in enumerate(zip(self.group_a, self.group_b, strict=True))
            if a in groups and b in groups
        ]

    def subset(self, groups: set[str]) -> Dataset:
        idx = self.index(groups)
        return Dataset(
            self.x[idx],
            self.y[idx],
            [self.group_a[i] for i in idx],
            [self.group_b[i] for i in idx],
            self.features,
            [self.label_source[i] for i in idx] if self.label_source else [],
        )

    def columns(self, names: tuple[str, ...], flags: bool = True) -> Dataset:
        keep = tuple(n for n in names if flags or n not in FLAG_FEATURES)
        cols = [self.features.index(n) for n in keep]
        x = self.x[:, cols]
        if not flags:
            x = np.nan_to_num(x, nan=0.0)  # ablation: missing treated as zero, no presence flags
        return Dataset(x, self.y, self.group_a, self.group_b, keep, self.label_source)

    @property
    def groups(self) -> list[str]:
        return sorted(set(self.group_a) | set(self.group_b))


def _weights(y: NDArray[np.int64]) -> Array:
    counts = np.bincount(y, minlength=4).astype(float)
    w = np.where(counts > 0, (len(y) / (4 * np.maximum(counts, 1))) ** 0.5, 0.0)  # tempered "balanced"
    return np.asarray(w[y], dtype=np.float64)


def _train(ds: Dataset, depth: int, rounds: int) -> xgb.Booster:
    d = xgb.DMatrix(ds.x, label=ds.y, weight=_weights(ds.y), feature_names=list(ds.features), missing=np.nan)
    return xgb.train({**DEFAULT_PARAMS, "max_depth": depth}, d, num_boost_round=rounds)


def _raw(booster: xgb.Booster, ds: Dataset) -> Array:
    d = xgb.DMatrix(ds.x, feature_names=list(ds.features), missing=np.nan)
    return np.asarray(booster.predict(d), dtype=np.float64)


def _folds(ds: Dataset, k: int) -> list[tuple[set[str], set[str]]]:
    groups = ds.groups
    gkf = GroupKFold(n_splits=min(k, len(groups)))
    out = []
    for tr, te in gkf.split(np.zeros(len(groups)), groups=groups):
        out.append(({groups[i] for i in tr}, {groups[i] for i in te}))
    return out


def _oof(ds: Dataset, depth: int, rounds: int, k: int) -> tuple[Array, NDArray[np.int64]]:
    probs, ys = [], []
    for tr, te in _folds(ds, k):
        test = ds.subset(te)
        if len(test.y) == 0:
            continue
        probs.append(_raw(_train(ds.subset(tr), depth, rounds), test))
        ys.append(test.y)
    return np.vstack(probs), np.concatenate(ys)


def logloss(p: Array, y: NDArray[np.int64]) -> float:
    return float(-np.mean(np.log(np.clip(p[np.arange(len(y)), y], 1e-12, 1))))


@dataclass
class Calibrator:
    """Per-class isotonic maps stored as breakpoints (JSON-serialisable, applied with np.interp)."""

    xs: list[list[float]]
    ys: list[list[float]]

    @classmethod
    def fit(cls, p: Array, y: NDArray[np.int64]) -> Calibrator:
        xs, ys = [], []
        for c in range(4):
            iso = IsotonicRegression(y_min=0.0, y_max=1.0, out_of_bounds="clip").fit(
                p[:, c], (y == c).astype(float)
            )
            xs.append([float(v) for v in iso.X_thresholds_])
            ys.append([float(v) for v in iso.y_thresholds_])
        return cls(xs, ys)

    def apply(self, p: Array) -> Array:
        out = np.column_stack([np.interp(p[:, c], self.xs[c], self.ys[c]) for c in range(4)])
        s = out.sum(axis=1, keepdims=True)
        return np.where(s > 0, out / np.where(s > 0, s, 1), 0.25)


def decide(p: Array, op: OperatingPoint) -> NDArray[np.int64]:
    pred = np.full(len(p), UNR, dtype=np.int64)
    sup = p[:, SUP] >= op.supplementary_min
    rel = p[:, REL] >= op.related_min
    dup = p[:, DUP] >= op.duplicate_min
    pred[sup] = SUP
    pred[rel] = REL
    pred[dup] = DUP
    return pred


def prf(pred: NDArray[np.int64], y: NDArray[np.int64], c: int) -> tuple[float, float, float]:
    tp = int(np.sum((pred == c) & (y == c)))
    fp = int(np.sum((pred == c) & (y != c)))
    fn = int(np.sum((pred != c) & (y == c)))
    p = tp / (tp + fp) if tp + fp else 0.0
    r = tp / (tp + fn) if tp + fn else 0.0
    return p, r, (2 * p * r / (p + r) if p + r else 0.0)


def choose_operating_point(p: Array, y: NDArray[np.int64], floor: float) -> OperatingPoint:
    """Related threshold maximises Related F1; then the Supplementary threshold is the lowest one whose
    Supplementary precision stays ≥ ``floor`` (max recall at the floor). Falls back to max-F1 if no threshold
    reaches the floor, and records that."""
    grid = [round(t, 3) for t in np.arange(0.05, 0.951, 0.025)]
    best_rel = max(
        grid, key=lambda t: prf(decide(p, OperatingPoint(related_min=t, supplementary_min=1.1)), y, REL)[2]
    )
    ok, best_f1 = [], (0.0, 0.5)
    for t in grid:
        pr, rc, f1 = prf(decide(p, OperatingPoint(related_min=best_rel, supplementary_min=t)), y, SUP)
        if pr >= floor and rc > 0:
            ok.append((rc, -t, t))
        best_f1 = max(best_f1, (f1, t))
    if ok:
        return OperatingPoint(0.5, best_rel, max(ok)[2], floor, True)
    return OperatingPoint(0.5, best_rel, best_f1[1], floor, False)


@dataclass
class LearnedModel:
    booster: xgb.Booster
    calibrator: Calibrator
    op: OperatingPoint
    features: tuple[str, ...]
    meta: dict[str, Any] = field(default_factory=dict)

    def proba(self, x: Array) -> Array:
        d = xgb.DMatrix(x, feature_names=list(self.features), missing=np.nan)
        return self.calibrator.apply(np.asarray(self.booster.predict(d), dtype=np.float64))

    def predict(self, x: Array) -> tuple[NDArray[np.int64], Array]:
        p = self.proba(x)
        return decide(p, self.op), p

    def contributions(self, x: Array) -> Array:
        """TreeSHAP contributions, shape (n, 4, n_features + 1) in margin space (last column = bias)."""
        d = xgb.DMatrix(x, feature_names=list(self.features), missing=np.nan)
        return np.asarray(self.booster.predict(d, pred_contribs=True), dtype=np.float64)

    # --- persistence: a model version is a directory ---
    def save(self, root: Path, data_hash: str, metrics: dict[str, Any], label_counts: dict[str, int]) -> Path:
        cal = json.dumps({"xs": self.calibrator.xs, "ys": self.calibrator.ys}, sort_keys=True)
        raw = bytes(self.booster.save_raw("json"))
        model_sha = hashlib.sha256(raw + cal.encode()).hexdigest()
        version = f"corr-{datetime.now(UTC):%Y%m%d}-{model_sha[:8]}"
        out = root / version
        out.mkdir(parents=True, exist_ok=True)
        (out / "model.json").write_bytes(raw)
        (out / "calibration.json").write_text(cal, encoding="utf-8")
        manifest = {
            "version": version,
            "createdAt": datetime.now(UTC).isoformat(timespec="seconds"),
            "engine": "xgboost-multiclass+isotonic",
            "xgboostVersion": xgb.__version__,
            "labels": list(LABELS),
            "features": list(self.features),
            "operatingPoint": self.op.__dict__,
            "params": self.meta.get("params", {}),
            "modelSha256": model_sha,
            "dataSnapshotSha256": data_hash,
            "labelSources": label_counts,
            "metrics": metrics,
        }
        (out / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
        (root / "CURRENT").write_text(version + "\n", encoding="utf-8")
        return out

    @classmethod
    def load(cls, root: Path, version: str | None = None) -> LearnedModel:
        version = version or (root / "CURRENT").read_text(encoding="utf-8").strip()
        d = root / version
        manifest = json.loads((d / "manifest.json").read_text(encoding="utf-8"))
        raw = (d / "model.json").read_bytes()
        cal_text = (d / "calibration.json").read_text(encoding="utf-8")
        if hashlib.sha256(raw + cal_text.encode()).hexdigest() != manifest["modelSha256"]:
            raise ValueError(f"correlation model {version}: files do not match the manifest hash")
        booster = xgb.Booster()
        booster.load_model(bytearray(raw))
        cal = json.loads(cal_text)
        op = OperatingPoint(**manifest["operatingPoint"])
        return cls(booster, Calibrator(cal["xs"], cal["ys"]), op, tuple(manifest["features"]), manifest)


def fit(
    ds: Dataset, floor: float = 0.75, inner_k: int = 4, grid: tuple[dict[str, int], ...] = GRID
) -> LearnedModel:
    """Grouped-CV model selection (lowest out-of-fold log loss), calibration and operating point on the
    out-of-fold scores, then a final fit on all of ``ds``."""
    scored = []
    for g in grid:
        p, y = _oof(ds, g["max_depth"], g["rounds"], inner_k)
        scored.append((logloss(p, y), g, p, y))
    _, best, p, y = min(scored, key=lambda s: s[0])
    cal = Calibrator.fit(p, y)
    op = choose_operating_point(cal.apply(p), y, floor)
    booster = _train(ds, best["max_depth"], best["rounds"])
    return LearnedModel(booster, cal, op, ds.features, {"params": {**DEFAULT_PARAMS, **best}})


def data_hash(ds: Dataset) -> str:
    h = hashlib.sha256()
    h.update(json.dumps(list(ds.features)).encode())
    h.update(np.ascontiguousarray(np.nan_to_num(ds.x, nan=-1.0)).tobytes())
    h.update(ds.y.astype(np.int64).tobytes())
    return h.hexdigest()


# --- human-readable reasons ---------------------------------------------------------------------------------


def _fmt_dt(s: float) -> str:
    if s < 90:
        return f"{s:.0f} s"
    if s < 5400:
        return f"{s / 60:.0f} min"
    if s < 172800:
        return f"{s / 3600:.1f} h"
    return f"{s / 86400:.0f} days"


def _fmt_m(m: float) -> str:
    return f"{m:.0f} m" if m < 1000 else f"{m / 1000:.1f} km"


def describe(name: str, value: float, row: dict[str, float]) -> str | None:
    """Plain wording for one feature value; None when the feature is not worth a reason on its own."""
    missing = value is None or (isinstance(value, float) and math.isnan(value))
    match name:
        case "dt_s" | "log_dt":
            return "No capture time on one item (missing)" if missing else f"Δt = {_fmt_dt(row['dt_s'])}"
        case "same_day":
            return None if missing else ("Same day" if value else "Different days")
        case "dist_m" | "log_dist":
            return "No location on one item (missing)" if missing else f"Distance {_fmt_m(row['dist_m'])}"
        case "same_gh6" | "same_gh7":
            return (
                None
                if missing
                else (
                    "Same ~150 m cell"
                    if value and name == "same_gh7"
                    else "Same ~1 km cell"
                    if value
                    else "Different map cells"
                )
            )
        case "same_device":
            return (
                "Device unknown on one item (missing)"
                if missing
                else ("Same device" if value else "Different devices")
            )
        case "same_user":
            return (
                "Collector unknown on one item (missing)"
                if missing
                else ("Same collector" if value else "Different collectors")
            )
        case "same_hash":
            return "Identical file hash" if value else None
        case "phash_ham":
            return None if missing else f"Image similarity: pHash distance {value:.0f}/64"
        case "text_cos":
            return None if missing else f"Text overlap {value:.2f}"
        case "shared_entities" | "shared_plate" | "shared_phone":
            if missing:
                return None
            kind, kinds = {
                "shared_plate": ("vehicle number", "vehicle numbers"),
                "shared_phone": ("phone/UPI/IMEI", "phones/UPI ids/IMEIs"),
            }.get(name, ("extracted entity", "extracted entities"))
            return f"{value:.0f} shared {kind if value == 1 else kinds}" if value else f"No shared {kind}"
        case "obj_jaccard":
            return None if missing else f"Detected objects overlap {value:.2f}"
        case "ts_both" | "loc_both" | "device_both" | "user_both":
            return (
                None
                if value
                else describe(
                    {
                        "ts_both": "dt_s",
                        "loc_both": "dist_m",
                        "device_both": "same_device",
                        "user_both": "same_user",
                    }[name],
                    math.nan,
                    row,
                )
            )
        case _ if name.startswith("media_"):
            return f"Media pair {name[6:]}" if value else None
    return None


def reasons(
    row: dict[str, float], contrib: Array, features: tuple[str, ...], cls: int, k: int = 4
) -> list[dict[str, Any]]:
    """Top-k signed contributions toward class ``cls`` as {text, weight, feature}; one reason per wording."""
    order = np.argsort(-np.abs(contrib[cls, :-1]))
    out: list[dict[str, Any]] = []
    seen: set[str] = set()
    for i in order:
        w = float(contrib[cls, i])
        if abs(w) < 0.02:
            break
        name = features[i]
        text = describe(name, row.get(name, math.nan), row)
        if not text or text in seen:
            continue
        seen.add(text)
        out.append(
            {
                "feature": name,
                "text": text,
                "weight": round(w, 3),
                "label": f"{text} ({w:+.2f} toward {LABELS[cls].title()})",
            }
        )
        if len(out) == k:
            break
    return out
