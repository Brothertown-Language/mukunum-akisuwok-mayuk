# Plan — #60: the run-tests.sh audio-capture rig by default

## 1. Goal

Implements the validated record `mukunum-akisuwok-mayuk#60`: the committed gdUnit runner captures its suite audio by default — pre-flight availability check (loud-fail before the suite), per-run private null sink, `PULSE_SINK` env-only routing, `pw-record` pipewire-native capture, WAV delivered inside the run's copied-back report dir, prior runs' WAVs cleaned by a new run — with the runner's delivered contracts (staging, copy-back, driver flag, argument-less contract) standing and the repository-root AGENTS.md currency-true. Artifact surfaces: `scripts/run-tests.sh` and the repository-root `AGENTS.md` (the runner bullet + the Test-audio capture and review SOP section) — the spec's scoped two-file set.

## 2. Execution surface

Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session root `/home/muksihs/git/mukunum-akisuwok-mayuk`). Branch: the scope's single feature branch per the git-workflow-branch card's rule 1 — the authorization scope is the developer's one message ('Approved for PR: #56, #51') as extended by the inclusion directive ('the work needs to be included'): issues #56, #51, #60 share one branch (named after the scope's primary issue: `feature/56-launcher-opencode-fence`), carrying one squashed commit per issue at the review surface; the base tip is recorded at creation per the card's provenance step.

## 3. Items

