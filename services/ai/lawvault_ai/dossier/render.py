"""Dossier PDF: Typst render (spec §15.1) then a PAdES signature (spec §15.2).

The case model goes to Typst as one JSON string in sys.inputs and the template only inserts its values as
text, so evidence titles, OCR text or notes can never become Typst markup. Fonts are the bundled OFL fonts
(system fonts ignored), so the output does not depend on the host."""

from __future__ import annotations

import hashlib
import io
import json
from pathlib import Path
from typing import Any

import segno
import typst
from pyhanko.pdf_utils.incremental_writer import IncrementalPdfFileWriter
from pyhanko.sign import fields, signers

from lawvault_ai.dossier.pki import Pki

HERE = Path(__file__).parent
FONTS = HERE / "fonts"
TEMPLATE = HERE / "template.typ"
FIELD = "LawVaultDossier"


class RenderError(Exception):
    """The model did not fit the template. The message never carries case content."""


def qr_svg(url: str) -> str:
    buf = io.BytesIO()
    segno.make(url, error="m").save(buf, kind="svg", scale=4, border=2, dark="#11151D", xmldecl=False)
    return buf.getvalue().decode()


def render_pdf(model: dict[str, Any], qr_url: str | None) -> bytes:
    inputs = {"data": json.dumps(model, ensure_ascii=False)}
    if qr_url:
        inputs["qr"] = qr_svg(qr_url)
    try:
        out = typst.compile(
            str(TEMPLATE), font_paths=[str(FONTS)], ignore_system_fonts=True, sys_inputs=inputs
        )
    except Exception as e:  # typst raises its own error types; keep content out of the message
        raise RenderError("dossier model does not match the template") from e
    assert isinstance(out, bytes)
    return out


def sign_pdf(pdf: bytes, pki: Pki, *, reason: str, location: str) -> bytes:
    signer = signers.SimpleSigner.load(  # type: ignore[no-untyped-call]
        str(pki.signer_key), str(pki.signer_cert), ca_chain_files=(str(pki.ca_cert),)
    )
    if signer is None:
        raise RuntimeError("dossier signing key could not be loaded")
    meta = signers.PdfSignatureMetadata(
        field_name=FIELD,
        subfilter=fields.SigSeedSubFilter.PADES,
        md_algorithm="sha256",
        reason=reason,
        location=location,
    )
    out = signers.sign_pdf(IncrementalPdfFileWriter(io.BytesIO(pdf)), meta, signer=signer)
    signed: bytes = out.getvalue()
    return signed


def cert_sha256(pki: Pki) -> str:
    from cryptography import x509
    from cryptography.hazmat.primitives import serialization

    cert = x509.load_pem_x509_certificate(pki.signer_cert.read_bytes())
    return hashlib.sha256(cert.public_bytes(serialization.Encoding.DER)).hexdigest()
