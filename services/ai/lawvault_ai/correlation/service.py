"""Production scoring (spec §13.4 C): the AI worker scores every pair of originals in a case with the current
model version and posts suggestions with calibrated probabilities and TreeSHAP reasons.

Pairs predicted Unrelated with p(Unrelated) ≥ ``KEEP_UNRELATED_BELOW`` are not stored; the rest (including
uncertain Unrelated ones) feed the review queues. Every pair in the case is scored (O(N²)); candidate
retrieval is P2.5."""

from __future__ import annotations

import math
import os
from datetime import datetime
from pathlib import Path
from typing import Any

import httpx
import numpy as np
import structlog

from .features import FEATURES, PairItem, pair_features, vector
from .learned import LABELS, UNR, LearnedModel, decide, reasons

log = structlog.get_logger("correlation")

MODELS_DIR = Path(
    os.environ.get("LV_CORRELATION_MODELS", Path(__file__).resolve().parents[2] / "models" / "correlation")
)
KEEP_UNRELATED_BELOW = 0.9
ENTITY_PREFIX = {
    "VEHICLE_NUMBER": "PLATE",
    "PHONE": "PHONE",
    "UPI_ID": "UPI",
    "IMEI": "IMEI",
    "EMAIL": "EMAIL",
}

_model: LearnedModel | None = None


def current_model() -> LearnedModel | None:
    """Loads (once) the version named in models/correlation/CURRENT; None when no model was trained here."""
    global _model
    if _model is None:
        if not (MODELS_DIR / "CURRENT").is_file():
            log.warning("no correlation model (run make correlation-train)", dir=str(MODELS_DIR))
            return None
        _model = LearnedModel.load(MODELS_DIR)
        log.info("correlation model loaded", version=_model.meta["version"])
    return _model


def to_pair_item(it: dict[str, Any]) -> PairItem:
    """API item (metadata + extracted content) -> model input, same semantics as the synthetic generator."""
    entities: set[str] = set()
    objects: set[str] = set()
    texts: list[str] = []
    phash: str | None = None
    for x in it.get("extracted", []):
        c = x.get("content") or {}
        match x["kind"]:
            case "ENTITIES":
                for e in c.get("entities", []):
                    prefix = ENTITY_PREFIX.get(e.get("type", ""))
                    if prefix:
                        value = str(e["normalized"])
                        if prefix == "PLATE":
                            value = value.replace(" ", "").upper()
                        entities.add(f"{prefix}:{value}")
            case "OBJECTS":
                objects.update(str(k) for k in (c.get("counts") or {}))
            case "PHASH":
                phash = phash or c.get("phash")
            case "OCR_TEXT" | "TRANSCRIPT" | "DOC_TEXT":
                if x.get("text"):
                    texts.append(str(x["text"]))
    ts = it.get("capturedAt")
    return PairItem(
        evidence_id=it["id"],
        timestamp=datetime.fromisoformat(ts.replace("Z", "+00:00")) if ts else None,
        lat=it.get("lat"),
        lon=it.get("lon"),
        device_id=it.get("deviceId"),
        user_id=it.get("collectorId"),
        file_hash=it.get("sha256"),
        media_type=str(it.get("mediaType") or "").lower() or None,
        entities=frozenset(entities),
        objects=frozenset(objects),
        text="\n".join(texts),
        phash=phash,
    )


