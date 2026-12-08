"""Copilot orchestrator (spec §16.2): classify → retrieve with scoped, read-only tools → prompt → generate →
verify.

Yields NDJSON-ready dicts: status lines, then one answer. Logs carry metadata only (intent, counts, latency),
never the question, records or answer text.
"""

from __future__ import annotations

import time
from collections.abc import Iterator
from datetime import UTC, datetime, timedelta, timezone
from typing import Any

import structlog

from lawvault_ai.copilot import prompts
from lawvault_ai.copilot.guards import actions
from lawvault_ai.copilot.intent import Intent, classify
from lawvault_ai.copilot.llm import Generation, LLMPort, LLMUnavailableError
from lawvault_ai.copilot.records import Record, Retrieved, norm_ref
from lawvault_ai.copilot.tools import ToolDeniedError, Tools
from lawvault_ai.copilot.verify import NOT_FOUND, citation_records, verify

log = structlog.get_logger("copilot")
IST = timezone(timedelta(hours=5, minutes=30))


def _safe(tools: Tools, got: Retrieved, name: str, **args: object) -> None:
    try:
        got.add(tools.call(name, **args))
    except ToolDeniedError as e:
        got.notes.append(f"{name}:{e.code}")


def retrieve(it: Intent, question: str, case_id: str, tools: Tools) -> Retrieved:
    got = Retrieved()
    c = {"caseId": case_id}
    for ref in it.evidence:
        _safe(tools, got, "get_custody" if it.wants_custody else "get_evidence", ref=ref, **c)
    if it.kind == "LEGAL":
        _safe(tools, got, "search_legal", query=question, **c)
        return got
    if it.kind in ("BRIEFING", "PLAN"):
        _safe(tools, got, "case_brief", **c)
        _safe(tools, got, "list_tasks", **c)
        _safe(tools, got, "get_correlation", **c)
        return got
    if it.kind == "DRAFT":
        _safe(tools, got, "case_brief", **c)
        _safe(tools, got, "get_timeline", limit=50, **c)
        return got
    if it.kind == "EXPLAIN":
        for ref in it.correlations:
            _safe(tools, got, "get_correlation", ref=ref, **c)
        if not it.correlations:
            _safe(tools, got, "get_correlation", **c)
        return got
    # QA
    if it.day_from and it.day_to:
        window: dict[str, Any] = {"dayFrom": it.day_from, "dayTo": it.day_to}
        if it.date:
            d = datetime.fromisoformat(it.date).replace(tzinfo=IST)
            window |= {
                "from": d.astimezone(UTC).isoformat().replace("+00:00", "Z"),
                "to": (d + timedelta(days=1)).astimezone(UTC).isoformat().replace("+00:00", "Z"),
            }
        _safe(tools, got, "get_timeline", **window, **c)
    for e in it.entities:
        _safe(tools, got, "find_entity", query=e, **c)
    if it.tasks:
        _safe(tools, got, "list_tasks", **c)
    if it.correlations:
        for ref in it.correlations:
            _safe(tools, got, "get_correlation", ref=ref, **c)
    if not (it.day_from and not it.entities):
        _safe(tools, got, "search_records", query=question, limit=12, **c)
    return got


def _answer(
    *,
    intent: str,
    text: str,
    gen: Generation,
    retrieved: Retrieved,
    started: float,
) -> dict[str, Any]:
    v = verify(text, retrieved)
    original = {norm_ref(r.ref): r.ref for r in retrieved.records}
    cited = citation_records(v.cited, retrieved)
    segs = [
        {"text": s.text, "truth": s.truth, "citations": [original.get(c, c) for c in s.citations]}
        for s in v.segments
    ]
    return {
        "intent": intent,
        "segments": segs if not v.not_found else [{"text": NOT_FOUND, "truth": "FACT", "citations": []}],
        "citations": [
            {"ref": r.ref, "kind": r.kind, "targetId": r.target_id, "label": r.label} for r in cited
        ]
        if not v.not_found
        else [],
        "actions": actions(v.segments, cited) if not v.not_found else [],
        "notFound": v.not_found,
        "legal": intent == "LEGAL",
        "engine": gen.engine,
        "model": gen.model,
        "external": gen.external,
        "dropped": v.dropped,
        "latencyMs": int((time.monotonic() - started) * 1000),
    }


def run(
    question: str,
    case_id: str,
    case_code: str,
    tools: Tools,
    llm: LLMPort,
    fallback: LLMPort,
) -> Iterator[dict[str, Any]]:
    started = time.monotonic()
    it = classify(question, case_code)
    if it.kind == "OUT_OF_SCOPE":
        # Refused without touching any tool: this conversation can only see its own case.
        log.info("copilot.refused", intent=it.kind, other_cases=len(it.other_cases))
        yield {
            "type": "answer",
            "answer": {
                "intent": "OUT_OF_SCOPE",
                "segments": [
                    {
                        "text": f"I can only answer about {case_code} in this conversation. "
                        "Open the other case to ask about it.",
                        "truth": "FACT",
                        "citations": [],
                    }
                ],
                "citations": [],
                "actions": [],
                "notFound": True,
                "legal": False,
                "engine": "EXTRACTIVE",
                "model": "none",
                "external": False,
                "dropped": 0,
                "latencyMs": int((time.monotonic() - started) * 1000),
            },
            "tokens": {"prompt": 0, "completion": 0},
        }
        return
    yield {"type": "status", "stage": "RETRIEVING"}
    got = retrieve(it, question, case_id, tools)
    yield {"type": "status", "stage": "GENERATING"}
    records: list[Record] = got.records
    system = prompts.SYSTEM
    user = prompts.user_prompt(question, case_code, records, it.kind)
    if not records:
        gen = Generation(NOT_FOUND, "EXTRACTIVE", "none", False)
    else:
        try:
            gen = llm.generate(system, user, question=question, intent=it.kind, records=records)
        except LLMUnavailableError as e:
            log.warning("copilot.llm_unavailable", error=str(e))
            gen = fallback.generate(system, user, question=question, intent=it.kind, records=records)
    yield {"type": "status", "stage": "VERIFYING"}
    ans = _answer(intent=it.kind, text=gen.text, gen=gen, retrieved=got, started=started)
    log.info(
        "copilot.answered",
        intent=it.kind,
        records=len(records),
        denied=len(got.notes),
        cited=len(ans["citations"]),
        dropped=ans["dropped"],
        not_found=ans["notFound"],
        engine=gen.engine,
        latency_ms=ans["latencyMs"],
    )
    yield {
        "type": "answer",
        "answer": ans,
        "tokens": {"prompt": gen.prompt_tokens, "completion": gen.completion_tokens},
    }
