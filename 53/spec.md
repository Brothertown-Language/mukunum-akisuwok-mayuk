# [SPEC] Test-harness audio — the documented gdUnit runner binds a real audio driver under `--headless`; the main menu's focus-move hook silence fixed

## 1. Intent and Executive Summary

**Problem Statement.** The trunk gdUnit suite runs red under the documented runner: `bash scripts/run-tests.sh` deterministically fails 2 of 35 test cases in `test/P5MenuAudioProbe.gd` (`test_sfx_chain_audible_through_shared_listener`, `test_main_menu_focus_move_hook_blips`, exit 100) on a clean checkout, while the same suite recorded green under a windowed/real-driver invocation (report_128, 2026-12-07). Root-cause diagnosis (executed, in-engine, with instrumented probes, 2026-12-08) shows the first failure is not a content regression: the harness's own invocation makes the probes' instrument physically incapable of passing. A second, genuine finding emerged from the same diagnosis: with the instrument working under a real driver, the main menu's focus-move hook still plays no audible effect in its 12-frame window (peak −100.0) while its sibling sfx-chain probe passes.

**Root Cause / Motivation.** `scripts/run-tests.sh` forwards `--headless` verbatim to the vendored gdUnit4 `runtest.sh` (the invocation `--headless --ignoreHeadlessMode -c -a res://test`), and bare `--headless` binds Godot's Dummy audio driver: `AudioServer.get_output_device_list()` inside the run returns only `["Default"]`, and `get_bus_peak_volume_left_db` reads only the driver floor (−200 dB while a stream plays, settling at the −80.41 idle floor) — the engine schedules and mixes playback positions but the dummy driver emits no peak data. The audibility probes' instrument is a bus-peak read (the Fx bus peak above −40 dB), so under Dummy every implementation reads identical silence. Executed A/B/C evidence: (B) the identical suite with `--headless --audio-driver PulseAudio` — still headless, no display opened — reads the played blip at real level (−17.38 dB → −37.5 → −54.08 across the stream window) and the sfx-chain probe passes; (A) bare `--headless` reads the floor and fails; (C) blocking Pulse entirely (`PULSE_SERVER=localhost:59999`) under bare `--headless` changes nothing (dummy-bound; Pulse never contacted). The committed runner never carried a real driver: the probes were authored and recorded green under the windowed route, and the wrapper was never exercised into their audio path. It must be solved now: the suite's own gate is red on trunk and every future harness run inherits the floor read.

**Approach Chosen.** The harness change lands inside the documented runner: the gdUnit invocation in `scripts/run-tests.sh` gains the explicit real audio driver (`--audio-driver PulseAudio`, verified honored alongside `--headless` with no display opened and no windows on any display). The runner then binds a real driver on every suite run and the bus-peak instrument reads real peaks; the suite's semantics and every other runner contract stay as committed. The focus-move hook's genuine silence is root-caused inside this record's cycle and fixed at the behavior its diagnosis shows (the hook's chain: a focus change → the move effect → the delivered audio chain → the Fx bus), never by relief inside the test.

**Alternatives Considered & Why Discarded.**
- *Windowed suite runs through the engine launcher (Xvfb) instead of a driver flag* — discarded: the real-driver flag alongside `--headless` is verified sufficient (the B-arm passed); opening any display, real or virtual, adds machinery and runtime for no additional effect, and the runner contract is fully headless.
- *Re-author the audibility probes to an instrument independent of bus peaks* — discarded: the bus-peak read is a legitimate instrument under a real driver (the B-arm reads real levels); the defect is in the driver the harness binds, not in the instrument. Changing the committed suite's semantics is excluded regardless.
- *Route the suite's process to a private null sink (`PULSE_SINK`) inside the runner by default* — discarded: per-process sink routing is the review-capture SOP's route (already documented in the repository AGENTS.md) for capture/review purposes, not the harness's default; the runner's job is to bind a working driver, which the flag does.
- *Commit the audio-capture rig (null-sink creation + `pw-record` capture) into the runner* — discarded: the capture rig is session tooling per the SOP; committing any capture route is out of this record's object.
- *`AudioServer.set_output_device` routing inside probe code* — discarded: an equivalent routing surface for probe-level use, but suite-wide driver binding belongs to the harness invocation; per-probe device calls inside the committed suite would be a test-semantics change (excluded).

