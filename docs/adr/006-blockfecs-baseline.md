# ADR-006: BlockFECS baseline — values from the paper, assumptions for the gaps

- **Status:** Accepted
- **Date:** 2026-12-03
- **Milestone:** P1.7
- **Spec sections affected:** §13.4 A, §21 (E1)

## Context

The spec marks the BlockFECS rule details `[VERIFY]`. They were read from the paper itself (Igonor, Amin & Garg 2026,
Forensic Sciences 6(3) 59, doi:10.3390/forensicsci6030059, HTML full text including the MathJax source of
Algorithm 1) on 2026-12-03. The paper states: weights time 0.40, location 0.30, device 0.15, user 0.10, file hash
1.00 (Algorithm 1 line 1, Table 2, §2.2); tolerances Δt = 3 min, Δm = 30 m (Algorithm 1 line 2, §3.1.1); simTime =
1 if |Δt| ≤ Δt; simLoc = max(0, 1 − haversine/Δm); device, user and hash are exact matches, hash also non-empty
(lines 8–13); score is the weighted sum (line 14); labels in order Duplicate if simHash = 1, Related if score ≥ 0.70,
Supplementary if score ≥ 0.40, otherwise Unrelated (lines 15–23, §2.3.2); the location reason needs simLoc > 0.8.

Not stated: how a missing field is compared, and the Earth radius used for haversine.

## Decision

- Use the stated values exactly (`services/ai/config/baseline_blockfecs.yaml`, each with its citation).
- A missing timestamp, location, device id, user id or hash contributes 0 (it never "matches"), consistent with the
  paper's explicit non-empty check on the hash.
- Haversine uses the IUGG mean Earth radius, 6 371 008.8 m (sub-millimetre effect at 30 m).
- The evaluation set is our own synthetic generator (labels from how items were generated), not the paper's
  TON_IoT-derived set; the differences are listed in `docs/evaluation/E1-baseline-blockfecs.md`.

## Consequences

- Positive: the baseline is reproducible and every number traces to the paper or to this ADR.
- Negative / risks: absolute metrics are not comparable with the paper's Table 5; only baseline-vs-learned on the
  same pairs (P2.4) is.
- Follow-ups: P2.4 runs the learned model on the same generator output and seeds.

## Alternatives considered

- Treat a missing field as a match or as neutral (renormalised weights) — not what the paper's equality tests do.
