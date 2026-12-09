# SC-5 suite-green evidence — the #52 assembly closing bar (2026-12-09)

Executed per #52's R-5/SC-5: the full committed gdUnit suite on the branch carrying the whole part's change surface (the aa0214e deletions plus the 0997e60 SOP-mandate doc commit; the headless import pass regenerated the cache over the post-deletion tree), via the documented runner `bash scripts/run-tests.sh` from the repo root.

## The executed runs (2026-12-09, branch feature/52-assembly-parity)

- `reports/report_155/` — the first closing run: **35 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans; Executed test suites (10/10); Executed test cases (35/35); Exit code: 0.** The runner's committed audio rig delivered `reports/report_155/audio_capture.wav` (per-run private null sink + PULSE_SINK + pw-record; the per-item-3 sessions' routing discipline is the same class the runner's rig implements).
- `reports/report_156/` — the re-run confirming the green: **35 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans; (10/10); (35/35); Exit code: 0.** `reports/report_156/audio_capture.wav` delivered.

Baseline (pre-change trunk, this session, report_154): 35 | 0 | 0 | 0 | 0 | 0; (10/10); (35/35); exit 0 — the green baseline the change carried forward.

The behavioral bars: the project load and the committed scene loads execute the post-deletion tree (the import cache regenerated headlessly per the edge contract; the suite's `P4WiredLoopProbe` route and the theme binding — the kept file's re-point — read the live state the capture session exercised).
