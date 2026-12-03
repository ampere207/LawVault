"""ELA block score: how much one region of a JPEG resaves differently from the rest of the image.

The heatmap is the per-pixel resave difference (steps.ela). The score summarises it per 16x16 block, divided
by the block's own edge energy (sharp edges and text resave badly in any JPEG), then looks for a 2x2-block
region far above the image's typical ratio. A high score suggests a region with a different compression
history (pasted or retouched) but resizing, filters and recompression do the same: a screening signal only
(E3: weak separation)."""

from __future__ import annotations

from typing import Any

import numpy as np

ELA_VERSION = "ela-block-1"
BLOCK = 16
EDGE_FLOOR = 2.0


def _blocks(a: np.ndarray) -> np.ndarray:
    h, w = (a.shape[0] // BLOCK) * BLOCK, (a.shape[1] // BLOCK) * BLOCK
    return a[:h, :w].reshape(h // BLOCK, BLOCK, w // BLOCK, BLOCK).mean(axis=(1, 3))


def block_score(diff_gray: Any, edges_gray: Any) -> dict[str, float]:  # noqa: ANN401 — PIL images
    """Score in [0, 1] from the grayscale ELA difference (raw, not amplified) and an edge map of the
    original."""
    e = _blocks(np.asarray(diff_gray, dtype=np.float64))
    t = _blocks(np.abs(np.asarray(edges_gray, dtype=np.float64)))
    if e.shape[0] < 2 or e.shape[1] < 2:
        return {"score": 0.0, "ratioMedian": 0.0, "ratioMax": 0.0, "blockMedian": 0.0}
    rat = e / (t + EDGE_FLOOR)
    med = float(np.median(rat))
    region = (rat[:-1, :-1] + rat[1:, :-1] + rat[:-1, 1:] + rat[1:, 1:]) / 4
    top = float(region.max())
    score = (top - med) / (top + med + 1e-6)
    return {
        "score": round(max(0.0, min(1.0, score)), 4),
        "ratioMedian": round(med, 4),
        "ratioMax": round(top, 4),
        "blockMedian": round(float(np.median(e)), 3),
    }
