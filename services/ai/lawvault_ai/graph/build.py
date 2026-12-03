"""Case payload from the API (items + suggestions) -> graph rows, communities and event chains."""

from __future__ import annotations

import hashlib
import json
from datetime import datetime
from typing import Any

from lawvault_ai.correlation.features import PairItem, geohash
from lawvault_ai.correlation.service import to_pair_item

from .candidates import candidates
from .reconstruct import Link, Node, chain_json, chains, communities

NEAR_DUP_MAX_HAMMING = 10
TEMPORAL_NEAR_S = 600
ENTITY_TYPE = {"VEHICLE_NUMBER": "PLATE", "PHONE": "PHONE", "UPI_ID": "UPI", "IMEI": "IMEI", "EMAIL": "EMAIL"}


def _ts(s: str | None) -> datetime | None:
    return datetime.fromisoformat(s.replace("Z", "+00:00")) if s else None


def links_from(suggestions: list[dict[str, Any]]) -> list[Link]:
    return [
        Link(
            s["aId"],
            s["bId"],
            s["relation"],
            float(s["confidence"]),
            s["status"],
            s["id"],
            tuple(r.get("label", "") for r in s.get("reasons") or []),
        )
        for s in suggestions
    ]


def build(
    payload: dict[str, Any],
) -> tuple[dict[str, list[dict[str, Any]]], dict[str, int], list[dict[str, Any]]]:
    items: list[dict[str, Any]] = payload["items"]
    suggestions: list[dict[str, Any]] = payload.get("suggestions", [])
    pis: list[PairItem] = [to_pair_item(i) for i in items]
    links = links_from(suggestions)
    membership = communities([i["id"] for i in items], links)
    nodes = [Node(i["id"], i["code"], _ts(i.get("capturedAt")), i.get("lat"), i.get("lon")) for i in items]
    found = chains(nodes, links, membership)

    rows: dict[str, list[dict[str, Any]]] = {
        k: []
        for k in (
            "evidence",
            "devices",
            "people",
            "places",
            "mentions",
            "derived",
            "same_hash",
            "near_dup",
            "temporal",
            "correlated",
            "events",
        )
    }
    phash_run: dict[str, str | None] = {}
    for it in items:
        rows["evidence"].append(
            {
                "id": it["id"],
                "code": it["code"],
                "title": it.get("title", ""),
                "mediaType": it["mediaType"],
                "sha256": it["sha256"],
                "capturedAt": it.get("capturedAt"),
                "kind": "ORIGINAL",
                "communityId": membership.get(it["id"]),
            }
        )
        if it.get("deviceId"):
            rows["devices"].append({"e": it["id"], "device": it["deviceId"]})
        if it.get("collectorId"):
            rows["people"].append(
                {"e": it["id"], "person": it["collectorId"], "name": it.get("collectorName")}
            )
        if it.get("lat") is not None and it.get("lon") is not None:
            rows["places"].append(
                {
                    "e": it["id"],
                    "gh7": geohash(it["lat"], it["lon"], 7),
                    "lat": it["lat"],
                    "lon": it["lon"],
                    "source": it.get("locationSource") or "UNKNOWN",
                    "accuracyM": it.get("accuracyM"),
                }
            )
        seen: set[str] = set()
        for x in it.get("extracted", []):
            if x["kind"] == "PHASH":
                phash_run.setdefault(it["id"], x.get("runId"))
            if x["kind"] != "ENTITIES":
                continue
            for e in (x.get("content") or {}).get("entities", []):
                t = ENTITY_TYPE.get(e.get("type", ""), "OTHER")
                value = str(e.get("normalized") or e.get("value") or "")
                key = f"{t}:{value.replace(' ', '').upper() if t == 'PLATE' else value}"
                if not value or key in seen:
                    continue
                seen.add(key)
                rows["mentions"].append(
                    {
                        "e": it["id"],
                        "key": key,
                        "type": t,
                        "value": value,
                        "source": e.get("source") or "TEXT",
                        "confidence": e.get("confidence"),
                        "runId": x.get("runId"),
                    }
                )
        for d in it.get("derivatives", []):
            rows["derived"].append(
                {
                    "id": d["id"],
                    "parent": it["id"],
                    "code": d["code"],
                    "name": d.get("name", ""),
                    "mediaType": d.get("mediaType", "IMAGE"),
                    "pipeline": d.get("pipeline"),
                    "jobId": d.get("jobId"),
                }
            )
    # Observed / algorithmic pair facts only over candidate pairs (no all-pairs pass).
    for i, j in candidates(pis):
        a, b = pis[i], pis[j]
        if a.file_hash and a.file_hash == b.file_hash:
            rows["same_hash"].append({"a": a.evidence_id, "b": b.evidence_id})
        if a.phash and b.phash:
            ham = bin(int(a.phash, 16) ^ int(b.phash, 16)).count("1")
            if ham <= NEAR_DUP_MAX_HAMMING:
                rows["near_dup"].append(
                    {
                        "a": a.evidence_id,
                        "b": b.evidence_id,
                        "hamming": ham,
                        "runId": phash_run.get(a.evidence_id),
                    }
                )
        if a.timestamp and b.timestamp:
            dt = abs((a.timestamp - b.timestamp).total_seconds())
            if dt <= TEMPORAL_NEAR_S:
                rows["temporal"].append({"a": a.evidence_id, "b": b.evidence_id, "deltaSec": round(dt, 1)})
    for s in suggestions:
        if s["relation"] == "UNRELATED" and s["status"] == "SUGGESTED":
            continue  # "no link" suggestions stay in the review queue, not in the graph
        rows["correlated"].append(
            {
                "id": s["id"],
                "a": s["aId"],
                "b": s["bId"],
                "relation": s["relation"],
                "confidence": float(s["confidence"]),
                "engine": s.get("engine"),
                "modelVersion": s.get("modelVersion"),
                "status": s["status"],
                "reviewedBy": s.get("reviewedBy"),
                "provenance": "HUMAN_CONFIRMED" if s["status"] == "CONFIRMED" else "ALGORITHMIC",
                "reasons": [r.get("label", "") for r in s.get("reasons") or []],
            }
        )
    chains_out = []
    for c in found:
        cj = chain_json(c)
        cid = hashlib.sha256(f"{payload['caseId']}:{cj['community']}:{cj['label']}".encode()).hexdigest()[:24]
        cj["id"] = f"event-{cid}"
        chains_out.append(cj)
        rows["events"].append(
            {
                "id": cj["id"],
                "label": cj["label"],
                "start": cj["start"],
                "end": cj["end"],
                "confidence": cj["confidence"],
                "community": cj["community"],
                "steps": [s["evidenceId"] for s in cj["steps"]],
                "chainJson": json.dumps(cj),
            }
        )
    return rows, membership, chains_out
