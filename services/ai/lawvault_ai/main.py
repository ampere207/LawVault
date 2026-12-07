"""FastAPI app. P1.0: health only. Job workers (Redis Streams), provenance and models arrive from P2.3."""

from __future__ import annotations

import hmac
import os
from typing import Any

from fastapi import FastAPI, Header, HTTPException, Response
from pydantic import BaseModel, Field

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


class DossierRender(BaseModel):
    """A dossier model built by the API (spec §15.1) and the verify URL for its cover QR code."""

    model: dict[str, Any]
    qr_url: str | None = Field(default=None, alias="qrUrl")
    reason: str = "LawVault case dossier: integrity seal"
    location: str = "LawVault"


@app.post("/dossier/render")
def dossier_render(body: DossierRender, x_lv_service_token: str | None = Header(default=None)) -> Response:
    """Typst PDF, PAdES-signed with the demo signer. API-only; nothing from the model is logged."""
    _check_token(x_lv_service_token)
    from lawvault_ai.dossier.pki import ensure_pki
    from lawvault_ai.dossier.render import RenderError, cert_sha256, render_pdf, sign_pdf

    pki = ensure_pki()
    try:
        pdf = render_pdf(body.model, body.qr_url)
    except RenderError as e:
        raise HTTPException(422, str(e)) from None
    signed = sign_pdf(pdf, pki, reason=body.reason, location=body.location)
    return Response(
        signed, media_type="application/pdf", headers={"x-lv-signer-cert-sha256": cert_sha256(pki)}
    )


@app.get("/dossier/ca")
def dossier_ca(x_lv_service_token: str | None = Header(default=None)) -> Response:
    """The demo CA certificate (public), so the API can publish it for PDF signature checks."""
    _check_token(x_lv_service_token)
    from lawvault_ai.dossier.pki import ensure_pki

    return Response(ensure_pki().ca_cert.read_bytes(), media_type="application/x-pem-file")
