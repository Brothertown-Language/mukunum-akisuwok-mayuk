# Plan — #36 spec: run-tests.sh import-pass isolation

## Goal

Deliver the #36 spec's change: rewrite the committed headless gdUnit4 runner
(`scripts/run-tests.sh`) so its import pass and suite run inside an isolated
temporary copy of the project tree and the working tree's tracked content is never
resaved, with report artifacts copied back to the preserved #34 contract path. The
artifact surface is the single script `scripts/run-tests.sh`; no other tracked file
changes.

## Execution surface

Repository: the session root repo (`mukunum-akisuwok-mayuk`, root checkout). Work
runs on the feature branch created for #36 at implementation start, based on the
verified trunk tip. Environment facts the items' verification depends on: the
vendored Godot binary provisioned at `.godotengine/` (`scripts/provision-godot.sh`
already run — the runner's own presence check requires it) and the Godot project
`mukunum-akisuwok-mayuk/` present. No live editor is required for verification; the
spec's defect class is defined by the runner's mutation of working-tree tracked
files, independent of an open editor.

## Items — one item per success criterion

**Item 1 — serves SC-3.**
- **Deliverable:** the rewritten `scripts/run-tests.sh` — the working-tree import
  invocation removed; the run executes entirely against a temporary real-byte copy
  of the project tree (built with `cp -a`, excluding `.godot/` and prior `reports/`),
  with import pass, gdUnit4 suite invocation (same args), report artifact copy-back
  into `mukunum-akisuwok-mayuk/reports/`, and trap-based copy cleanup; the existing
  contract surfaces (binary check, project check, import-failure exit path, exit-code
  passthrough, root invocation) preserved.
- **RED:** the current script fails SC-3 — `grep -- '--import' scripts/run-tests.sh`
  shows an import pass whose `--path .` resolves to the working-tree project
  directory (`SCRIPT_DIR/../mukunum-akisuwok-mayuk`).
- **GREEN:** the import's project argument becomes a path inside the temporary copy
  the script constructs; no `--import` invocation targets `$PROJECT_DIR`.
- **Tier marks:** no authored tests — the deliverable is a shell runner whose tier
  surface is the executed-run instrument itself; scratch observation stays out of
  test files (ephemeral).
- **Instrument:** grep + read SC-3 check, plus one executed run
  (`bash scripts/run-tests.sh`) verifying the runner still reaches the suite.

**Item 2 — serves SC-1.**
- **Deliverable:** executed-run evidence that a full runner run with `.godot` absent
  leaves the working tree's tracked project content unmodified (before/after
  `git diff` + `git status --porcelain` over `mukunum-akisuwok-mayuk/` identical);
  this is observation of the state Item 1's rewrite produced, not a file change —
  the deliverable is the recorded instrument output, kept as work evidence, out of
  tracked files.
- **RED:** executed against the current (pre-Item-1) state, the assertion fails: a
  run of the current script changes tracked working-tree project content — before
  and after `git diff` + `git status --porcelain` over `mukunum-akisuwok-mayuk/`
  differ (the 2026-12-04 record corroborates: dropped config rows in git diff).
- **GREEN:** no further code change — Item 1's isolation is the GREEN; this item
  verifies it at system level.
- **Tier marks:** no authored tests — executed-run fact check (ephemeral evidence).
- **Instrument:** `rm -rf mukunum-akisuwok-mayuk/.godot`; capture `git diff` +
  `git status --porcelain`; `bash scripts/run-tests.sh`; re-capture; compare — after
  equals before.

**Item 3 — serves SC-2.**
- **Deliverable:** executed-run evidence that the suite executes end to end on the
  isolated copy and the report artifacts land at the contract path
  (`mukunum-akisuwok-mayuk/reports/report_N/results.xml`); as with Item 2, the
  deliverable is recorded instrument output, not a file change.
- **RED:** executed against the current (pre-Item-1) state, the assertion fails:
  a run of the current script executes the suite against the working-tree project
  (`--path .` resolving to `$PROJECT_DIR`), so SC-2's isolated-copy observable —
  the suite running on a temporary copy with artifacts copied back — is unmet.
- **GREEN:** no further code change — Item 1's design (suite inside the copy,
  copy-back) is the GREEN; this item verifies it.
- **Tier marks:** no authored tests — executed-run fact check (ephemeral evidence).
- **Instrument:** the same executed run as Items 1–2 (one full run serves all
  three instruments); verify the run's exit code prints the suite's status and the
  produced `reports/report_N/` contains `results.xml` in the working tree.

## Dependency order

Item 1 first — the rewrite is the subject Items 2–3 observe; their instruments
execute the rewritten runner and are meaningless against the pre-rewrite state.
Items 2 and 3 follow Item 1 and share one executed run (one run serves both SC-1's
and SC-2's observables); between them no ordering reason exists — Item 2's
position is recorded for determinism, Item 3 last. No cycles: every RED/GREEN above
depends only on prior items.

## Traceability

| Item | Success criteria |
|---|---|
| Item 1 | SC-3 (+ delivers the surface SC-1, SC-2 observe) |
| Item 2 | SC-1 |
| Item 3 | SC-2 |

## Verification summary

No authored tests at any tier exist in this plan: the deliverable is a single shell
runner whose verification is execution. Verification classes: Item 1 — fact check
(grep + read) plus one executed run; Items 2–3 — executed-run instruments
(ephemeral evidence, recorded in the session's work evidence, never in tracked test
files). At cycle time (implement), one full `bash scripts/run-tests.sh` execution
serves Items 1–3's instruments together, followed by the structural SC-3 check.
No PR-check-time runs beyond the same instrument class are planned.

## Status boundary

Implementation state lives in the pipeline; this plan carries no STATUS fields,
completion markers, or progress indicators.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