**Key Design Decisions.** The driver is pinned to `PulseAudio` — the developer environment's live audio server, on which the executed A/B/C evidence was recorded. The flag rides the single gdUnit invocation line; the import pass's `--headless --import` stays untouched (it plays no audio). The focus-hook fix follows the diagnosis its cycle produces; the constraint shaping it: the suite, its assertions, and its sampling windows stay as committed — relief arrives only as behavior on the delivered side. Under the real driver a suite run is audible on the developer environment's live audio server (the probes stop playback after sampling; this is the driver binding working as evidenced) — any routing beyond the flag sits with the capture SOP's session tooling, not this record. The repository-root `AGENTS.md`'s runner bullet updates with the change (the repo's same-change documentation mandate — the bullet's known-limitation framing names this record as the fix's owner and stays only as long as the fix is pending).

**User Intent / Original Prompt.** Dated 2026-12-08. The observed failures, from the #49 baseline work: the documented runner deterministic red (2/35 in `test/P5MenuAudioProbe.gd`, exit 100) on the clean trunk checkout at `5eb6667`, reproduced across four runs — the failing baseline was diagnosed, not coded around. The filing record's internal comment: "Filed by the #49 baseline diagnosis session 2026-12-08; root cause is executed in-engine evidence (A/B/C variants recorded under .issues/53/evidence/ and the ticket body). … This ticket's work cycle owns the harness change (scripts/run-tests.sh + --audio-driver PulseAudio) and the focus-hook finding's fix." The record's constraint statement: "Build/test exclusivity: the change lands in scripts/run-tests.sh (the documented runner) — no alternative toolchain." / "The route needs no display; never the main display." / "The suite stays the same committed gdUnit suite; no test semantics change." This session's dispatch: "triage #53".

## 2. Not Included