**Item 1 — the rig lands in the runner (SC-1, SC-5's content, SC-7's cleanup, SC-10's discrimination, SC-12's override).**
- **Deliverable:** `scripts/run-tests.sh` gains the rig, in invocation order: (1) the pre-flight availability check (`command -v`-class) for the capture tools, loud-failing before the suite with the stated reason; (2) the stale-module cleanup (its own `gdunit_capture` name class only, discriminating its own stale entries from a live owner's — pid liveness or the runner's own module bookkeeping, the choice fixed here: liveness-filtered class cleanup); (3) loading the per-run uniquely named null sink; (4) exporting `PULSE_SINK=<sink>` into the gdUnit child's environment (overriding any caller-set variable); (5) resolving the sink's graph node id and starting `pw-record --target <node-id>` backgrounded before the gdUnit invocation; (6) after the invocation: stopping the recorder, delivering the WAV inside the freshly copied-back report dir (the #36 numbering the copy-back computed), unloading the module — on success and failure paths alike; (7) at run start: removing prior runs' `audio_capture.wav` rows from the working tree's `reports/` tree (the retention clause — cleanup before delivery, so at most one per-run WAV exists at rest). The delivered contracts' rows stand byte-untouched: staging, import pass, gdUnit flags, copy-back.
- **RED:** grep of `scripts/run-tests.sh` for `module-null-sink`, `PULSE_SINK`, `pw-record`, a pre-flight availability row, and an `audio_capture.wav` delivery/cleanup row returns zero rows — the rig is absent today (verified live 2026-12-08: the runner's rows 32–88 carry staging, import, invocation, copy-back only).
- **GREEN:** the rig lands per the deliverable; zero new option-parsing shapes (the argument-less contract stands — no `getopts`/`case "$1"`/`[ "$1"` rows).
- **Tier marks:** no authored test; instrument class = fact check (greps) on the real tree.
- **Instrument:** SC-1's grep set + SC-5's option-parsing grep (run again post-implementation as the item's gate).

**Item 2 — the documentation currency lands (SC-6).**
- **Deliverable:** the repository-root `AGENTS.md`'s runner bullet describes the capture-by-default behavior (the private-sink route, the per-run WAV with the report, the retention rule), and the Test-audio capture and review SOP section states the runner's own route for runner runs (the manual rig remains the engine/launcher-session route; `set-default-sink` prohibition rows unchanged).
- **RED:** grep of the repository-root `AGENTS.md` for the bullet's capture naming and the SOP's runner-route note returns zero rows — both passages describe the pre-capture runner (verified live 2026-12-08).
- **GREEN:** the two passages update in the same change as item 1.
- **Tier marks:** no authored test; instrument class = fact check (greps).
- **Instrument:** SC-6's grep set.

**Item 3 — the green-path gate pack (SC-2, SC-3, SC-4, SC-5, SC-10, SC-12's instrument legs share this executed run).**
- **Deliverable:** executed evidence: the documented runner run whose report carries the run's WAV, the private route live in-flight, the teardown and cleanup standing, a live-owner module spared, and the route ownership holding against a caller-set variable — plus the change's scoped-surface gate decided on this item's own contribution: the diff of this record's own commits (the commits the #60 issue owns: from the tip recorded at the start of this record's implementation to the gate moment) listing exactly the record's scoped two-file set (SC-5's gate; the anchor pinned here — the record's own contribution diff, never the sibling commits'. At the review surface the same gate runs over the #60 issue's squashed per-issue commit).
- **RED:** the gate decides — with the rig landed (items 1–2), the executed run either delivers each instrument's fact or fails on the defect; pre-items the gates could not run (the rig was absent).
- **GREEN:** none (verification item riding item 1's change).
- **Tier marks:** no authored test; instrument class = executed runner runs + module/process/runtime observations (recorded dispatch evidence under the store record's `evidence/` root — the run's WAV, the sweep outputs, the route-line captures).
- **Instrument:** SC-2's run+report+WAV gate; SC-3's in-flight `pw-dump`/`/proc` observations; SC-4's post-run sweep + the stale-module cleanup-first leg; SC-10's live-owner discrimination (the placeholder module seeded pre-run, spared post-run, torn down by the instrument); SC-12's caller-variable run (the child's `PULSE_SINK` observed); SC-5's scoped-surface gate over the record's own diff (`git diff <tip-at-60-implementation-start> --name-only` exactly {scripts/run-tests.sh, AGENTS.md}).

**Item 4 — the retention gate (SC-7).**
- **Deliverable:** executed evidence: a pre-seeded older WAV in an earlier report dir is gone after a run; the newest run's WAV is the sole per-run WAV.
- **RED:** the gate decides (post-items-1–2 the retention behavior executes; pre-items it does not exist).
- **GREEN:** none (verification item).
- **Tier marks:** no authored test; instrument class = executed runner run + `find` sweep (recorded dispatch evidence).
- **Instrument:** SC-7's seeded-run gate (the seed, the run, the one-WAV sweep, the older dirs' non-WAV artifacts intact).

**Item 5 — the red-run gate (SC-9).**
- **Deliverable:** executed evidence: a red suite run delivers its WAV and teardown (the failing run's audio as review evidence).
- **RED:** the gate decides (the red path executes once the rig is in force; the scratch failing probe seeds the red state).
- **GREEN:** none (verification item).
- **Tier marks:** the scratch failing probe is an `ephemeral`-class artifact per the test-discipline card — created for the instrument run, removed by the same instrument, never committed (SC-5's diff gate guards the impermanence); no authored persisted test exists.
- **Instrument:** SC-9's seeded-red gate (the suite's nonzero exit, the red report's WAV with nonzero frames, the post-run sweeps, the scratch probe's removal verified).

**Item 6 — the boundary gates (SC-8, SC-11).**
- **Deliverable:** executed evidence: the unestablishable-route loud-fail (SC-8) and the recorder-death boundary (SC-11) — two short executions (SC-8's is pre-suite and seconds-scale; SC-11's rides a green run with the recorder killed mid-run, the kill pinned to follow audio flow: the instrument waits until the recorder's output file carries nonzero frames (file growth observed), then kills — never a fixed pre-audio point).
- **RED:** the gates decide (post-items-1–2 the rig's failure paths execute; pre-items they existed on no path).
- **GREEN:** none (verification item).
- **Tier marks:** no authored test; instrument class = executed runner runs (recorded dispatch evidence).
- **Instrument:** SC-8's named-form run (route unestablishable → nonzero exit, stated reason, no gdUnit invocation, no new report, no fixture) + SC-11's killed-recorder run (the kill follows the capture's first nonzero-frames point; the run completes; the notice on output; the partial WAV delivers; the teardown sweeps clean).

## 4. Dependency order

Item 1 → item 2 → item 3 → item 4 → item 5 → item 6. Items 1–2 are the change items; every later item's gates run on the changed runner (the daisy-chain: item 1's commit is item 2's RED precondition, and so on — the verification items could not execute their instruments against an unrigged runner). Item 3 before item 4: the retention gate consumes the delivery the green-path pack first demonstrates (the newest run's WAV exists before a subsequent run's cleanup is observed). Item 5 after item 3: the red run's gate reads the same delivery contract; item 6 last: the boundary gates are the outermost paths (the change items' mainline evidence precedes the boundary sweeps). No cycles: no item's RED or GREEN depends on a later item.

## 5. Traceability

| Item | SC |
|---|---|
| Item 1 | SC-1, SC-7, SC-10, SC-12 (implementation) |
| Item 2 | SC-6 |
| Item 3 | SC-2, SC-3, SC-4, SC-5, SC-10 (gate), SC-12 (gate) |
| Item 4 | SC-7 |
| Item 5 | SC-9 |
| Item 6 | SC-8, SC-11 |

Every SC (SC-1..SC-12) is covered by at least one item; no item lacks a trace. SC-5's implementation-side contract traces to item 1 (the deliverable's contracts) and its gate is item 3's instrument (the record's own diff); SC-10's and SC-12's implementation vs. gate legs trace to item 1 (the deliverable) and item 3 (the executed evidence).

## 6. Verification summary

No authored persisted tests exist (the change is one shell script + one doc file; the suite's test files are out of scope by the spec's Not Included — the instrument pack executes the documented runner itself). Verification: items 1–2 through fact checks (greps); items 3–6 through executed runner runs and module/process observations, with each item's evidence stored under the record's `evidence/` root (recorded dispatch evidence, cycle time). SC-5's scoped-surface gate runs twice by design: at item 3's cycle time (over the record's own commits, on the stacked branch) and at the review surface (over the #60 issue's squashed per-issue commit). Heavier executions (the suite runs) are the documented runner's own minutes — the spec's cost frame states their economics. At PR-check time: items 1–2's structural greps and item 3's SC-5 gate re-run over the #60 per-issue commit's state.
