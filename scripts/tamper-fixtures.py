"""Synthetic fixtures for `make tamper-check` (P2.6): one clean photo and two with injected inconsistencies.

edited.jpg  — EXIF Software names an editor and DateTimeOriginal is years after any upload (2031).
receipt.png — JPEG bytes behind a .png name (container vs extension).
clean.jpg   — a plain camera-like JPEG with a plausible past capture time.
Usage: python scripts/tamper-fixtures.py <out-dir>"""

from __future__ import annotations

import io
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw


def photo(seed: int) -> Image.Image:
    rng = np.random.default_rng(seed)
    low = rng.uniform(40, 220, (6, 8, 3)).astype(np.uint8)
    im = Image.fromarray(low).resize((800, 600), Image.Resampling.BICUBIC)
    d = ImageDraw.Draw(im)
    d.rectangle((120, 140, 420, 380), fill=(200, 196, 180))
    d.ellipse((480, 200, 700, 420), fill=(60, 90, 140))
    a = np.asarray(im, dtype=np.float64) + rng.normal(0, 3.0, (600, 800, 3))
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def save(im: Image.Image, path: Path, software: str | None, when: str) -> None:
    exif = Image.Exif()
    exif[0x8769] = {0x9003: when}  # ExifIFD → DateTimeOriginal
    exif[0x010F] = "LawVault"  # Make
    exif[0x0110] = "Fixture cam"  # Model
    if software:
        exif[0x0131] = software
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=88, exif=exif)
    path.write_bytes(buf.getvalue())


def main() -> None:
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "infra/.data/tamper-fixtures")
    out.mkdir(parents=True, exist_ok=True)
    save(photo(1), out / "edited.jpg", "Adobe Photoshop 25.0 (Windows)", "2031:01:01 10:00:00")
    save(photo(2), out / "receipt.png", None, "2026:11:30 18:20:00")
    save(photo(3), out / "clean.jpg", None, "2026:11:30 18:25:00")
    print(f"fixtures in {out}")


if __name__ == "__main__":
    main()
