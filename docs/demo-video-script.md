# LawVault demo video script (P4.4)

About 10 minutes. It follows the seven journeys in spec §3.4, in order. Every person, case and file in the video is
fictional or synthetic (seeded personas, spec §3.3). Record at 1440 px wide for the web, and record the phone with
screen mirroring.

## Before recording

1. Start everything: `make up` (it also starts Ollama), then `make fabric-up`. `make ps` should show every
   service healthy.
2. If the personas don't exist yet, run `make seed`. Their TOTP secrets are printed once. Keep them off camera, and
   blur any authenticator app or password field shown on screen.
3. Run `make ai-worker` in its own terminal, for OCR and plate detection in journey 3.
4. Run `make demo` once as a dry run. It creates a fresh case and ends by tampering with that case's own item, so it
   is safe on the demo stack and doesn't touch other cases.
5. Have ready:
   - the phone (`make mobile-run`, airplane mode off);
   - the verify portal (`make verify-dev`, or the built portal);
   - one untouched photo, and the same photo with one byte changed.
6. Pick light or dark theme and keep it for the whole video. Hide desktop notifications.

## Scene 0 — Title (20 s)

**On screen:** web sign-in page.
**Say:** "LawVault keeps digital evidence verifiable from the scene to the courtroom. The files stay off-chain and
encrypted. A permissioned ledger records their fingerprints and every hand-over."

## Scene 1 — Capture offline in the field (journey 1, 90 s)

**On screen:** Ravi's phone. Turn on airplane mode, open the case task, and capture two photos and a short video.
The Queue tab shows three items waiting. Turn airplane mode off and watch them sync one by one.
**Say:**

- "Ravi has no signal. Each capture is hashed and signed on the phone with a key held in its secure hardware, and
  then waits in an encrypted queue."
- "Back online, each item uploads once. A retry never creates a duplicate. The server checks the hash before
  anything is recorded."

**Point at:** the time chip says "device time — a claim". Missing GPS shows as missing.
**Language (optional, 10 s):** switch to Kannada or Hindi on the Me screen. Say that these translations are drafts
awaiting review by a native speaker.

## Scene 2 — Investigate: map, timeline, correlations, graph (journey 2, 90 s)

**On screen:** Meera on the web. Open the case and show:

- the Map tab;
- the timeline;
- the Correlations tab, then confirm one suggestion and reject another;
- the Graph tab.

**Say:**

- "Correlations are suggestions, shown in violet with their reasons and confidence. They become facts only when
  Meera confirms them, and then the style changes."
- "Observed facts, algorithmic suggestions and human-confirmed links always look different."

## Scene 3 — Approval, transfer and forensic analysis (journey 3, 90 s)

**On screen:**

1. Meera requests a transfer of the CCTV clip to the FSL.
2. Kavya (supervisor) approves it on her phone or on the web.
3. Arjun (FSL) accepts. The custody chain gains ledger receipts.
4. Arjun verifies the hash and runs the analysis.
5. The derivative appears with "derived from" lineage.

**Say:**

- "Every hand-over is a ledger event. The history is append-only: a mistake is fixed with a correction event and
  never overwritten."
- "The analysis made a new derivative with its own hash. The original is never modified."

## Scene 4 — Compliance and the §63 dossier (journey 4, 90 s)

**On screen:**

1. The Compliance tab warns that the search and seizure recording is missing (BNSS §105) and names the task. The
   citation comes from the loaded legal corpus.
2. Link the recording to the task, then Re-check: the warning clears.
3. Open the s.63 certificate panel: suggested blanks are violet, blanks still needed are amber.
4. Generate the dossier and show its QR codes.

**Say:**

- "These are procedural flags for the officer and counsel. LawVault does not decide admissibility."
- "The certificate is filled from recorded facts only. The named person signs it on paper, not LawVault."

`make compliance-check` builds the same case if you need a ready-made one.

## Scene 5 — Court verification (journey 5, 60 s)

**On screen:** Priya scans a dossier QR code on the phone. The portal opens with no login. She drops the untouched
photo, the browser re-hashes it and shows a match with the ledger record and the public anchor on Polygon Amoy.
**Say:** "The file never leaves this computer; only its fingerprint is compared. A match shows that these bytes are
the ones registered. It does not show that the content is truthful."

## Scene 6 — Tampering is detected (journey 6, 45 s)

**On screen:** drop the copy with one changed byte, and a clear mismatch appears. Then, in a terminal,
`make sim-tamper EV=<item>`. The evidence page shows the integrity mismatch, and the supervisor and the case lead get
a critical alert.
**Say:** "A failed hash is escalated and never overwritten. A storage outage, a missing copy and a mismatch are three
different states with three different alerts."

## Scene 7 — Copilot, grounded and scoped (journey 7, 60 s)

**On screen:**

1. Meera asks "What happened between 14:00 and 15:00?". The answer cites evidence IDs, and the badge says "Local AI".
2. She asks about a case she isn't on, and the copilot refuses.

**Say:**

- "The copilot reads only this case's records, through Meera's own permissions. Sentences it can't back with a
  citation are removed."
- "Its suggestions are leads to check. Text inside evidence can never trigger an action."

## Scene 8 — Close (20 s)

**On screen:** the Alerts page, then the evaluation docs in `docs/evaluation/`.
**Say:** "Every claim in this video has a test or an evaluation script in the repository."

## Fallbacks

| Problem                   | What to do                                                                                   |
| ------------------------- | -------------------------------------------------------------------------------------------- |
| Ollama is slow or down    | The copilot falls back to extractive answers and says so in the badge. Narrate the badge.    |
| The ledger is unavailable | Writes queue and the UI shows "Not yet on ledger". Don't cut; that is the honest state.      |
| The phone won't sync      | Show the Queue with its error. Re-film scene 1 after `make mobile-run`.                      |
| Amoy RPC is slow          | The portal shows the ledger match first. Say that the public anchor check needs the network. |

## Claims to avoid

Don't say "proves the evidence is genuine", "tamper-proof", "court-admissible" or "the AI found the culprit". Say
instead:

- "shows the bytes haven't changed since registration";
- "tamper-evident";
- "supports court-readiness";
- "flagged for review".
