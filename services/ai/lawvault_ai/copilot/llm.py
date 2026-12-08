"""
LLMPort (spec §5): local Ollama by default; Anthropic only with ALLOW_EXTERNAL_LLM=true and redaction; and an
extractive engine with no model at all (tests, CI, and the fallback when the model is down).
"""

from __future__ import annotations

import os
import re
from dataclasses import dataclass
from typing import Protocol

import httpx

from lawvault_ai.copilot.intent import PHONE, PLATE
from lawvault_ai.copilot.records import Record

SEED = 7


@dataclass
class Generation:
    text: str
    engine: str  # OLLAMA | ANTHROPIC | EXTRACTIVE
    model: str
    external: bool
    prompt_tokens: int = 0
    completion_tokens: int = 0


class LLMUnavailableError(Exception):
    pass


class LLMPort(Protocol):
    def generate(
        self, system: str, user: str, *, question: str, intent: str, records: list[Record]
    ) -> Generation: ...


class OllamaLLM:
    """Local model through Ollama's chat API. Temperature 0 and a fixed seed for repeatable answers."""

    def __init__(self, url: str, model: str, timeout: float = 150.0) -> None:
        self.url = url.rstrip("/")
        self.model = model
        self.timeout = timeout

    def generate(
        self, system: str, user: str, *, question: str, intent: str, records: list[Record]
    ) -> Generation:
        try:
            r = httpx.post(
                f"{self.url}/api/chat",
                json={
                    "model": self.model,
                    "stream": False,
                    "messages": [{"role": "system", "content": system}, {"role": "user", "content": user}],
                    "options": {"temperature": 0, "seed": SEED, "num_ctx": 8192, "num_predict": 600},
                },
                timeout=self.timeout,
            )
            r.raise_for_status()
            body = r.json()
        except (httpx.HTTPError, ValueError) as e:
            raise LLMUnavailableError(type(e).__name__) from None
        return Generation(
            text=str(body.get("message", {}).get("content", "")),
            engine="OLLAMA",
            model=self.model,
            external=False,
            prompt_tokens=int(body.get("prompt_eval_count") or 0),
            completion_tokens=int(body.get("eval_count") or 0),
        )


_EMAIL = re.compile(r"\b[\w.+-]+@[\w-]+\.[\w.]+\b")


class Redactor:
    """Replaces plates, phone numbers and e-mail addresses with placeholders before text leaves the
    machine, and
    restores them in the answer. Person names are not detected (limit, noted in PROGRESS)."""

    def __init__(self) -> None:
        self.map: dict[str, str] = {}
        self.n = 0

    def _sub(self, kind: str, m: re.Match[str]) -> str:
        v = m.group(0)
        for k, orig in self.map.items():
            if orig == v:
                return k
        self.n += 1
        key = f"[{kind}_{self.n}]"
        self.map[key] = v
        return key

    def redact(self, s: str) -> str:
        s = _EMAIL.sub(lambda m: self._sub("EMAIL", m), s)
        s = PHONE.sub(lambda m: self._sub("PHONE", m), s)
        return PLATE.sub(
            lambda m: self._sub("PLATE", m) if any(c.isdigit() for c in m.group(0)) else m.group(0), s
        )

    def restore(self, s: str) -> str:
        for k, v in self.map.items():
            s = s.replace(k, v)
        return s


