"""Inspect a dossier PDF for the acceptance script: its text and its PAdES signatures.

``python -m lawvault_ai.dossier.inspect FILE`` prints JSON {text, signatures: [{field, intact, coverage,
signerCertSha256, signer}]}. Integrity only: trust in the demo CA is not asserted here."""

from __future__ import annotations

import hashlib
import io
import json
import sys

from pyhanko.pdf_utils.reader import PdfFileReader
from pyhanko.sign.validation import validate_pdf_signature
from pyhanko_certvalidator import ValidationContext
from pypdf import PdfReader


def inspect(data: bytes) -> dict[str, object]:
    text = "\n".join(p.extract_text() or "" for p in PdfReader(io.BytesIO(data)).pages)
    sigs = []
    for s in PdfFileReader(io.BytesIO(data)).embedded_signatures:
        st = validate_pdf_signature(s, ValidationContext(allow_fetching=False))
        cert = s.signer_cert
        sigs.append(
            {
                "field": s.field_name,
                "intact": bool(st.intact and st.valid),
                "coverage": st.coverage.name if st.coverage else None,
                "signerCertSha256": hashlib.sha256(cert.dump()).hexdigest(),
                "signer": cert.subject.human_friendly,
            }
        )
    return {"text": text, "signatures": sigs}


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as f:
        print(json.dumps(inspect(f.read())))
