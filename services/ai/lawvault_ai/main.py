"""FastAPI app. P1.0: health only. Job workers (Redis Streams), provenance and models arrive from P2.3."""

from __future__ import annotations

import hmac
import os
from typing import Any

from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel

from lawvault_ai import __version__
from lawvault_ai.common.logging import configure_logging

configure_logging()

app = FastAPI(
    title="LawVault AI service", version=__version__, docs_url=None, redoc_url=None, openapi_url=None
)


class Health(BaseModel):
    status: str
    service: str
    version: str


@app.get("/health")
def health() -> Health:
    return Health(status="ok", service="ai", version=__version__)


def _check_token(token: str | None) -> None:
    want = os.environ.get("AI_SERVICE_TOKEN", "")
    if not want:
        raise HTTPException(404, "not found")
    if not token or not hmac.compare_digest(token.encode(), want.encode()):
        raise HTTPException(401, "service token required")


@app.get("/graph/cases/{case_id}")
def case_graph(case_id: str, x_lv_service_token: str | None = Header(default=None)) -> dict[str, Any]:
    """Case subgraph with provenance on every edge, plus event chains (spec §13.5). Called by the API only."""
    _check_token(x_lv_service_token)
    from lawvault_ai.graph.store import driver_from_env, read_case

    with driver_from_env() as drv:
        return read_case(drv, case_id)