class AnthropicLLM:
    """External model (spec §5: claude-sonnet-5-5), only when ALLOW_EXTERNAL_LLM=true. Input is redacted."""

    def __init__(self, api_key: str, model: str = "claude-sonnet-5-5", timeout: float = 90.0) -> None:
        self.api_key = api_key
        self.model = model
        self.timeout = timeout

    def generate(
        self, system: str, user: str, *, question: str, intent: str, records: list[Record]
    ) -> Generation:
        red = Redactor()
        try:
            r = httpx.post(
                "https://api.anthropic.com/v1/messages",
                headers={"x-api-key": self.api_key, "anthropic-version": "2023-06-01"},
                json={
                    "model": self.model,
                    "max_tokens": 800,
                    "temperature": 0,
                    "system": system,
                    "messages": [{"role": "user", "content": red.redact(user)}],
                },
                timeout=self.timeout,
            )
            r.raise_for_status()
            body = r.json()
        except (httpx.HTTPError, ValueError) as e:
            raise LLMUnavailableError(type(e).__name__) from None
        text = "".join(b.get("text", "") for b in body.get("content", []) if b.get("type") == "text")
        usage = body.get("usage", {})
        return Generation(
            text=red.restore(text),
            engine="ANTHROPIC",
            model=self.model,
            external=True,
            prompt_tokens=int(usage.get("input_tokens") or 0),
            completion_tokens=int(usage.get("output_tokens") or 0),
        )


_SENT = re.compile(r"(?<=[.!?])\s+")
_WORD = re.compile(r"[\w-]+", re.U)
_STOP = set(
    [
        "a",
        "an",
        "and",
        "are",
        "at",
        "be",
        "by",
        "did",
        "do",
        "does",
        "for",
        "from",
        "had",
        "has",
        "have",
        "how",
        "in",
        "is",
        "it",
        "its",
        "of",
        "on",
        "or",
        "the",
        "this",
        "that",
        "to",
        "was",
        "were",
        "what",
        "when",
        "where",
        "which",
        "who",
        "why",
        "with",
        "any",
        "all",
        "about",
        "there",
        "their",
        "they",
        "into",
        "between",
        "show",
        "tell",
        "me",
        "list",
        "give",
        "case",
        "items",
        "item",
        "evidence",
    ]
)


def _squash(s: str) -> str:
    return re.sub(r"[^A-Z0-9]", "", s.upper())


def _stem(w: str) -> str:
    """Crude suffix stripping so "repaired" meets "repair" (both sides go through it)."""
    s = re.sub(r"(?:ing|ed|es|s)$", "", w)
    return s if len(s) >= 4 else w


def _terms(s: str) -> set[str]:
    return {_stem(w) for w in (x.lower() for x in _WORD.findall(s)) if len(w) > 1 and w not in _STOP}


class ExtractiveLLM:
    """No model: answers by quoting the most relevant records, each sentence with its record id. Cannot invent
    anything, so it is the floor for E9 and what runs when no model is configured or the model is down."""

    model = "extractive-v1"

    def generate(
        self, system: str, user: str, *, question: str, intent: str, records: list[Record]
    ) -> Generation:
        if not records:
            return Generation("Not found in available records.", "EXTRACTIVE", self.model, False)
        from lawvault_ai.copilot.intent import classify

        q = _terms(question)
        slots = classify(question, "")
        want = [_squash(e) for e in slots.entities]
        if intent == "PLAN":
            # Open tasks and pending correlations first: they are what a plan follows up.
            order = {"TASK": 0, "CORRELATION": 1, "CASE": 2}
            picked = sorted(records, key=lambda r: order.get(r.kind, 3))[:8]
        elif intent in ("BRIEFING", "DRAFT"):
            picked = records[:8]
        elif intent == "QA" and want:
            # An entity question is answered only by records that contain the entity.
            picked = [r for r in records if any(w in _squash(r.text) for w in want)][:6]
        elif intent == "QA" and slots.day_from:
            # A time-window lookup already selected the records by their time claims.
            picked = records[:8]
        elif intent == "QA" and q:
            scored = [(len(q & _terms(r.text)), i, r) for i, r in enumerate(records)]
            picked = [r for s, _, r in sorted(scored, key=lambda x: (-x[0], x[1])) if s > 0][:6]
            # A time-window lookup already filtered the records: keep them even without word overlap.
            if not picked and slots.day_from:
                picked = records[:6]
        else:
            picked = records[:6]
        broad = intent in ("BRIEFING", "PLAN", "DRAFT")
        lines: list[str] = []
        said: set[str] = set()
        for r in picked:
            # One citation per sentence, so post-verify checks each quoted sentence against its own record.
            for s in _quote(r, q, want, timed=bool(slots.day_from), broad=broad):
                # Capture notes are stored as both description and officer notes: quote them once.
                key = r.ref + _squash(re.sub(r"^(?:Description|Officer notes):\s*", "", s))
                if key in said:
                    continue
                said.add(key)
                lines.append(f"{s} [{r.ref}]")
        if intent == "PLAN":
            lines += _plan(records)
        if not lines:
            return Generation("Not found in available records.", "EXTRACTIVE", self.model, False)
        return Generation("\n".join(lines), "EXTRACTIVE", self.model, False)


