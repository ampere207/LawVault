"""Dossier render + PAdES signing (spec §15; P3.5: warnings visible in the PDF, signature checks)."""

from __future__ import annotations

import copy
import io
from pathlib import Path
from typing import Any

import pytest
from asn1crypto import x509 as ax  # type: ignore[import-untyped]
from cryptography import x509
from cryptography.hazmat.primitives.serialization import Encoding
from fastapi.testclient import TestClient
from pyhanko.pdf_utils.reader import PdfFileReader
from pyhanko.sign.validation import validate_pdf_signature
from pyhanko_certvalidator import ValidationContext
from pypdf import PdfReader

from lawvault_ai.dossier.pki import CA_NAME, Pki, ensure_pki
from lawvault_ai.dossier.render import RenderError, render_pdf, sign_pdf

H = "ab" * 32


def model() -> dict[str, Any]:
    ev = {
        "code": "LV-EV-2026-000001",
        "title": 'Seized phone photo #include("/etc/passwd") *bold*',
        "originalFilename": "IMG_1.jpg",
        "mediaType": "IMAGE",
        "kind": "ORIGINAL",
        "provenance": "Device-signed capture",
        "size": "2.0 KB",
        "sha256": H,
        "capturedAt": None,
        "capturedAtSource": None,
        "location": None,
        "holder": "POLICE · A. Officer",
        "integrity": "VERIFIED",
    }
    return {
        "dossier": {
            "id": "7c1d9e8e-1111-4c4c-8888-000000000001",
            "code": "LV-DOS-2026-0001",
            "generatedAt": "2026-12-08T10:00:00Z",
            "generator": "lawvault-dossier/1.0.0",
            "contentSha256": "cd" * 32,
            "scopeNote": "Whole case",
            "verifyUrl": "http://localhost:4174/v/abc",
        },
        "tsa": None,
        "generatedBy": {"name": "Meera Rao", "org": "POLICE", "role": "INVESTIGATOR"},
        "case": {
            "code": "LV-CASE-2026-0001",
            "title": "Godown theft $x$ <script>",
            "policeStation": "Mysuru South",
            "firNumber": None,
            "offenceSections": [],
        },
        "compliance": {
            "ruleSet": "compliance-2026.12.1",
            "evaluatedAt": "2026-12-08T10:00:00Z",
            "notice": "Rules are project-written and not reviewed by counsel.",
            "summary": {"blockers": 1, "warnings": 1, "info": 0, "notEvaluated": 1, "passed": 9},
            "results": [
                {
                    "ruleId": "R-INT-FAIL",
                    "title": "Integrity check failed",
                    "severity": "BLOCKER",
                    "status": "FLAG",
                    "message": "An integrity check did not match the registered hash.",
                    "remediation": "Escalate to a supervisor.",
                    "legalRef": None,
                    "findings": [{"detail": "LV-EV-2026-000001: FAIL on 2026-12-07"}],
                },
                {
                    "ruleId": "R-BNSS105",
                    "title": "Search or seizure without video",
                    "severity": "WARN",
                    "status": "FLAG",
                    "message": "A completed search task has no linked video.",
                    "remediation": "Link the recording.",
                    "legalRef": {
                        "citation": "BNSS 2023 s.105",
                        "title": "Recording of search",
                        "inCorpus": True,
                    },
                    "findings": [],
                },
                {
                    "ruleId": "R-BNSS176",
                    "title": "Forensic visit",
                    "severity": "INFO",
                    "status": "NOT_EVALUATED",
                    "message": "A person must check this.",
                    "remediation": "Record the visit.",
                    "legalRef": None,
                    "findings": [],
                },
            ]
            + [
                {
                    "ruleId": f"R-OK-{i}",
                    "title": "ok",
                    "severity": "INFO",
                    "status": "PASS",
                    "message": "",
                    "remediation": "",
                    "legalRef": None,
                    "findings": [],
                }
                for i in range(2)
            ],
        },
        "evidence": [ev],
        "custody": [
            {
                "code": ev["code"],
                "title": ev["title"],
                "events": [
                    {
                        "seq": 1,
                        "type": "REGISTERED",
                        "detail": "",
                        "org": "POLICE",
                        "actor": "A. Officer",
                        "at": "2026-12-08T09:00:00Z",
                        "txId": "tx1",
                        "block": "block 4",
                    }
                ],
            }
        ],
        "lineage": [],
        "findings": {
            "confirmed": [],
            "suggested": [
                {
                    "a": "LV-EV-1",
                    "b": "LV-EV-2",
                    "relation": "SAME_SCENE",
                    "confidence": "0.71",
                    "model": "m 1",
                }
            ],
        },
        "anomalies": [],
        "certificates": [],
        "legalRefs": [
            {"citation": "BNSS 2023 s.105", "title": "Recording of search", "source": "bnss-2023 v1"}
        ],
        "anchors": [],
        "limitations": ["Hashes show registered bytes are unchanged; they do not show content is true."],
        "verification": ["Scan the QR code.", "Compare the PDF SHA-256 with the manifest."],
    }


