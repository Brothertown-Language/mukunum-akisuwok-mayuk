# [PLAN] Godot 3.x→4.7+ conversion defect — DieTracker in-play accounting repair

## 1. Goal

This plan implements the #41 spec: `DieTracker`'s four in-play accounting selector loops move from 3.x name-suffix matching (whose premise — `@<Name>@<n>` duplicates — Godot 4.x's type-based `add_child` rename lapsed) to class-identity selection over `Consts.GROUP_DICE`, so every die in play is accounted at any count. One atomic item: the repair, the finding suite's de-diagnosis, and the full default-run verification (the runner's `-a "res://test"` gate collects the corridor anchors and every committed suite in one run, covering SC-1, SC-2, and SC-3 together). Artifact surfaces: `mukunum-akisuwok-mayuk/scripts/dice/DieTracker.gd` (one file), the finding suite `mukunum-akisuwok-mayuk/test/CorridorTraversalTest.gd` (unblocks and de-diagnoses), and the committed suite run.

## 2. Execution surface

- Repo root: this repository (session `project_root`); game project under `mukunum-akisuwok-mayuk/`. Branch: the #40 scope's open branch `feature/40-p5-harness-parity-regression` (the remediation rides the developer-mandated scope; its commit is one of the PR's per-issue squashed commits). Base tip `7afdf87`, trunk-verified at branch creation.
- Engine authoring: gdmcp-only (`.tools/gdmcp/bin/gdmcp`, editor on Xvfb serving `:9080`) for `DieTracker.gd`; `.uid` sidecars commit with the change.
- Test harness: `scripts/run-tests.sh` from the repo root — its default run collects `res://test` in full (corridor anchor + committed level-1 suites in one exit code).

## 3. Items

### Item 1 — The selector repair + the corridor accounting anchors + the committed-surface gate

- **Deliverable**: `scripts/dice/DieTracker.gd`'s four selector loops (`in_play:105`, `in_play_count:112`, `has_in_play:119`, `in_play_set:126`) replace `die.name == "DieNode" or die.name.begins_with("@DieNode@")` with `die is DieNode`; the corridor traversal suite's tracker-accounting scenario is de-diagnosed (DIAG prints removed) so its multi-die anchors assert the accounting directly; the change is committed on the scope branch.
- **RED**: the live run already recorded — `in_play()` fixed at `5` across three real-flow spawns (values 1/20/4, `group=true`), `has_in_play(20)` false with the die in the group, name-pattern filter verbatim at the four sites (report_69, 2026-12-06); the corridor suite's accounting scenario fails on exactly these asserts.
- **GREEN**: the gdmcp selector edit + the suite de-diagnosis; the accounting anchors pass and the full default run exits 0 (the same run covers the committed level-1 suites' anchors — the no-regression half of SC-3).
- **Tier marks**: no new test authored in this item — the finding suite's anchors are the instrument (marked `regression` at their creation under #40 item 1).
- **Instrument**: `bash scripts/run-tests.sh` — overall summary exit 0 with the corridor suite's accounting scenario green (SC-1); plus the SC-2 grep — `grep "@DieNode@\|name == \"DieNode\"" mukunum-akisuwok-mayuk/scripts/dice/DieTracker.gd` matches nothing (GNU grep exits 1 on zero matches, so the pass condition is the zero-match result, run as `! grep ...` for an exit-0 form) — asserting zero name-pattern dice selection (SC-2).

## 4. Dependency order

Single item — its RED (the recorded failing state) precedes its GREEN (the repair) within the one cycle; no cross-item ordering.

## 5. Traceability

| Item | SC(s) |
|---|---|
| 1 | SC-1, SC-2, SC-3 |

Every SC covered by one item; no orphan item.

## 6. Verification summary

- Authored tests: none in this plan; the corridor suite's anchors (authored under #40 item 1, `regression` tier) verify SC-1; the default gate's committed suites verify SC-3 in the same run; the grep verifies SC-2.
- Cycle-time runs: the runner (item 1) and the grep (item 1). PR-check time: the same runs re-executed as the PR's evidence.

## 7. Status boundary

No status fields or completion markers — state lives in the pipeline; loop history in `.issues/41/audit/validation.yaml`.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