def score_case(
    items: list[dict[str, Any]], model: LearnedModel, all_pairs: bool = False
) -> list[dict[str, Any]]:
    """Scores candidate pairs (P2.5 blocking: shared time window, place, entity, device, collector,
    pHash band or hash); ``all_pairs`` scores every pair instead."""
    from lawvault_ai.graph.candidates import candidates

    pis = [to_pair_item(i) for i in items]
    idx = (
        [(i, j) for i in range(len(pis)) for j in range(i + 1, len(pis))]
        if all_pairs
        else sorted(candidates(pis))
    )
    pairs, rows = [], []
    for i, j in idx:
        a, b = (pis[i], pis[j]) if pis[i].evidence_id < pis[j].evidence_id else (pis[j], pis[i])
        pairs.append((a.evidence_id, b.evidence_id))
        rows.append(pair_features(a, b))
    if not rows:
        return []
    names = model.features
    x = np.asarray([vector(r, names) for r in rows], dtype=np.float64)
    p = model.proba(x)
    pred = decide(p, model.op)
    keep = [k for k in range(len(rows)) if pred[k] != UNR or p[k, UNR] < KEEP_UNRELATED_BELOW]
    contrib = model.contributions(x[keep]) if keep else np.zeros((0, 4, len(names) + 1))
    out = []
    for n, k in enumerate(keep):
        top = np.sort(p[k])[::-1]
        out.append(
            {
                "aId": pairs[k][0],
                "bId": pairs[k][1],
                "relation": LABELS[pred[k]],
                "confidence": round(float(p[k, pred[k]]), 4),
                "probs": {LABELS[c]: round(float(p[k, c]), 4) for c in range(4)},
                "uncertainty": round(float(1 - (top[0] - top[1])), 4),
                "reasons": reasons(rows[k], contrib[n], names, int(pred[k])),
                "features": {f: (None if math.isnan(rows[k][f]) else rows[k][f]) for f in FEATURES},
            }
        )
    return out


class CorrelationApi:
    def __init__(self, base_url: str, token: str, client: httpx.Client | None = None) -> None:
        self.base = base_url.rstrip("/") + "/internal/correlation"
        self.http = client or httpx.Client(timeout=httpx.Timeout(60.0))
        self.headers = {"x-lv-service-token": token}

    def case(self, case_id: str) -> dict[str, Any]:
        """Items (metadata, extracted content, derivatives) and the current suggestions of a case."""
        r = self.http.get(f"{self.base}/cases/{case_id}/items", headers=self.headers)
        r.raise_for_status()
        out: dict[str, Any] = r.json()
        return out

    def items(self, case_id: str) -> list[dict[str, Any]]:
        out: list[dict[str, Any]] = self.case(case_id)["items"]
        return out

    def store(self, case_id: str, version: str, suggestions: list[dict[str, Any]]) -> dict[str, Any]:
        body = {"engine": "xgboost-multiclass+isotonic", "modelVersion": version, "suggestions": suggestions}
        r = self.http.post(f"{self.base}/cases/{case_id}/suggestions", json=body, headers=self.headers)
        r.raise_for_status()
        out: dict[str, Any] = r.json()
        return out

    def labels(self) -> list[dict[str, Any]]:
        r = self.http.get(f"{self.base}/labels", headers=self.headers)
        r.raise_for_status()
        out: list[dict[str, Any]] = r.json()["labels"]
        return out


def correlate_case(api: CorrelationApi, case_id: str) -> int:
    model = current_model()
    if model is None:
        return 0
    suggestions = score_case(api.items(case_id), model)
    res = api.store(case_id, str(model.meta["version"]), suggestions)
    log.info("case correlated", case=case_id, version=model.meta["version"], **res)
    update_graph(api, case_id)
    return len(suggestions)


def update_graph(api: CorrelationApi, case_id: str) -> None:
    """Rewrites the case's subgraph in Neo4j (P2.5); a graph failure never fails correlation."""
    try:
        from lawvault_ai.content.worker import _env_file
        from lawvault_ai.graph.build import build
        from lawvault_ai.graph.store import driver_from_env, ensure_schema, write_case

        rows, membership, chains = build(api.case(case_id))
        env = _env_file()  # present on the dev host only; in the worker image the service name resolves
        with driver_from_env(env, host=bool(env)) as drv:
            ensure_schema(drv)
            write_case(drv, case_id, rows)
        log.info(
            "graph updated",
            case=case_id,
            communities=len(set(membership.values())),
            chains=len(chains),
            edges=sum(len(v) for k, v in rows.items() if k not in ("evidence", "events")),
        )
    except Exception as e:
        log.warning("graph update failed", case=case_id, error=f"{type(e).__name__}: {e}")
