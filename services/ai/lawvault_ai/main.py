"""FastAPI app. P1.0: health only. Job workers (Redis Streams), provenance and models arrive from P2.3."""

from __future__ import annotations

import hmac
import os
from collections.abc import Iterator
from typing import Any

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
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


class InsiderRow(BaseModel):
    """One user-day of audit features. ``key`` is an opaque subject reference chosen by the API."""

    key: str = Field(min_length=1, max_length=100)
    day: str = Field(pattern=r"^\d{4}-\d{2}-\d{2}$")
    features: dict[str, float]


class InsiderScore(BaseModel):
    rows: list[InsiderRow] = Field(max_length=5000)
    history: list[dict[str, float]] = Field(default_factory=list, max_length=20000)


@app.post("/insider/score")
def insider_score(
    body: InsiderScore, x_lv_service_token: str | None = Header(default=None)
) -> dict[str, Any]:
    """Isolation Forest insider-threat scores with reasons (spec §13.7). Flags for review only. API only."""
    _check_token(x_lv_service_token)
    from lawvault_ai.anomaly.insider import score

    return score([r.model_dump() for r in body.rows], body.history)


class CopilotAsk(BaseModel):
    question: str = Field(min_length=2, max_length=1000)
    case_id: str = Field(alias="caseId")
    case_code: str = Field(alias="caseCode")


_scope_key: Ed25519PublicKey | None = None


def _scope_public_key(refresh: bool = False) -> Ed25519PublicKey:
    """The API scope-token public key, fetched over the internal network with the service token and cached."""
    global _scope_key
    if _scope_key is None or refresh:
        import httpx

        from lawvault_ai.copilot.scope import load_public_key

        api = os.environ.get("LV_API_URL", "http://127.0.0.1:3000/api/v1").rstrip("/")
        r = httpx.get(
            f"{api}/internal/copilot/scope-key",
            headers={"x-lv-service-token": os.environ.get("AI_SERVICE_TOKEN", "")},
            timeout=10,
        )
        r.raise_for_status()
        _scope_key = load_public_key(r.json()["publicKeyPem"])
    return _scope_key


@app.post("/copilot/answer")
def copilot_answer(
    body: CopilotAsk,
    x_lv_service_token: str | None = Header(default=None),
    authorization: str | None = Header(default=None),
) -> Response:
    """Grounded copilot answer (spec §16): NDJSON status lines, then one verified answer. API only."""
    _check_token(x_lv_service_token)
    import json

    import structlog
    from fastapi.responses import StreamingResponse

    from lawvault_ai.copilot import orchestrator
    from lawvault_ai.copilot.llm import from_env
    from lawvault_ai.copilot.scope import ScopeError, verify
    from lawvault_ai.copilot.tools import HttpTools

    token = (authorization or "").removeprefix("Bearer ").strip()
    if not token:
        raise HTTPException(401, "scope token required")
    try:
        try:
            scope = verify(token, _scope_public_key())
        except ScopeError as e:
            if str(e) != "BAD_SIGNATURE":
                raise
            # The API may have restarted with a new (dev, ephemeral) key.
            scope = verify(token, _scope_public_key(refresh=True))
    except ScopeError as e:
        raise HTTPException(401, f"scope token rejected: {e}") from None
    if body.case_id not in scope.cases:
        raise HTTPException(403, "case not in scope")
    llm, fallback = from_env()
    tools = HttpTools(
        os.environ.get("LV_API_URL", "http://127.0.0.1:3000/api/v1"),
        os.environ.get("AI_SERVICE_TOKEN", ""),
        scope.token,
    )
    log = structlog.get_logger("copilot")

    def lines() -> Iterator[str]:
        try:
            for line in orchestrator.run(body.question, body.case_id, body.case_code, tools, llm, fallback):
                yield json.dumps(line, ensure_ascii=False) + "\n"
        except Exception as e:
            log.error("copilot.failed", error=type(e).__name__)
            yield json.dumps({"type": "error", "code": "ORCHESTRATOR_FAILED"}) + "\n"
        finally:
            tools.close()

    return StreamingResponse(lines(), media_type="application/x-ndjson")
