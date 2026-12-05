# Spec — run-tests.sh import-pass isolation (converted from the #36 defect record)

**Problem Statement:** `scripts/run-tests.sh` runs `godot --headless --import` against
the working-tree project on every invocation. On this machine that pass resaves
committed project files (`project.godot`, scene files such as
`mukunum-akisuwok-mayuk/scenes/menus/main_menu/main_menu.tscn`) — section reordering
plus dropped rows (`window/dpi/allow_hidpi=true`, `window/vsync/vsync_mode=0`). When
the live Godot editor (gdmcp host from `./launch.sh`) holds stale buffers for the same
paths, Godot raises "Files have been modified outside Godot"; an "Overwrite" answer
pushes the drift back over committed content. Observed live 2026-12-04 as git diffs
dropping the two rows above.

**Root Cause / Motivation:** the runner treats the working tree as the import
workspace: `--import` starts the editor, resaves reserialized project/scene files, and
quits. Importing against the same directory the live editor is editing is the defect
class — the fix removes that contact, not the import itself (the import is required:
gdUnit4's class_name globals stay unresolvable until the first import pass registers
`global_script_class_cache.cfg`).

**Approach Chosen:** the runner never imports the working tree. Each run: copy the
project tree out to a temporary directory (excluding `.godot/` editor cache and the
untracked `reports/` output), run `--import` and the gdUnit4 suite inside the copy, then
copy the produced gdUnit4 report artifacts back to the working tree's `reports/`.
The working tree's committed files are never resaved by any Godot process the runner
starts.

**Alternatives Considered & Why Discarded:**
- *Conditional import pass* (run `--import` only when `.godot` is missing/stale):
  reduces the race frequency but does not close it — an editor-open session with a
  stale cache still triggers the identical resave. Rejected: the import-race defect
  class must become untriggerable, not rarer.
- *Editor-side mitigation* (a project or editor setting making the "Files have been
  modified outside Godot" prompt auto-reload): verified absent — Godot exposes no
  project or editor setting for auto-reloading resources/scenes on external change
  (auto-reload exists for scripts only); godot-proposals#15207 (opened 2026-07-17,
  still open) requests exactly this capability. Rejected: no shipped engine surface
  exists to build on.

**Key Design Decisions:**
- Real-byte copy (`cp -a`), never hardlink copies (`cp -al`): a hardlink copy makes
  the copy's resaves truncate files shared with the working tree — reintroducing the
  defect through another route. Tradeoff: each run pays one directory-tree copy of the
  project (~217 MB excluding `.godot` and `reports/`), seconds of runtime.
- Tests run inside the copy, not in the working tree with a cached-import back-copy:
  one isolated Godot lifetime covers import plus suite, and gdUnit4's own writes
  (reports, run artifacts) likewise never touch the working tree. Tradeoff: report
  files need an explicit copy-back step.
- Report copy-back preserves #34's contract: output lands under
  `mukunum-akisuwok-mayuk/reports/report_N/` as before; the `reports/` directory stays
  gitignored, so the copy-back writes no tracked content.