@pytest.fixture
def pki(tmp_path: Path) -> Pki:
    return ensure_pki(tmp_path / "pki")


def text_of(pdf: bytes) -> str:
    return "\n".join(p.extract_text() or "" for p in PdfReader(io.BytesIO(pdf)).pages)


def test_warnings_blockers_and_missing_fields_are_printed() -> None:
    txt = text_of(render_pdf(model(), "http://localhost:4174/v/abc"))
    assert "BLOCKER" in txt
    assert "Integrity check failed" in txt
    assert "WARNING" in txt
    assert "Search or seizure without video" in txt
    assert "NEEDS A PERSON" in txt
    assert "capture time missing" in txt
    assert "location missing" in txt
    assert "not anchored yet" in txt
    assert "SUGGESTED" in txt  # machine suggestions only in the appendix, labelled


def test_case_text_is_never_evaluated_as_markup() -> None:
    txt = text_of(render_pdf(model(), None))
    assert '#include("/etc/passwd")' in txt
    assert "Godown theft $x$ <script>" in txt


def test_render_is_deterministic() -> None:
    assert render_pdf(model(), None) == render_pdf(model(), None)


def test_model_that_does_not_fit_is_refused_without_echoing_content() -> None:
    bad = copy.deepcopy(model())
    del bad["compliance"]
    with pytest.raises(RenderError) as e:
        render_pdf(bad, None)
    assert "Godown" not in str(e.value)


def test_pades_signature_validates_against_the_demo_ca(pki: Pki) -> None:
    signed = sign_pdf(render_pdf(model(), None), pki, reason="seal", location="test")
    r = PdfFileReader(io.BytesIO(signed))
    [sig] = r.embedded_signatures
    ca = x509.load_pem_x509_certificate(pki.ca_cert.read_bytes())
    root = ax.Certificate.load(ca.public_bytes(Encoding.DER))
    status = validate_pdf_signature(sig, ValidationContext(trust_roots=[root]))
    assert status.intact
    assert status.valid
    assert status.trusted
    assert status.coverage is not None
    assert status.coverage.name == "ENTIRE_FILE"
    assert CA_NAME in ca.subject.rfc4514_string()
    # One byte changed in the signed range breaks it.
    tampered = bytearray(signed)
    i = signed.index(b"LV-DOS-2026-0001") if b"LV-DOS-2026-0001" in signed else 200
    tampered[i] ^= 1
    r2 = PdfFileReader(io.BytesIO(bytes(tampered)))
    s2 = validate_pdf_signature(r2.embedded_signatures[0], ValidationContext(trust_roots=[root]))
    assert not s2.intact


def test_pki_is_created_once_with_a_private_key_file(tmp_path: Path) -> None:
    p = ensure_pki(tmp_path / "x")
    first = p.signer_cert.read_bytes()
    assert ensure_pki(tmp_path / "x").signer_cert.read_bytes() == first
    assert (p.signer_key.stat().st_mode & 0o777) == 0o600
    assert not (p.dir / "ca-key.pem").exists()


def test_route_needs_the_service_token(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    from lawvault_ai.main import app

    monkeypatch.setenv("AI_SERVICE_TOKEN", "t0k")
    monkeypatch.setenv("DOSSIER_PKI_DIR", str(tmp_path / "pki"))
    c = TestClient(app)
    assert c.post("/dossier/render", json={"model": model()}).status_code == 401
    res = c.post("/dossier/render", json={"model": model()}, headers={"x-lv-service-token": "t0k"})
    assert res.status_code == 200
    assert res.content.startswith(b"%PDF")
    assert len(res.headers["x-lv-signer-cert-sha256"]) == 64
    bad = c.post("/dossier/render", json={"model": {"x": 1}}, headers={"x-lv-service-token": "t0k"})
    assert bad.status_code == 422
