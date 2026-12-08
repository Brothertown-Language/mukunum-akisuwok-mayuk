# [SPEC] Test-run audio capture by default — the documented runner routes its suite audio through a private null sink and records a per-run WAV for agent review

## 1. Intent and Executive Summary

**Problem Statement.** Since #53 the committed gdUnit runner (`scripts/run-tests.sh`) binds a real audio driver (`--audio-driver PulseAudio` alongside `--headless`), so every suite run's played streams are live-audible on the host's audio server — the run's audio routes to the environment's default sink unless the caller applies the repository-root AGENTS.md's Test-audio capture SOP manually (private null sink + `PULSE_SINK` + `pw-record`), which is session tooling applied ad-hoc, not a runner contract. A run therefore produces its report artifacts (`report_N/results.xml` + HTML) but no audio evidence, and its played blips reach the live default output. The developer's directive names the gap: test runs shall capture their audio by default, for agent review, in the repo's verification context (the Xvfb-bound engine world where agent-run tests execute).

**Root Cause / Motivation.** The runner's job as delivered (#53) is to bind a working driver — the flag — and the record's design explicitly left sink routing and capture to the review SOP's session tooling. That division leaves the committed test-run surface without review evidence by default: an agent reviewing a run's audio (the #49/#53 evidence class — the bus-peak ramps, the hooked blips) must re-rig the capture by hand per run, and the ungated default routing plays every suite's blips onto the developer's live output. The capture rig exists, is verified, and is documented (2026-12-08); moving its route into the runner converts it from per-session archaeology into the run's delivered contract. It must be solved now: the developer requires the work included in this cycle, and every future suite run inherits whichever default is committed.

**Approach Chosen.** The runner performs the SOP's route around the gdUnit invocation itself: a pre-flight availability check whose failure exits loudly before the suite starts (a run never proceeds uncaptured); before the suite run it cleans up any stale capture module of its own name class and loads a per-run uniquely named private null sink (`pactl load-module module-null-sink`), exports `PULSE_SINK=<sink>` into the gdUnit child's environment (the SOP's verified env-only route — no engine or project change is involved), resolves the sink's pipewire graph node (`pw-dump`), starts `pw-record --target <node-id>` against it (the SOP's pipewire-native capture — the pulse-protocol monitor records silence under pipewire-pulse and is not the route), and after the invocation stops the recording, unloads the module (success and failure paths alike — no idle fixture survives), and delivers the WAV inside the run's copied-back report directory under the #34 fresh-number discipline. `pactl set-default-sink` is never invoked; the developer's live default output never receives test audio. The capture is default-on: the caller does nothing.

**Alternatives Considered & Why Discarded.**
- *Amend #53 (the runner's owning record) in place* — discarded on the delivered-record gate: revision of a delivered spec's artifact proceeds only under the developer's explicit naming of that record, and the developer's directive names none (routing was delegated to the agent: "add sc or file spec I don't give a shit"). The creation flow is the gate's default; this record notes #53's discarded-alternative premise (capture-in-runner discarded as session tooling) and the 2026-12-08 directive superseding it.
- *Capture gate keyed on display state (only when an Xvfb context is detected)* — discarded: the runner opens no display (its committed route is fully headless, #53), so no Xvfb context exists at run time to detect; a display-state gate would strand every committed run uncaptured, against the directive's "by default". The directive's "when running on xvfb" names the execution context — the SOP's verification world where test runs that would open windows run on Xvfb, never the main display — and the requirement's substance in that world is what this record delivers: private (developer-transparent) routing plus file capture for review.
- *Opt-out knob (a flag or env var toggling capture)* — discarded on the same no-unused-knobs class the #56 directive rejected: the capture is private and costs nothing at review time, so the proposed knob adds surface with no user; "default" is satisfied by default-on with no mode that loses the evidence silently.
- *A second, standalone capture wrapper invoked beside the runner* — discarded: harness routes ride the owning record's work in the documented runner (the SOP's own scope discipline); a wrapper re-invents the contract surface the runner already owns and leaves the default route unchanged.
- *Windowed suite runs through the engine launcher on Xvfb (the historical route) as the capture subject* — discarded: #53 discarded the windowed route for the driver fix (the headless real-driver route verified sufficient); reintroducing a display route for capture adds machinery and runtime for no benefit — audio capture needs no display.

**Key Design Decisions.** The capture is the runner's default behavior, keyed to the runner process itself. The sink is per-run uniquely named (its `gdunit_capture_<pid>`-class suffix), which makes a stale module from a killed prior run unambiguous (the pre-run cleanup unloads only the runner's own name class) and makes concurrent runner instances collision-free. The recording covers the full gdUnit interval — import excluded (it plays no audio; the driver flag already stands) — and completes on a red suite too: a failing run's audio is review evidence for its failing cases. The WAV is delivered under the #34 copy-back discipline so a repeat run never overwrites prior run evidence; the SOP's review-side calibration (the reference-tone offset) stays reviewer-side — the runner records raw, review parses. Failure posture is loud, never silent: a rig failure is reported on the runner's output, and the record's instruments catch artifact absence at the gate.

**User Intent / Original Prompt.** Developer statements, dated 2026-12-08, this session: "add SC: the test runs shall capture the audio by default for agent review when running on xvfb" — the requirement, stated as the cycle's content directive; and, delegating the artifact routing: "add sc or file spec I don't give a shit, the work needs to be included" — the work is required included in the cycle this session takes to the PR boundary (the same message set that carries `Approved for PR: #56, #51`). The observed failure both derive from: since #53's driver binding, every suite run is live-audible on the host environment's default audio output with no audio evidence produced (the #53 record's own design note: "Under the real driver a suite run is audible on the developer environment's live audio server ... any routing beyond the flag sits with the capture SOP's session tooling").

## 2. Not Included

- The suite's test semantics and the audio probes' assertions — zero test-file changes (the #53 SC-3-class guard carries); the capture is a runner-side route.
- The manual review SOP's reviewer-side calibration (the reference-tone offset derivation) — session tooling; this record commits no review-side code and the runner records raw.
- Other engine-session audio routes (the launcher's engine sessions, gdmcp probe sessions) — the manual SOP remains their route; this record only commits the runner's own.
- Windowed or launcher-driven test-run routes — none are committed by this record (#53's discarded alternative stays discarded).
- A caller-facing opt-out knob on the capture route — rejected alternative (above); the runner's capture is default-on with no toggle.
- The gdUnit addon's own behavior — the vendored addon is consumed as-is.

## 3. Requirements

- **R-1.** The documented runner (`scripts/run-tests.sh`) SHALL capture its suite run's audio by default, for agent review: every run records its played audio into a WAV artifact delivered inside the run's copied-back report directory in the working tree's `reports/` tree (fresh-numbered per the #34 discipline — a repeat run never overwrites or perturbs prior run artifacts). The capture is default-on and unconditional on the runner: no flag, no environment variable, and no manual rig step is required of the caller, and a run never proceeds uncaptured — if the capture route cannot be established on the host, the runner fails loudly before the suite starts, stating the reason.
- **R-2.** The captured audio SHALL route through a private, session-bounded null sink: the runner cleans up its own name class's stale modules and loads a per-run uniquely named module-null-sink, exports `PULSE_SINK=<sink>` into the gdUnit child's environment alone (the SOP-verified env-only route), and never routes test audio to the environment's default sink — `pactl set-default-sink` is never invoked, and the live default output never receives the run's audio. The module is unloaded at the run's end on success and failure paths alike; no idle sink fixture survives the run.
- **R-3.** The capture mechanism SHALL be the SOP's pipewire-native route: the runner resolves the sink's graph node id (`pw-dump`) and records with `pw-record --target <node-id>` from before the gdUnit invocation until after it returns. The recording completes on a red suite exit as well as green (a failing run's audio is review evidence).
- **R-4.** The runner's delivered contracts SHALL stand: the gdUnit invocation's flags (`--headless --audio-driver PulseAudio --ignoreHeadlessMode -c -a res://test`, #53's delivery), the import pass row (`--headless --import`), the isolation staging block (#36), and the report copy-back block (#34) unchanged; no test-file changes; no new caller-facing knob on the capture route.
- **R-5.** The repository-root `AGENTS.md` SHALL stay currency-true in the same change: the runner bullet describes the capture-by-default behavior, and the Test-audio capture and review SOP states that runner runs capture by default through the runner's own route (the manual rig remains the route for engine/launcher sessions; the manual `PULSE_SINK` step no longer applies to runner runs — the runner owns them).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The runner carries the capture rig's content: the pre-flight availability check with its loud-fail-before-start exit path, the null-sink load row with a per-run-unique sink name, the stale-module cleanup row for its own name class, the `PULSE_SINK` export row, the `pw-record --target` invocation row, the recording-stop and module-unload rows on the run's completion path, and zero rows for `set-default-sink` | structural | grep of `scripts/run-tests.sh` for `module-null-sink` (a row present), `PULSE_SINK` (a row present), `pw-record` (a row present), `unload-module` (a row present), `set-default-sink` (zero rows), and a pre-flight availability check row (`command -v` or `which`, a row present) with the rig's stated failure exit before the gdUnit invocation; the delivered contracts' rows stand beside them: `--audio-driver PulseAudio` on the gdUnit invocation block, `--headless --import` on the import pass, `STAGE_ROOT="$(mktemp` in the staging block, `copy_back_reports` present |
| SC-2 | An executed run produces its audio evidence with its report: suite green, a fresh numbered report past the working tree's prior maximum, and that report directory carries the run's WAV as `audio_capture.wav` whose playback carried the run's audio through the private sink | behavioral | executed `bash scripts/run-tests.sh` from the repo root: exit 0; a newly numbered `reports/report_N/` past the prior maximum whose `results.xml` shows zero failures/errors; `audio_capture.wav` inside that directory, read by `python3 -c 'import wave; w=wave.open("<path>"); assert w.getnframes() > 0'` — nonzero frames (the graph carried the run's audio through the private sink) |
| SC-3 | During SC-2's run window the private route is live: the runner's uniquely named sink is loaded while the suite is in flight, and the gdUnit engine child's environment carries `PULSE_SINK` bound to that sink (the env-only route owning the child's audio output) | behavioral | during SC-2's executed run window: `pw-dump` (or `pactl list`) shows the runner's uniquely named sink loaded; the gdUnit descendant's `/proc/<pid>/environ` carries `PULSE_SINK=<that sink>`; the runner's output states its route line (sink name, node id, WAV path) matching the observed facts |
| SC-4 | After SC-2's run completes, the run's teardown stands: no sink module of the runner's name class and no capture process remain | behavioral | after SC-2's run: `pactl list short modules` returns no row for the runner's per-run sink name class; no `pw-record` process remains |
| SC-5 | The change's surface stays the record's scoped set: the implementation branch's cumulative diff touches exactly the runner and the repository-root AGENTS.md, and the runner's caller surface stays knobless (the capture is unconditional — the script consumes no options) | structural | the branch's cumulative diff against its recorded base tip (`git diff <base-tip> --name-only`) listing exactly `scripts/run-tests.sh` and `AGENTS.md` — no test-file rows, no engine-project rows, no other rows; grep of `scripts/run-tests.sh` for option-parsing shapes (`getopts`, `case "$1"`, `[ "$1"` — zero rows, the argument-less contract standing) |
| SC-6 | The repository-root documentation is currency-true with the change: the runner bullet names the capture-by-default behavior; the SOP section names the runner's own route for runner runs | structural | grep of the repository-root `AGENTS.md` for the runner bullet naming the capture (a row present) and for the SOP section naming the runner's own route (a row present); the SOP's `set-default-sink` prohibition rows present (unchanged) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #3 | The documented runner this record changes (`scripts/run-tests.sh`, the committed gdUnit4 entry) | satisfied (delivered on trunk) |
| #34 | The report contract the WAV delivery extends (copy-back + fresh-number discipline SC-2's instrument reads) | satisfied (delivered) |
| #36 | The isolation staging block R-4/SC-1 preserve | satisfied (delivered) |
| #53 | The driver binding the capture rides; the record whose discarded capture-in-runner alternative the 2026-12-08 directive supersedes (delivered-target naming gate: creation, not revision) | satisfied (delivered) |
| #49 | The routed-audio baseline whose executed probes verified the env-only sink routing and the pipewire-native capture this record commits | satisfied (delivered) |
| The repository-root AGENTS.md Test-audio capture and review SOP | The route's verified, committed documentation — the rig's method this record moves into the runner (R-5's edit surface) | satisfied (read live 2026-12-08) |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1, SC-2 |
| R-2 | SC-1, SC-3, SC-4 |
| R-3 | SC-1, SC-2, SC-3 |
| R-4 | SC-1, SC-5 |
| R-5 | SC-6 |

Every SC traces to a requirement: SC-1 → R-1, R-2, R-3, R-4; SC-2 → R-1, R-3; SC-3 → R-2, R-3; SC-4 → R-2; SC-5 → R-4; SC-6 → R-5. No orphans in either direction; both halves of the developer's directive carry criteria — the capture-by-default delivery (SC-2's artifact gate, the run's review evidence) and the private routing (SC-3's live route, SC-4's teardown), with the review purpose stated in R-1 and observed as SC-2's nonzero-frame WAV.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `scripts/run-tests.sh` — the committed runner (the #53 flag rows, the staging block, the copy-back block) | code (the change's object) | repo root `scripts/run-tests.sh` | read live 2026-12-08 (this session) — the gdUnit invocation row 55–58, staging rows 32–44, copy-back rows 61–85 |
| The capture and review SOP (the rig's verified method: null-sink load, `PULSE_SINK` env-only routing, `pw-record` native capture, `set-default-sink` prohibition, module teardown) | repo doc (the method this record commits) | repository root `AGENTS.md`, `### Test-audio capture and review SOP (2026-12-08, the #49/#53 routed-audio cycle)` | read live 2026-12-08 — the route facts the record's R-1/R-2/R-3 state |
| #53 spec (the driver binding; the discarded capture-in-runner alternative the new directive supersedes; the loud-failure driver-fail posture SC-2's run inherits) | store spec | `.issues/53/spec.md` | read live 2026-12-08 (this session) — the approach rows, the discarded-alternative rows, the edge-case table |
| #53 deliverable — the runner's committed `--audio-driver PulseAudio` row | code | `scripts/run-tests.sh` | read live 2026-12-08 (this session) — row 57 |
| The runner's report contract (#34) and staging contract (#36) | store specs + code | `.issues/34/`, `.issues/36/`; `scripts/run-tests.sh` | read live 2026-12-08 (this session) — the copy-back and staging blocks the SC-1 greps anchor |
| The rig's tool availability and versions | runtime data | this session's environment | live check 2026-12-08 — `pactl`, `pw-record`, `pw-dump` present (`/usr/bin/...`), `pw-dump` compiled with libpipewire 1.6.2 (the SOP's verified version), zero null-sink modules loaded at check time (clean baseline) |
| #34 report contract (the fresh-number discipline the WAV delivery extends) | store spec | `.issues/34/` | read live 2026-12-08 — the copy-back rows' fresh-number rationale in `scripts/run-tests.sh` comments |

## 8. Cost Frame

Per-SC verification economics:

- **SC-1** (rig-content greps): acting costs one grep pass (seconds); skipping it could ship the record without its core deliverable while every other gate reads a different file — the rig's absence silently returns the runs to ungated routing.
- **SC-2** (executed run + WAV gate): acting costs one documented suite run (the runner's usual minutes); skipping it leaves the capture behavior — the record's deliverable — unobserved, and a capture that writes an empty file or drops the artifact passes every structural gate.
- **SC-3** (live private route): acting costs the probes folded into SC-2's run window (no extra run); skipping it leaves the private-routing claim (the developer's live output never hears the run) unobserved — an audible run with a WAV file present could pass SC-2 while the routing defect ships.
- **SC-4** (teardown sweep): acting costs one post-run module/process sweep folded after SC-2's run (seconds); skipping it lets an idle sink fixture linger past the run — the resource leak is invisible while the route and artifact gates pass.
- **SC-5** (scoped-surface + knob gate): acting costs one diff statement and one grep (seconds); skipping it lets the capture change wander into test files or grow option parsing nobody asked for — the runner's argument-less contract eroding unobserved.
- **SC-6** (docs currency): acting costs two greps (seconds); skipping it strands stale documentation describing the pre-capture runner — the repo's same-change documentation mandate owns it.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The PulseAudio driver fails or no Pulse server is reachable on a host running the runner | The failure is loud, never a silent green: Godot reports the driver failure and the audio probes read the floor — the suite exits red (the #53 edge posture, inherited unchanged); the runner's rig cleanup still completes | SC-2's gate catches the red; the module-unload path (R-2) stays bound on the run's exit |
| A prior run was killed before teardown (a stale runner-class `gdunit_capture` module present) | The pre-run cleanup unloads the runner's own name class's stale modules before loading; a stale module of a concurrent live run is never touched (unique per-run names) | R-2's cleanup-first clause; the per-run suffix design |
| Two runner instances run concurrently | Each loads its own uniquely named sink; each captures its own run; neither touches the other's route or teardown | The per-run-name design decision; SC-3's naming observation |
| The recorder dies mid-run (`pw-record` device or graph error after the suite started) | The suite continues and its own gates judge the suite; the recorder's death is loudly reported on the runner's output (the review knows the capture's extent — never a silently partial capture claimed whole); the partial WAV still delivers whatever the graph carried | R-3 + SC-2's nonzero-frames gate; the loud-failure posture |
| A red suite run | The capture completes as for green: the WAV lands with the red run's report — the failing cases' audio is review evidence | R-3's red-run clause; #34's report copy-back carries either state |
| A caller exports `PULSE_SINK` themselves before invoking the runner | The runner's route wins for its own child (the runner owns its suite's audio route); the caller's variable is not silently passed through to a double-route — the runner's output line states the sink actually used | R-2's runner-owned route; the SOP's manual step no longer applies to runner runs (R-5) |
| The host environment lacks the capture stack entirely (`pactl`/`pw-record`/pipewire absent) | The runner fails loudly before the suite starts, stating the unavailability — a run never proceeds uncaptured; the documented runner's environment (this repo's rig) carries the stack (live-verified) | R-1's unconditional-capture clause; the loud-failure posture — no silent no-evidence run exists |

## 10. Completion gate

Every success criterion — SC-1 through SC-6 — passes before this record's deliverable is complete; partial implementation is not permitted. The deliverable is the runner-side capture route plus the executed evidence this spec's instruments name; any remaining finding routes to a filed fix, never to a weakened instrument.

---

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
