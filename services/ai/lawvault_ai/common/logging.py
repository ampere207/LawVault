"""Structured JSON logging with secret redaction (spec §20.2). Log decisions, never content or keys."""

from __future__ import annotations

import logging
from collections.abc import MutableMapping
from typing import Any

import structlog

REDACT_KEYS = frozenset(
    {
        "authorization",
        "token",
        "scope_token",
        "password",
        "otp",
        "dek",
        "secret",
        "private_key",
        "content",
        "text",
    }
)


def redact(_logger: object, _method: str, event: MutableMapping[str, Any]) -> MutableMapping[str, Any]:
    for key in list(event):
        if key.lower() in REDACT_KEYS:
            event[key] = "[REDACTED]"
    return event


def configure_logging() -> None:
    structlog.configure(
        processors=[
            structlog.contextvars.merge_contextvars,
            structlog.processors.add_log_level,
            structlog.processors.TimeStamper(fmt="iso", utc=True),
            redact,
            structlog.processors.JSONRenderer(),
        ],
        wrapper_class=structlog.make_filtering_bound_logger(logging.INFO),
    )
