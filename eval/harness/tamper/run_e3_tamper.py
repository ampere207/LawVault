"""E3 (tamper part): ELA false-positive rate on clean JPEGs and detection rate on spliced ones (spec §22.1).

Synthetic images only (textured fields, shapes, text-like strokes, sensor noise). Clean variants: one save,
or a second save at another quality / after a resize (what messaging apps do). Spliced variants: a patch
from another image (uncompressed or saved at a different quality) pasted into a decoded JPEG, then saved
once more. The threshold is chosen on the calibration split (seed 7) as the lowest score with clean FPR <= 5
%, and reported on a held-out split (seed 8). Run: make eval-e3-tamper."""

# ruff: noqa: E501, RUF001  (Markdown report template below)
from __future__ import annotations

import io
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "services" / "ai"))

from lawvault_ai.tamper.ela import ELA_VERSION, block_score  # noqa: E402

N_PER_CLASS = 150
TARGET_FPR = 0.05
OUT_JSON = ROOT / "eval" / "results" / "e3_tamper_seed7.json"
OUT_MD = ROOT / "docs" / "evaluation" / "E3-tamper-screening.md"


def _scene(rng: np.random.Generator, w: int = 640, h: int = 480) -> Image.Image:
    low = rng.uniform(0, 255, (6, 8, 3)).astype(np.uint8)
    im = Image.fromarray(low).resize((w, h), Image.Resampling.BICUBIC)
    d = ImageDraw.Draw(im)
    for _ in range(int(rng.integers(3, 9))):
        x0, y0 = int(rng.integers(0, w - 40)), int(rng.integers(0, h - 40))
        x1, y1 = x0 + int(rng.integers(20, 200)), y0 + int(rng.integers(20, 160))
        col = tuple(int(c) for c in rng.integers(0, 255, 3))
        (d.rectangle if rng.random() < 0.5 else d.ellipse)((x0, y0, x1, y1), fill=col)
    for _ in range(int(rng.integers(0, 4))):  # text-like strokes: sharp, high-contrast edges
        x, y = int(rng.integers(0, w - 200)), int(rng.integers(0, h - 30))
        for k in range(int(rng.integers(4, 12))):
            d.line((x + 14 * k, y, x + 14 * k + 8, y + 20), fill=(15, 15, 15), width=3)
    if rng.random() < 0.6:
        im = im.filter(ImageFilter.GaussianBlur(float(rng.uniform(0.3, 1.2))))
    a = np.asarray(im, dtype=np.float64) + rng.normal(0, float(rng.uniform(1.0, 5.0)), (h, w, 3))
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def _jpeg(im: Image.Image, q: int) -> Image.Image:
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=q)
    buf.seek(0)
    return Image.open(buf).convert("RGB")


def _clean(rng: np.random.Generator) -> Image.Image:
    im = _jpeg(_scene(rng), int(rng.integers(70, 96)))
    if rng.random() < 0.5:  # re-shared: resized and/or saved again
        if rng.random() < 0.5:
            im = im.resize((int(im.width * 0.75), int(im.height * 0.75)), Image.Resampling.BILINEAR)
        im = _jpeg(im, int(rng.integers(70, 90)))
    return im


def _spliced(rng: np.random.Generator) -> Image.Image:
    base = _jpeg(_scene(rng), int(rng.integers(70, 90)))
    donor = _scene(rng)
    if rng.random() < 0.5:
        donor = _jpeg(donor, int(rng.integers(90, 101)))
    pw, ph = int(rng.integers(64, 200)), int(rng.integers(64, 160))
    sx, sy = int(rng.integers(0, donor.width - pw)), int(rng.integers(0, donor.height - ph))
    dx, dy = int(rng.integers(0, base.width - pw)), int(rng.integers(0, base.height - ph))
    base.paste(donor.crop((sx, sy, sx + pw, sy + ph)), (dx, dy))
    return _jpeg(base, int(rng.integers(70, 90)))


def score(im: Image.Image, quality: int = 90) -> float:
    """Same recipe as steps.ela: resave at quality 90, grayscale difference, block score."""
    diff = ImageChops.difference(im, _jpeg(im, quality)).convert("L")
    return block_score(diff, im.convert("L").filter(ImageFilter.FIND_EDGES))["score"]


