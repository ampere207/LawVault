"""Insider-threat scoring (spec §13.7, Novelty #12 part 2).

The API extracts one feature row per user per IST day from the audit log and posts the rows
here. An Isolation Forest trained on a deterministic synthetic population of normal user-days
(plus the real history the API sends) scores each row. A row above the threshold is *flagged
for supervisor review* together with the features that sit furthest outside the normal range.
This is a screening signal: it says the access pattern is unusual, never that the person did
anything wrong. Training is deterministic (fixed generator seed and forest seed), so the same
input always gives the same scores; there is no weight file to pin.

Limitations, also returned with every result:
- the normal population is synthetic (generator v2), not measured on a real police unit;
- the threshold is the 99.5th percentile of the training scores, set on synthetic data, not
  validated in the field;
- "reasons" compare each feature with the normal range one at a time; Isolation Forest itself
  has no per-feature attribution, so a flag driven by an unusual *combination* is described by
  its most deviant features.
"""

from __future__ import annotations

from dataclasses import dataclass
from functools import lru_cache
from typing import Any

import numpy as np
from sklearn.ensemble import IsolationForest

GENERATOR_VERSION = "2"
SEED = 20261212
N_SYNTHETIC = 4000
THRESHOLD_QUANTILE = 0.995
MODEL_VERSION = f"insider-iforest-1.1 (generator v{GENERATOR_VERSION}, seed {SEED})"
ENGINE = "insider-iforest"

#: (name, plain-language label, is a ratio). Order is the model's column order.
FEATURES: tuple[tuple[str, str, bool], ...] = (
    ("views", "evidence items viewed", False),
    ("content_reads", "evidence contents opened", False),
    ("downloads", "downloads and exports", False),
    ("distinct_cases", "distinct cases accessed", False),
    ("cross_org", "cross-organisation access attempts", False),
    ("denies", "denied requests", False),
    ("off_hours_ratio", "share of activity between 22:00 and 06:00 IST", True),
    ("sensitive", "sealed or restricted item requests", False),
    ("burst", "most actions in any 10 minutes", False),
    ("new_device", "new devices or IP addresses", False),
)
NAMES = tuple(f[0] for f in FEATURES)
#: Features that describe access to evidence. A day is flagged only if one of these is above its normal range.
ACCESS = frozenset(
    {"views", "content_reads", "downloads", "distinct_cases", "cross_org", "denies", "sensitive"}
)

LIMITATIONS = (
    "Screening signal for supervisor review, not a finding of misconduct. Trained on a "
    "synthetic population of normal user-days (generator v2) plus the unit's recent history; "
    "the threshold (99.5th percentile of training scores) was set on synthetic data and is not "
    "validated on field data. Reasons compare each feature with the normal range one at a time. "
    "Night shifts, investigations that span many cases and new devices can all be legitimate."
)

# Per-profile Poisson means for a normal working day.
_PROFILES: dict[str, tuple[float, float, float, float, float, float, float]] = {
    # name: (share, views, downloads, extra_cases, cross_org, denies, sensitive)
    "field": (0.35, 4.0, 0.1, 0.3, 0.02, 0.4, 0.1),
    "investigator": (0.35, 15.0, 0.5, 1.2, 0.05, 0.5, 0.4),
    "supervisor": (0.15, 10.0, 0.3, 1.5, 0.05, 0.4, 0.8),
    "analyst": (0.10, 8.0, 0.6, 0.8, 0.4, 0.4, 0.3),
    "legal": (0.05, 6.0, 0.4, 0.5, 0.4, 0.3, 0.2),
    "admin": (0.05, 0.0, 0.0, 0.0, 0.0, 0.3, 0.0),
}


def synthetic_normal(n: int = N_SYNTHETIC, seed: int = SEED) -> np.ndarray:
    """Deterministic normal user-days. Columns follow :data:`FEATURES`."""
    rng = np.random.default_rng(seed)
    names = list(_PROFILES)
    shares = np.array([_PROFILES[k][0] for k in names])
    picks = rng.choice(len(names), size=n, p=shares / shares.sum())
    rows = np.zeros((n, len(FEATURES)))
    for i, p in enumerate(picks):
        _, views_m, dl_m, cases_m, xorg_m, deny_m, sens_m = _PROFILES[names[p]]
        views = rng.poisson(views_m)
        reads = rng.binomial(views, 0.5) if views else 0
        downloads = rng.poisson(dl_m)
        cases = 1 + min(rng.poisson(cases_m), max(views - 1, 0))
        xorg = rng.poisson(xorg_m)
        denies = rng.poisson(deny_m)
        if names[p] == "admin":  # administrators work outside cases (users, devices, storage, anchors)
            views, reads, cases = 0, 0, 0
        # v2: 10 % of days are night shifts (22:00 to 06:00, so nearly all activity is off-hours), 10 % are
        # late evenings; the rest have little off-hours activity. v1 had no admin profile and modelled night
        # shifts as ~60 % off-hours; it flagged a 4-action night session by an admin on its first live run.
        u = rng.random()
        off = rng.beta(12, 1) if u < 0.10 else rng.beta(3, 5) if u < 0.20 else rng.beta(1, 15)
        sens = rng.poisson(sens_m)
        total = views + reads + downloads + denies + xorg + 1
        burst = min(total, 1 + rng.poisson(total / 6))
        new_dev = int(rng.random() < 0.05)
        rows[i] = (views, reads, downloads, cases, xorg, denies, off, sens, burst, new_dev)
    return rows


