# ADR-007: Learned correlation — operating point, success criteria and E1 protocol

- **Status:** Accepted
- **Date:** 2026-12-04 (fixed before the first E1 learned run)
- **Milestone:** P2.4
- **Spec sections affected:** §13.4 B–D, §22.1 (E1), §22.3

## Context

§13.4 C asks for per-class decision thresholds at a documented operating point, decided before final testing; it
gives "maximise Supplementary recall s.t. precision ≥ 0.75" as the example. §22.3 asks for the success criteria to
be fixed in an ADR before testing. Some §13.4 B features have no counterpart in the synthetic set.

## Decision

- **Operating point:** applied to isotonic-calibrated probabilities, in this order: Duplicate if p ≥ 0.5; else
  Related if p ≥ τ_R, where τ_R maximises Related F1 on inner out-of-fold scores; else Supplementary if p ≥ τ_S,
  where τ_S is the lowest threshold whose out-of-fold Supplementary precision is **≥ 0.75** (maximum recall at that
  floor; if no threshold reaches it, max-F1 and the miss is recorded); else Unrelated.
- **Success criteria (E1):** on the same pairs, learned (metadata + content) Supplementary recall > baseline, with
  Supplementary precision ≥ 0.75, and Duplicate and Related F1 not below the baseline's.
- **Protocol:** generator v2 `paper` profile, seed 7, 10 cases per template; outer 5-fold GroupKFold by case
  (decoys grouped with the case they were planted beside); grid, calibration and thresholds on inner 4-fold grouped
  CV of the training cases only. Same-case is not a feature (it defines the synthetic label; in production all
  scored pairs are already within one case).
- **Explanations:** XGBoost's built-in exact TreeSHAP (`pred_contribs`) instead of the `shap` package — same
  algorithm, one dependency fewer.
- **Features not built yet:** timestamp/location source one-hots and accuracy, embedding cosine, audio
  fingerprints, same task / task type, size ratio (no such fields in the synthetic set; spec MAY for some).
  Text similarity is term-frequency cosine (no IDF, no embeddings).

## Consequences

- Positive: the comparison is fixed in advance; every threshold is reproducible from the training folds.
- Negative / risks: content signals are simulated, so E1 shows what the method can do with P2.3-style signals, not
  real-world accuracy; investigator labels from the review queue are needed for that.
- Follow-ups: retrain with investigator labels (`make retrain`), report them separately (label provenance).

## Alternatives considered

- Argmax decisions (no thresholds) — gives no control over Supplementary precision.
- Precision floor 0.90 (the paper's Supplementary precision) — would leave little room for recall on noisy data;
  0.75 is the spec's own example and keeps three in four suggested weak links correct.
