# ADR-008: Evidence graph — candidate retrieval window, graph access path, deferred blocks

- **Status:** Accepted
- **Date:** 2026-12-04
- **Milestone:** P2.5
- **Spec sections affected:** §6.2, §13.5, §22.1 (E2)

## Context

§13.5 lists candidate blocks with "time bucket overlap (sliding windows, e.g. ±30 min, configurable per case)" and
"embedding ANN neighbours (pgvector)". The first E2 run with ±30-60 min windows kept 0.66-0.71 of true pairs and
found ~6 points fewer links end to end than scoring all pairs; a ±4-8 h window found exactly as many links as all
pairs at N ≤ 500 with ~17 % more candidates. No text embeddings exist yet (legal RAG embeddings arrive in Phase 3).

## Decision

- Default time block: 4-hour buckets, an item also matching the neighbouring buckets (≈ ±4-8 h). The window is a
  parameter of `candidates()` so it can be set per case; E2 reports the ±30-60 min window as a sensitivity row.
- Embedding ANN block: deferred until embeddings exist; the other blocks (place, entity, device, collector, pHash
  LSH, hash) are implemented.
- Graph access: Neo4j is written by the AI worker and read by the AI service (`GET /graph/cases/{id}`, service
  token); the API authorizes (`correlation.review`), audits (`graph.view`) and validates the response against its
  contract — the browser never talks to Neo4j.
- Communities: NetworkX Louvain (seed 7) over CONFIRMED (weight 1) and SUGGESTED links with confidence ≥ 0.7;
  rejected / inconclusive / Unrelated links never group items. Impossible travel: > 150 km/h between consecutive
  located steps.

## Consequences

- Positive: candidate retrieval loses no links relative to all-pairs on the synthetic set while cutting scored
  pairs by > 99 % at N = 2 000.
- Negative / risks: the window was chosen on synthetic scenarios (follow-up phases up to ~10 h); real cases with
  longer gaps need a wider per-case window or the deferred embedding block.
- Follow-ups: per-case window setting in the case UI; embedding ANN block with pgvector (Phase 3).

## Alternatives considered

- Keep ±30 min (spec example) — measurably lower recall for no meaningful speed gain.
- No time block at all (place/entity/device only) — misses same-time links between unrelated sources.
