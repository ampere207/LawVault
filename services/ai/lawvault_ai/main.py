"""FastAPI app. P1.0: health only. Job workers (Redis Streams), provenance and models arrive from P2.3."""

from __future__ import annotations

from fastapi import FastAPI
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
