"""Plain text of a registered statute PDF for the legal ingest (spec §14.1).

Run as ``python -m lawvault_ai.legal.pdftext FILE``; prints every page in layout mode, so a section's first
line (``103. Title.—(1) …``) stays on one line. The caller has already checked the file's SHA-256 against
docs/legal/sources.yaml."""

from __future__ import annotations

import sys

from pypdf import PdfReader

PLAIN_PAGE = "[[plain-page]]"  # must match PLAIN_PAGE in apps/api/src/modules/legal/parse.ts


def pdf_text(path: str) -> str:
    """Pages are separated by a form feed. A page layout mode cannot read (it fails, or returns far less text
    than plain mode, as on some Gazette first pages) is given in plain mode, marked with PLAIN_PAGE."""
    reader = PdfReader(path)
    pages = []
    for page in reader.pages:
        plain = page.extract_text() or ""
        try:
            layout = page.extract_text(extraction_mode="layout") or ""
        except Exception:
            layout = ""
        if len(layout.split()) < 0.3 * len(plain.split()):
            pages.append(f"{PLAIN_PAGE}\n{plain}")
        else:
            pages.append(layout)
    return "\n\f".join(pages)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: python -m lawvault_ai.legal.pdftext FILE.pdf")
    sys.stdout.write(pdf_text(sys.argv[1]))
