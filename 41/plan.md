# [PLAN] Godot 3.x→4.7+ conversion defect — DieTracker in-play accounting repair

## 1. Goal

This plan implements the #41 spec: `DieTracker`'s four in-play accounting selector loops move from 3.x name-suffix matching (whose premise — `@<Name>@<n>` duplicates — Godot 4.x's type-based `add_child` rename lapsed) to class-identity selection over `Consts.GROUP_DICE`, so every die in play is accounted at any count. The corridor traversal suite's held tracker-accounting anchors (#40 item 1) become satisfiable and are the behavioral evidence at multi-die scale; the committed level-1 suites are the no-regression gate. Artifact surfaces: `mukunum-akisuwok-mayuk/scripts/dice/DieTracker.gd` (one file), the finding suite in `mukunum-akisuwok-mayuk/test/CorridorTraversalTest.gd` (unblocks and de-diagnoses), and the committed suite run.

## 2. Execution surface

- Repo root: this repository (session `project_root`); game project under `mukunum-akisuwok-mayuk/`. Branch: the #40 scope's open branch `feature/40-p5-harness-parity-regression` (the remediation rides the developer-mandated scope; its commit is one of the PR's per-issue squashed commits). Base tip `7afdf87`, trunk-verified at branch creation.
- Engine authoring: gdmcp-only (`.tools/gdmcp/bin/gdmcp`, editor on Xvfb serving `:9080`) for `DieTracker.gd`; `.uid` sidecars commit with the change.
- Test harness: `scripts/run-tests.sh` from the repo root.

## 3. Items

### Item 1 — The selector repair (DieTracker.gd) + the corridor accounting GREEN

- **Deliverable**: `scripts/dice/DieTracker.gd`'s four selector loops (`in_play:105`, `in_play_count:112`, `has_in_play:119`, `in_play_set:126`) replace `die.name == "DieNode" or die.name.begins_with("@DieNode@")` with `die is DieNode`; the corridor traversal suite's tracker-accounting scenario (de-diagnosed — DIAG prints removed) runs its multi-die anchors green against the repaired tracker.
- **RED**: the live run already recorded — `in_play()` fixed at `5` across three real-flow spawns (values 1/20/4, `group=true`), `has_in_play(20)` false, name-pattern filter verbatim at the four sites (report_69, 2026-12-06).
- **GREEN**: the gdmcp edit + suite edit; the anchors pass.
- **Tier marks**: no new test authored — the finding suite's anchors are the instrument (marked `regression` at its creation).
- **Instrument**: `bash scripts/run-tests.sh` — the corridor suite green; plus the SC-2 grep: `grep -n "@DieNode@\|name == \"DieNode\"" mukunum-akisuwok-mayuk/scripts/dice/DieTracker.gd` returns zero matches.

### Item 2 — The no-regression gate (SC-3's committed-surface run)

- **Deliverable**: the committed suites (`GameLoopTest`, `DieFaceTest`, `P4WiredLoopProbe` and the full default gate) run green against the repaired tracker.
- **RED**: precondition is item 1's commit — the same runner state with the repair landed; the gate is the delivered anchors' pass.
- **GREEN**: full default-run exit 0.
- **Tier marks**: no test authored.
- **Instrument**: `bash scripts/run-tests.sh` overall summary, exit 0.

## 4. Dependency order

Item 1 → Item 2: the no-regression gate reads the repaired tree (item 1's commit is its precondition). No cycles.

## 5. Traceability

| Item | SC(s) |
|---|---|
| 1 | SC-1, SC-2 |
| 2 | SC-3 |

Every SC covered; no orphan item.

## 6. Verification summary

- Authored tests: none new; the corridor suite's anchors (authored under #40 item 1, `regression` tier) verify SC-1; the default gate verifies SC-3; the grep verifies SC-2.
- Cycle-time runs: the runner (items 1–2) and the grep (item 1). PR-check: the same runs re-executed with the PR's evidence.

## 7. Status boundary

No status fields or completion markers — state lives in the pipeline; loop history in `.issues/41/audit/validation.yaml`.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