_CONTENT = ("Officer notes:", "Description:", "Extracted ", "Instructions:", "Completion note:")
_BOILER = ("Received ", "Integrity ", "Missing fields", "Location claim", "Location not recorded")


def _quote(r: Record, q: set[str], want: list[str], *, timed: bool, broad: bool, limit: int = 3) -> list[str]:
    """The sentences of a record worth quoting: what it is, then the ones that answer the question."""
    sents = [s.strip() for s in _SENT.split(r.text) if s.strip()]
    if not sents:
        return []
    start = next((i for i, s in enumerate(sents) if s.startswith(_CONTENT)), None)

    def score(i: int) -> int:
        s = sents[i]
        sc = len(q & _terms(s))
        if want and any(w in _squash(s) for w in want):
            sc += 5
        if timed and s.startswith("Captured"):
            sc += 3
        if start is not None and i >= start:
            sc += 1
        if s.startswith(_BOILER):
            sc -= 2
        return sc

    if broad:
        captured = [i for i, s in enumerate(sents) if s.startswith("Captured")][:1]
        idx = [0, *captured, *([start, start + 1] if start is not None else [1])]
    else:
        ranked = sorted(range(1, len(sents)), key=lambda i: (-score(i), i))
        idx = [0, *[i for i in ranked if score(i) > 0][:limit]]
        # A notes marker sentence alone ("Officer notes: Toll plaza camera.") reads better with what follows.
        if start is not None and start in idx and start + 1 < len(sents):
            idx.append(start + 1)
    keep = sorted({i for i in idx if 0 <= i < len(sents)})[: limit + 2]
    return [sents[i] for i in keep]


def _plan(records: list[Record]) -> list[str]:
    out: list[str] = []
    for r in records:
        if r.kind == "EVIDENCE" and r.source == "METADATA":
            if "Capture time not recorded" in r.text:
                out.append(f"Suggestion: Establish the capture time of {r.ref} from another source [{r.ref}]")
            if "Location not recorded" in r.text:
                out.append(f"Suggestion: Record where {r.ref} was collected [{r.ref}]")
        if r.kind == "TASK" and "OPEN)" in r.text:
            out.append(f"Suggestion: Follow up the open task {r.ref} [{r.ref}]")
        if r.kind == "CORRELATION" and "Review status SUGGESTED" in r.text:
            out.append(f"Suggestion: Review correlation {r.ref} [{r.ref}]")
    return out[:6]


def from_env() -> tuple[LLMPort, LLMPort]:
    """(primary, fallback). The fallback is always the extractive engine."""
    provider = os.environ.get("LLM_PROVIDER", "ollama").lower()
    fallback = ExtractiveLLM()
    if provider == "anthropic":
        if os.environ.get("ALLOW_EXTERNAL_LLM", "false").lower() != "true":
            return fallback, fallback
        key = os.environ.get("ANTHROPIC_API_KEY", "")
        return (AnthropicLLM(key), fallback) if key else (fallback, fallback)
    if provider == "ollama":
        model = os.environ.get("OLLAMA_MODEL", "")
        url = os.environ.get("OLLAMA_URL", "")
        return (OllamaLLM(url, model), fallback) if model and url else (fallback, fallback)
    return fallback, fallback