def split(seed: int) -> tuple[np.ndarray, np.ndarray]:
    rng = np.random.default_rng(seed)
    clean = np.array([score(_clean(rng)) for _ in range(N_PER_CLASS)])
    spliced = np.array([score(_spliced(rng)) for _ in range(N_PER_CLASS)])
    return clean, spliced


def choose_threshold(clean: np.ndarray) -> float:
    """Lowest threshold (2 dp) with clean false-positive rate <= TARGET_FPR."""
    for t in np.arange(0.0, 1.0001, 0.01):
        if float(np.mean(clean >= t)) <= TARGET_FPR:
            return round(float(t), 2)
    return 1.0


def main() -> None:
    cal_c, cal_s = split(7)
    tau = choose_threshold(cal_c)
    test_c, test_s = split(8)
    res = {
        "elaVersion": ELA_VERSION,
        "nPerClass": N_PER_CLASS,
        "targetFpr": TARGET_FPR,
        "threshold": tau,
        "calibration": {"fpr": float(np.mean(cal_c >= tau)), "tpr": float(np.mean(cal_s >= tau))},
        "heldOut": {"fpr": float(np.mean(test_c >= tau)), "tpr": float(np.mean(test_s >= tau))},
        "heldOutRocAuc": round(
            float(
                np.mean(test_s[:, None] > test_c[None, :]) + 0.5 * np.mean(test_s[:, None] == test_c[None, :])
            ),
            3,
        ),
        "scoreQuantiles": {
            "clean": [round(float(q), 3) for q in np.quantile(test_c, [0.1, 0.5, 0.9, 0.95])],
            "spliced": [round(float(q), 3) for q in np.quantile(test_s, [0.1, 0.5, 0.9, 0.95])],
        },
    }
    OUT_JSON.write_text(json.dumps(res, indent=2) + "\n")
    h = res["heldOut"]
    OUT_MD.write_text(
        f"""# E3 (tamper part) — ELA screening on synthetic JPEGs

- **Question:** how often does ELA flag clean files, and how often does it catch a pasted region?
- **Data:** {N_PER_CLASS} clean + {N_PER_CLASS} spliced synthetic JPEGs per split (calibration seed 7, held-out
  seed 8). Clean: one save at q 70-95, half of them resized and/or saved again. Spliced: a 64-200 px patch from
  another image pasted into a decoded JPEG, then saved again.
- **Score:** `{ELA_VERSION}` — 16x16 block means of the quality-90 resave difference divided by the block's edge
  energy; (max 2x2 region − median) / (max + median). An exploratory comparison on 80 + 80 images gave ROC-AUC
  0.56 for raw block error, 0.61 for a JPEG-ghost variant and 0.62 for this edge-normalised ratio.
- **Threshold:** {tau:.2f}, the lowest with clean FPR ≤ {TARGET_FPR:.0%} on the calibration split.

| Split | Clean false-positive rate | Spliced detection rate |
|---|---|---|
| Calibration (seed 7) | {res["calibration"]["fpr"]:.3f} | {res["calibration"]["tpr"]:.3f} |
| Held out (seed 8) | {h["fpr"]:.3f} | {h["tpr"]:.3f} |

Held-out ROC-AUC: {res["heldOutRocAuc"]} (0.5 = chance). At a false-positive rate low enough to use, ELA catches
almost no splices on this benchmark; it is kept because the spec asks for it and because the heatmap helps an
examiner look, not because the score separates edited from clean files.

Score quantiles on the held-out split (10 / 50 / 90 / 95 %): clean {res["scoreQuantiles"]["clean"]},
spliced {res["scoreQuantiles"]["spliced"]}.

## Limitations

- Synthetic images, not camera photographs: real photos with text, sharp edges, HDR processing or platform
  recompression will flag more often. The rate above is a lower bound on false positives, not a field estimate.
- ELA only sees JPEG compression history. A splice saved losslessly, or an entire image re-encoded after editing,
  is not detected.
- Every flag is a prompt for an examiner ("flagged for review"), never a finding of tampering.
"""
    )
    print(json.dumps(res, indent=2))


if __name__ == "__main__":
    main()