def _transform(x: np.ndarray) -> np.ndarray:
    """Counts are heavy-tailed: log1p them; the off-hours ratio is already in [0, 1]."""
    out: np.ndarray = np.log1p(np.clip(x, 0, None))
    for j, (_, _, ratio) in enumerate(FEATURES):
        if ratio:
            out[:, j] = np.clip(x[:, j], 0, 1)
    return out


@dataclass(frozen=True)
class Model:
    forest: IsolationForest
    threshold: float
    median: np.ndarray
    p95: np.ndarray
    p99: np.ndarray
    trained_synthetic: int
    trained_history: int


def fit(history: np.ndarray | None = None) -> Model:
    base = synthetic_normal()
    train = base if history is None or len(history) == 0 else np.vstack([base, history])
    forest = IsolationForest(n_estimators=200, max_samples=256, random_state=SEED)
    forest.fit(_transform(train))
    scores = -forest.score_samples(_transform(train))
    return Model(
        forest=forest,
        threshold=float(np.quantile(scores, THRESHOLD_QUANTILE)),
        median=np.median(train, axis=0),
        p95=np.quantile(train, 0.95, axis=0),
        p99=np.quantile(train, 0.99, axis=0),
        trained_synthetic=len(base),
        trained_history=0 if history is None else len(history),
    )


@lru_cache(maxsize=1)
def _default_model() -> Model:
    return fit(None)


def matrix(rows: list[dict[str, float]]) -> np.ndarray:
    m = np.array([[float(r.get(n, 0.0)) for n in NAMES] for r in rows], dtype=float)
    return m.reshape(-1, len(NAMES))


def reasons(model: Model, x: np.ndarray, top: int = 5) -> list[dict[str, Any]]:
    """Features furthest above the normal range, most deviant first (plain language, value vs typical)."""
    span = np.maximum(model.p99 - model.median, 1e-6)
    dev = (x - model.median) / span
    out: list[dict[str, Any]] = []
    for j in np.argsort(-dev):
        name, label, ratio = FEATURES[j]
        if x[j] <= model.p99[j] or x[j] <= 0:
            continue
        out.append(
            {
                "feature": name,
                "label": label,
                "value": round(float(x[j]), 3) if ratio else int(x[j]),
                "typical": round(float(model.p95[j]), 3) if ratio else int(np.ceil(model.p95[j])),
                "deviation": round(float(dev[j]), 2),
            }
        )
        if len(out) == top:
            break
    return out


def score(rows: list[dict[str, Any]], history: list[dict[str, float]] | None = None) -> dict[str, Any]:
    """Score ``rows`` ({key, day, features}); ``history`` (earlier real user-days) joins training."""
    hist = matrix(history) if history else None
    model = fit(hist) if hist is not None and len(hist) else _default_model()
    x = matrix([r["features"] for r in rows])
    s = -model.forest.score_samples(_transform(x)) if len(x) else np.zeros(0)
    results = []
    for r, xi, si in zip(rows, x, s, strict=True):
        why = reasons(model, xi)
        # A flag must rest on unusual evidence access, not only on timing or a new device (v1.1).
        flagged = bool(si >= model.threshold) and any(w["feature"] in ACCESS for w in why)
        results.append(
            {
                "key": r["key"],
                "day": r["day"],
                "score": round(float(si), 4),
                "flagged": flagged,
                "reasons": why if flagged else why[:3],
            }
        )
    return {
        "engine": ENGINE,
        "modelVersion": MODEL_VERSION,
        "threshold": round(model.threshold, 4),
        "trainedOn": {"synthetic": model.trained_synthetic, "history": model.trained_history},
        "features": [{"name": n, "label": label} for n, label, _ in FEATURES],
        "limitations": LIMITATIONS,
        "results": results,
    }
