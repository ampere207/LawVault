"""Provenance records (spec §13.2): what ran, with which model and config, on which input, producing what."""

from __future__ import annotations

import hashlib
import json
import socket
from dataclasses import dataclass, field
from datetime import UTC, datetime
from typing import Any

from lawvault_ai.content.registry import PinnedModel


def jcs(obj: object) -> bytes:
    """RFC 8785 canonical JSON for the value shapes used here (ASCII keys, ints, strings, bools, short
    floats)."""
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False).encode(
        "utf-8"
    )


def sha256_hex(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def now() -> datetime:
    return datetime.now(UTC)


def iso(d: datetime) -> str:
    return d.astimezone(UTC).isoformat(timespec="milliseconds").replace("+00:00", "Z")


@dataclass
class Derivative:
    """A file made from the original (keyframe, crop, heatmap). Stored as its own evidence item with
    lineage."""

    name: str
    mime_type: str
    data: bytes
    label: str | None = None

    @property
    def sha256(self) -> str:
        return sha256_hex(self.data)


@dataclass
class Extracted:
    kind: str
    text: str | None = None
    content: Any = None
    language: str | None = None
    confidence: float | None = None
    derivative: str | None = None

    def as_json(self) -> dict[str, Any]:
        out: dict[str, Any] = {"kind": self.kind}
        if self.text is not None:
            out["text"] = self.text
        if self.content is not None:
            out["content"] = self.content
        if self.language is not None:
            out["language"] = self.language
        if self.confidence is not None:
            out["confidence"] = round(self.confidence, 4)
        if self.derivative is not None:
            out["derivativeName"] = self.derivative
        return out


@dataclass
class StepResult:
    pipeline: str
    tool: str
    tool_version: str
    config: dict[str, Any]
    started: datetime
    finished: datetime | None = None
    status: str = "SUCCEEDED"
    model: PinnedModel | None = None
    model_version: str | None = None
    derivatives: list[Derivative] = field(default_factory=list)
    extracted: list[Extracted] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    limitations: str | None = None

    def record(self, input_sha256: str, host: str | None = None) -> dict[str, Any]:
        """The run as POSTed to the API. Output hashes: every derivative plus the canonical extracted
        content."""
        extracted = [e.as_json() for e in self.extracted]
        outputs = [d.sha256 for d in self.derivatives]
        if extracted:
            outputs.append(sha256_hex(jcs(extracted)))
        return {
            "pipeline": self.pipeline,
            "tool": self.tool,
            "toolVersion": self.tool_version,
            "modelName": self.model.name if self.model else None,
            "modelVersion": self.model_version or (self.model.revision if self.model else None),
            "modelWeightsSha256": self.model.sha256 if self.model else None,
            "config": self.config,
            "configSha256": sha256_hex(jcs(self.config)),
            "inputSha256": [input_sha256],
            "outputSha256": outputs,
            "startedAt": iso(self.started),
            "finishedAt": iso(self.finished or now()),
            "host": host or socket.gethostname(),
            "status": self.status,
            "warnings": self.warnings,
            "limitations": self.limitations,
            "extracted": extracted,
        }
