# ADR-009: Tamper screening — rule tolerances, ELA threshold, review workflow

- **Status:** Accepted
- **Date:** 2026-12-04
- **Milestone:** P2.6
- **Spec sections affected:** §8 (Anomaly), §13.6, §22.1 (E3)

## Context

§13.6 lists the checks (ELA; EXIF time vs device claim vs server receipt; EXIF GPS vs app GPS; editing software
tag; PDF modified before created; container vs extension; resolution/codec changes in video) but gives no
tolerances or ELA threshold. These are engineering parameters, not legal content, and every output is a "flagged
for review" prompt that never blocks registration.

## Decision

- Rule set `tamper-rules-1` (`services/ai/lawvault_ai/tamper/rules.py`), run by the AI worker after content
  analysis of each original, recorded as its own provenance run (`pipeline = tamper`, config = all tolerances):
  - EXIF capture time vs a device/TSA/manual capture claim: flag beyond **±5 min**. EXIF without an offset is read
    as IST (+05:30) and the flag says the offset was assumed.
  - EXIF capture time later than server receipt by more than **5 min**.
  - EXIF GPS vs app GPS/network fix: flag beyond **max(250 m, 3 × reported accuracy)**.
  - Editing software named in Software / CreatorTool / ProcessingSoftware / HistorySoftwareAgent / Producer
    (fixed list of editors; desktop PDF creators are not on it).
  - PDF ModDate earlier than CreationDate by more than **60 s**.
  - Detected container (exiftool) vs file-name extension, else vs declared MIME type.
  - Video: more than one keyframe resolution in the first video stream, or video streams that differ.
- ELA score `ela-block-1`: 16×16 block resave error (quality 90, as the spec says) divided by block edge energy;
  ELA_SUSPECT at **score ≥ 0.80**, the lowest threshold with clean false-positive rate ≤ 5 % on the E3 calibration
  split. E3 shows the score barely separates spliced from clean (held-out ROC-AUC 0.67, detection ≈ 2 % at that
  threshold); it is kept because the spec asks for it and the heatmap helps an examiner.
- Storage: `Anomaly` rows unique per (evidence, rule). A re-run updates or removes OPEN flags only; DISMISSED,
  ESCALATED and CONFIRMED flags are never overwritten. Review needs a note; DISMISSED and CONFIRMED are final,
  ESCALATED can still be dismissed or confirmed. Access uses the `analysis.run` policy (case members, shared
  forensic analysts); views and reviews are audited (`anomaly.list`, `anomaly.review`, `anomaly.flag`).
- Deepfake detection (spec MAY) is not implemented in Phase 2.

## Consequences

- Positive: every flag names its rule, engine, version, inputs compared and limitations; clean files raise
  no metadata flags in `make tamper-check`.
- Negative / risks: tolerances are not validated on field data; time-zone assumptions will flag devices set to
  other zones; the ELA flag is weak.
- Follow-ups: per-case tolerance overrides; deepfake detector (pinned in the registry, run on request); insider
  access (Isolation Forest) in Phase 4 reuses the same Anomaly table (`userId`, `INSIDER_ACCESS`).

## Alternatives considered

- JPEG-ghost or raw block-error ELA scores — lower ROC-AUC on the same benchmark (0.61, 0.56).
- Blocking or quarantining flagged items — rejected by the spec ("never block registration").