**User Intent / Original Prompt:**
- #36 record (2026-12-04), quoted verbatim from the record's pre-conversion body,
  preserved in this record's provenance artifact `.issues/36/original-record.yaml`
  (store commit `31085cc`): "This record is the import-race half of the original
  `[DEFECT] run-tests.sh coexistence` report (#34), split with #34's conversion: #34
  now governs the test-run reports tracking policy and links back to this record as
  its sibling." — and, from the same artifact's Impact section: "Data-corruption
  class: committed `project.godot` / scene content can be silently overwritten
  through the live editor's stale-buffer 'Overwrite' dialog."
- Floor ruling (2026-12-03, #31): gdmcp is the sole permitted route for authoring
  engine files; the runner's direct binary invocation behind the committed runner
  contract (issue #3 R-2) stays sanctioned as the harness's own path.
- "For #36, is there a project setting that can set Godot to always import and instead
  of prompting?" (2026-12-05) — answered: none exists (see Alternatives).
- "#36 approved for pr" (2026-12-05) — approval token carrying the change through all
  pipeline phases up to the PR boundary.

## Not Included

- The gdUnit4 test suite's content, and the tests' own pass/fail state — out of scope:
  this change alters where the suite runs, never what it asserts.
- The test-run reports tracking policy — that contract lives in the sibling record
  #34's delivered work and is preserved, not redesigned.
- The gdmcp/launch.sh editor coexistence generally — the runner is the only surface the
  observed failures name.
- Upstream Godot (godot-proposals#15207) — the engine's missing setting is recorded
  here as research, not as work this repo does.

## Requirements

- **R-1:** `scripts/run-tests.sh` SHALL NOT run any Godot `--import` pass against the
  working-tree project directory (`mukunum-akisuwok-mayuk/`).
- **R-2:** `scripts/run-tests.sh` SHALL run its import pass and its gdUnit4 suite
  inside an isolated temporary copy of the project tree; the copy SHALL be a real
  (non-hardlink) copy, excluding `.godot/` and the prior `reports/` output.
- **R-3:** `scripts/run-tests.sh` SHALL copy the gdUnit4 report artifacts produced by
  the run into the working tree's `mukunum-akisuwok-mayuk/reports/` directory before it
  exits.
- **R-4:** `scripts/run-tests.sh` SHALL preserve the existing contract surfaces:
  the vendored-binary presence check, the project-presence check, the import-failure
  exit path, exit code semantics (0 = all pass, nonzero = any failure), and the
  `bash scripts/run-tests.sh` entry from the repo root.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | A full `scripts/run-tests.sh` run (with `.godot` absent, the fresh-checkout state the runner must serve) leaves the working tree's tracked project content unmodified: `git status --porcelain` reports no modifications under `mukunum-akisuwok-mayuk/` beyond pre-existing ones, and `git diff` over tracked `mukunum-akisuwok-mayuk/` files is empty. | behavioral | Run `rm -rf mukunum-akisuwok-mayuk/.godot && git stash list` no-op; before the run record `git diff` + `git status --porcelain` output of the project tree; run `bash scripts/run-tests.sh`; after the run diff the recorded before/after outputs — after-state must equal before-state. |
| SC-2 | The suite executes end to end on the isolated copy: the run exits with the suite's pass/fail status and produces at least one gdUnit4 report directory with `results.xml` in the working tree's `mukunum-akisuwok-mayuk/reports/`. | behavioral | Run `bash scripts/run-tests.sh`; verify a command exit and `ls mukunum-akisuwok-mayuk/reports/report_N/results.xml` for the run's produced N. |
| SC-3 | The runner contains no `--import` invocation whose `--path` (implicit or explicit) resolves to the working-tree project directory. | structural | Grep `scripts/run-tests.sh` for `--import` and read the surrounding copy's target — the import's project path must lie inside the temporary copy path the script constructs, never `$PROJECT_DIR`. |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `scripts/provision-godot.sh` (vendored Godot 4.7-stable + gdmcp provisioning) | The runner's binary check assumes a provisioned `.godotengine/`; the verification environment needs it provisioned. | satisfied |
| #34 (test-run reports policy) | R-3 preserves the reports path #34's delivered work fixed; the copy-back must respect the `.gitignore` exclusion (untracked output stays untracked). | satisfied |
| #3 (committed headless gdUnit4 runner contract) | The runner entry contract (`bash scripts/run-tests.sh`, exit semantics) is the surface this change modifies and preserves. | satisfied |

## Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-3 |
| R-2 | SC-1, SC-2 |
| R-3 | SC-2 |
| R-4 | SC-1, SC-2 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Godot command-line reference | doc | https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html | Fetched 2026-12-05 — `--import` implies `--editor` and `--quit`; imports resources then quits |
| godot-proposals#15207 | upstream proposal | https://github.com/godotengine/godot-proposals/issues/15207 | Fetched 2026-12-05 — open; no editor/project setting exists for auto-reloading resources/scenes on external change (scripts only) |
| #36 record (local + tracker) | issue store | `.issues/36/`, https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/36 | Read 2026-12-05 — observed failure record, candidate directions, split provenance from #34 |
| `scripts/run-tests.sh` at trunk `9e8fc20`^ | code | `scripts/run-tests.sh` lines 26–31 | Read 2026-12-05 — unconditional `--import --path .` with output discarded |

## Cost Frame

- **SC-1 (no working-tree mutation):** acting — one full runner run plus git
  before/after capture (minutes); skipping — the defect class stays live: every agent
  session running the documented check command while an editor is open risks
  silently-dropped committed config rows, recovery cost high.
- **SC-2 (suite executes, reports produced):** acting — the same run as SC-1 (the
  instruments share a run); skipping — the runner could be silent-broken (copies,
  never runs) with the repair unproven.
- **SC-3 (no working-tree import path):** acting — one grep + read (seconds); skipping —
  a reintroduced working-tree import under a conditional branch would be shipped and
  observable only after the race strikes again.

## Edge Cases

- **Condition:** `.godot/` absent (fresh clone). **Expected:** the isolated copy imports
  cleanly and the suite runs; no working-tree `.godot` is created or required.
  (SC-1, SC-2 exercise this directly.)
- **Condition:** a second runner invocation while the first's reports exist. **Expected:**
  the copy-out excludes prior `reports/`, so stale report state cannot affect the run;
  copy-back adds the new `report_N` alongside prior outputs. (R-2, R-3.)
- **Condition:** import or suite failure inside the copy. **Expected:** the runner exits
  nonzero (import-failure path preserved; suite status propagated) and the copy is
  cleaned up; no working-tree state carries the failure. (R-4, SC-1.)
- **Condition:** copy-back when the working tree's `reports/` dir is absent
  (fresh clone). **Expected:** the runner creates it; output lands at the contract
  path. (R-3.)

## Completion gate

All of SC-1, SC-2, SC-3 pass against the delivered runner before this change is
complete — partial implementation is not permitted: a runner that still imports the
working tree in any branch, or that isolates the import but not the suite, fails the
gate.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