- The audio-capture rig (null-sink creation, `pw-record` capture, sink teardown) — session tooling per the repository AGENTS.md SOP; no capture route is committed by this record.
- Any change to the committed suite: assertions, sampling windows, tiers, or authoring of `test/` files — the suite stays as committed; R-4's fix lands on the behavior side.
- The #36 import-isolation mechanics and the #34 report contract's shape — preserved unchanged (R-2), not redesigned.
- Display rig changes (the engine launcher, Xvfb sizing, `launch.sh`) — out of object; the fixed route opens no display.
- Game-audio architecture (bus layout, effect assets, the shared-listener chain's design) — the focus-hook fix rides the delivered chain's behavior as the diagnosis shows; no redesign in this record.
- Any surface outside the root repository — single-repo scope (the record's objects all sit under this repository's paths).

## 3. Requirements

- R-1. The documented runner's gdUnit invocation (`scripts/run-tests.sh` → the vendored addon `runtest.sh`) SHALL carry `--audio-driver PulseAudio` alongside `--headless`, so every suite run binds a real audio driver while remaining fully headless (no display opened, no windows on any display); the import pass's `--headless --import` row stays untouched.
- R-2. The harness change SHALL land exclusively in the documented runner (`scripts/run-tests.sh`) — no alternative toolchain, no new wrappers — and every other contract the runner implements SHALL stand unchanged: the #36 isolation staging (the import pass and suite run inside the isolated real-byte copy, `.godot` and prior `reports` excluded) and the #34 report copy-back (each produced report numbered one past the working tree's maximum).
- R-3. Under the fixed harness, the committed gdUnit suite SHALL run green: all 35 test cases pass with exit 0, including the two this record's root cause names (`test_sfx_chain_audible_through_shared_listener`, `test_main_menu_focus_move_hook_blips`).
- R-4. The focus-move hook's silence SHALL be fixed as behavior, root-caused within this record's cycle: the main menu's focus-change hook plays its effect audibly through the delivered chain inside the committed sampling window (the probe's Fx bus peak reads above −40 dB) — with the committed test semantics intact: no assertion relaxed, no sampling window widened, no bound changed; the fix lands on the behavior the diagnosis shows.
- R-5. The repository-root `AGENTS.md`'s runner bullet SHALL update with the change so its documentation stays currency-true: the known-limitation framing that names this record as the fix's owner ("Known limitation (root-caused, fix ticket #53)") is removed once the fix lands, and the bullet describes the runner's current state — the documented runner binding a real audio driver under `--headless` (the `### Test-audio capture and review SOP` section it references stays as-is; it stays accurate for review captures).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The `scripts/run-tests.sh` gdUnit invocation carries `--audio-driver PulseAudio` alongside `--headless`, and the import pass's `--headless --import` row stands untouched | structural | grep of `scripts/run-tests.sh` for `--audio-driver PulseAudio` (a row present on the gdUnit invocation block) and for `--headless --import` (a row present) |
| SC-2 | The documented runner runs green: 35/35 test cases pass, exit 0, both previously-failing cases passing, the report landing per the #34 contract | behavioral | executed `bash scripts/run-tests.sh` on the trunk working tree: exit code 0; a newly numbered `reports/report_N/` copied back past the working tree's prior maximum whose `results.xml` shows the 35 cases with zero failures/errors and the two named cases passing; the instrument is incapable of passing under the Dummy driver (the executed A/B evidence — bare `--headless` reads the −80.41 floor), so a regression back to the driver-less invocation re-reddens the suite |
| SC-3 | The committed test semantics stand: `test/P5MenuAudioProbe.gd` carries no change — the `AUDIBILITY_DB := -40.0` bound, both `assert_float(peak).is_greater(AUDIBILITY_DB)` assertion rows, and the `for i in frames:` sampling loop are byte-identical to the committed state | structural | `git diff HEAD -- mukunum-akisuwok-mayuk/test/P5MenuAudioProbe.gd` returning empty at this record's close (the file is one a behavior fix inside the game project could touch; the empty diff is the guard the same-file change would move) |
| SC-4 | The runner's other delivered contracts stand after the change | structural | grep of `scripts/run-tests.sh` for the #36 staging block's load-bearing rows (`STAGE_ROOT="$(mktemp`, `$GODOT_BIN" --headless --import --path .`) and the #34 copy-back block (`copy_back_reports`), each present; the #34 landing itself exercised by SC-2's executed run (a report past the prior maximum) |
| SC-5 | The repository-root `AGENTS.md`'s runner bullet no longer carries the known-limitation framing and describes the runner's current real-driver state; the referenced SOP section stands | structural | grep of the repository-root `AGENTS.md` for `(root-caused, fix ticket #53)` returning no rows, for an updated runner bullet naming the real-driver binding alongside `run-tests.sh` (≥1 row), and for `### Test-audio capture and review SOP` (the section heading still present) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| mukunum-akisuwok-mayuk#3 (delivered) | Provides the documented runner and the contracts R-2 preserves | satisfied (delivered on trunk) |
| mukunum-akisuwok-mayuk#46 (delivered) | Provides the audibility probes whose red state this record fixes (R-3/R-4) | satisfied (delivered; their red harness run is this record's trigger) |
| mukunum-akisuwok-mayuk#34 (delivered) | The report contract SC-2's instrument reads and SC-4 preserves | satisfied |
| mukunum-akisuwok-mayuk#36 (delivered) | The isolation staging R-2/SC-4 preserve | satisfied |
| The live PulseAudio server + pipewire-pulse graph on the developer environment | R-1's named driver must initialize for the instrument to read real peaks; an absent server fails loudly (see Edge Cases) | satisfied (verified by the executed B-arm run, 2026-12-08) |

## 6. Traceability

| Requirement | Success criteria | Ground |
|---|---|---|
| R-1 | SC-1, SC-2 | The flag is the fix's carrier (observed failure: the driverless invocation); the green gate is its runtime effect |
| R-2 | SC-1, SC-4 | The runner's preserved contracts stand inside the same file the change edits |
| R-3 | SC-2 | The suite gate covers every delivered case incl. the two named |
| R-4 | SC-2, SC-3 | The hook's audibility shows as the named case passing (a pass is a real peak under a real driver), with the test's semantics untouched |
| R-5 | SC-5 | The fix invalidates the runner bullet's known-limitation statement; the repo's same-change documentation mandate owns its currency |

