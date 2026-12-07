"""Plain text of a registered statute PDF for the legal ingest (spec §14.1).

Run as ``python -m lawvault_ai.legal.pdftext FILE``; prints every page in layout mode, so a section's first
line (``103. Title.—(1) …``) stays on one line. The caller has already checked the file's SHA-256 against
docs/legal/sources.yaml."""

from __future__ import annotations

import sys

from pypdf import PdfReader


def pdf_text(path: str) -> str:
    reader = PdfReader(path)
    pages = []
    for page in reader.pages:
        try:
            pages.append(page.extract_text(extraction_mode="layout") or "")
        except Exception:  # fall back to plain mode for pages layout mode cannot read
            pages.append(page.extract_text() or "")
    return "\n".join(pages)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: python -m lawvault_ai.legal.pdftext FILE.pdf")
    sys.stdout.write(pdf_text(sys.argv[1]))
