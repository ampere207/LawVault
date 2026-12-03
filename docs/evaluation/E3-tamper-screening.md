# E3 (tamper part) — ELA screening on synthetic JPEGs

- **Question:** how often does ELA flag clean files, and how often does it catch a pasted region?
- **Data:** 150 clean + 150 spliced synthetic JPEGs per split (calibration seed 7, held-out
  seed 8). Clean: one save at q 70-95, half of them resized and/or saved again. Spliced: a 64-200 px patch from
  another image pasted into a decoded JPEG, then saved again.
- **Score:** `ela-block-1` — 16x16 block means of the quality-90 resave difference divided by the block's edge
  energy; (max 2x2 region − median) / (max + median). An exploratory comparison on 80 + 80 images gave ROC-AUC
  0.56 for raw block error, 0.61 for a JPEG-ghost variant and 0.62 for this edge-normalised ratio.
- **Threshold:** 0.80, the lowest with clean FPR ≤ 5% on the calibration split.

| Split                | Clean false-positive rate | Spliced detection rate |
| -------------------- | ------------------------- | ---------------------- |
| Calibration (seed 7) | 0.040                     | 0.027                  |
| Held out (seed 8)    | 0.027                     | 0.020                  |

Held-out ROC-AUC: 0.669 (0.5 = chance). At a false-positive rate low enough to use, ELA catches
almost no splices on this benchmark; it is kept because the spec asks for it and because the heatmap helps an
examiner look, not because the score separates edited from clean files.

Score quantiles on the held-out split (10 / 50 / 90 / 95 %): clean [0.412, 0.598, 0.726, 0.752],
spliced [0.502, 0.665, 0.767, 0.781].

## Limitations

- Synthetic images, not camera photographs: real photos with text, sharp edges, HDR processing or platform
  recompression will flag more often. The rate above is a lower bound on false positives, not a field estimate.
- ELA only sees JPEG compression history. A splice saved losslessly, or an entire image re-encoded after editing,
  is not detected.
- Every flag is a prompt for an examiner ("flagged for review"), never a finding of tampering.
