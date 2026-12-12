# E7 Offline sync

Run 2026-12-12T14:54:52.949Z · seed 7 · 12 synthetic captures · `make eval-E7`

**Scope.** A client that follows the phone's sync protocol (idempotent declare, tus HEAD/PATCH resume, status poll, at most 10 attempts) runs against the full stack with injected faults. It does not drive the Flutter app: airplane mode and force-stopping the real app are the manual check below.

| Metric                                                                | Result         | Target               |
| --------------------------------------------------------------------- | -------------- | -------------------- |
| Success rate                                                          | 12/12 (100.0%) | 100%                 |
| Duplicate evidence rows                                               | 0              | 0                    |
| Captures with more than one upload                                    | 0              | 0                    |
| Hash consistency (registered = re-downloaded = storage check = phone) | 12/12          | all                  |
| Sync time p50 / p95                                                   | 1095 / 1588 ms | —                    |
| Server-side failures after all bytes arrived (recovered by the retry) | 0              | reported, not hidden |

| Fault         | Captures | Registered | Mean attempts | Declares | 409 offset | 423 lock | Server failures |
| ------------- | -------- | ---------- | ------------- | -------- | ---------- | -------- | --------------- |
| none          | 3        | 3          | 1.0           | 3        | 0          | 0        | 0               |
| lost-declare  | 3        | 3          | 2.0           | 6        | 0          | 0        | 0               |
| killed-upload | 2        | 2          | 2.0           | 4        | 0          | 0        | 0               |
| stale-offset  | 2        | 2          | 2.0           | 4        | 2          | 0        | 0               |
| replay-10     | 2        | 2          | 1.0           | 22       | 0          | 0        | 0               |

## Manual check on a phone (not automated)

1. Turn on airplane mode, capture three items in one case, and confirm the queue shows them as waiting.
2. Turn off airplane mode; while the first item is uploading, force-stop the app.
3. Open the app again; the queue resumes and all three reach "On ledger".
4. In the web workspace, the case lists exactly three new items with the fingerprints shown on the phone.

Record the phone model, Android version and result alongside this report when it is done.