Every SC traces to a requirement: SC-1 → R-1, R-2; SC-2 → R-1, R-3, R-4; SC-3 → R-4; SC-4 → R-2; SC-5 → R-5. No orphans in either direction; every stated root cause (the dummy-driver binding; the genuine hook silence) is covered by criteria.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `scripts/run-tests.sh` | code | repo root @ trunk tip `0ceb8ea` | read 2026-12-08 — the gdUnit invocation verified driverless (the defect's carrier); isolation and copy-back blocks read |
| `mukunum-akisuwok-mayuk/test/P5MenuAudioProbe.gd` | code | repo tip | read 2026-12-08 — the −40 dB bound, both assertion rows, the 12-frame sampling shape |
| `.issues/53/evidence/headless_diag_frames.log` | executed evidence | store record | read 2026-12-08 — the diagnostic probe's single real-driver routed run: the real-device list (including `gdunit_capture`), and the routed per-frame peak ramp with its −80.41 idle tail (each frame carries the read) |
| `.issues/53/evidence/probe_suite_capture.wav` | executed evidence (WAV) | store record | reviewed 2026-12-08 — the real-driver suite run's review capture |
| The A/B/C executed variants | executed evidence | remote tracker ticket body (https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/53); A-arm instrument output: `mukunum-akisuwok-mayuk/reports/report_133/` (working tree, gitignored) | executed 2026-12-08 — the ticket body carries the A/B/C narrative; report_133's `results.xml` carries the deterministic red runner run (35 cases, the two named audio cases failing at the −80.413582 floor read) |
| `mukunum-akisuwok-mayuk/reports/report_128/` | executed evidence | working tree (gitignored) | verified present 2026-12-08 — the probes' green record under the windowed/real-driver invocation (2026-12-07) |
| `AGENTS.md` (repository root) — Test-audio capture and review SOP | docs | repository root (`AGENTS.md` at the root path — the `###` SOP section and the runner bullet referencing it) | read 2026-12-08 — the routed-audio capture SOP (null sink + `pw-record`; `set-default-sink` never called) and the runner bullet's known-limitation statement naming this record |

## 8. Cost Frame

- **SC-1** — a grep, seconds. Skipping it leaves the fix's single line unverifiable by content, and its absence silently voids every other gate's meaning (the driver flag is the fix).
- **SC-2** — one documented suite run, the runner's usual minutes (import pass + 35 cases). Skipping it leaves the trunk gate red and every future harness run inheriting the floor read; the cost recurs per run until the fix is gated.
- **SC-3** — one git diff, seconds. Skipping it lets the fix arrive as a test-semantics relief (the record's excluded path), re-inventing the defect inside the test.
- **SC-4** — greps plus SC-2's run. Skipping it risks the isolation and report contracts eroding in the same edit that already touches their file.
- **SC-5** — two greps. Skipping it leaves the repo's own standing documentation stating the limitation this record fixed — the next reader inherits a stale known-limitation pointing at a delivered fix.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The named driver fails to initialize (no PulseAudio server on a host running the harness) | The failure is loud, never a silent green: the engine reports the driver failure and the audio probes' instrument reads the floor — the suite exits red | SC-2's instrument catches it on every run; the red names the harness, matching this record's diagnosis shape |
| The suite's other 33 cases under a real driver | Unaffected: no other case asserts bus peaks; the audio probes sample within played streams and stop playback after | SC-2's 35/35 gate |
| A repeated verification run | Its report lands one past the working tree's maximum (the #34 copy-back), so prior run evidence is never overwritten | SC-4's copy-back rows; SC-2's instrument reads a fresh number |
| A review capture needed mid-cycle | The run routes per the AGENTS SOP (env-only sink routing; `set-default-sink` never called; no rig code committed) | Not Included — the rig stays session tooling |
| The diagnosis routes the hook fix into the game project's delivered code (scene or script) | The fix's diff surface follows the diagnosis; the test stays untouched and the case's window/bound stand | R-4's constraint; SC-3's guard |

## 10. Completion gate

Every success criterion above passes before this record's work is complete; partial implementation is not permitted.

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
