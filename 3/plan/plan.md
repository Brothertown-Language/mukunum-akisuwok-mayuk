# [PLAN] #3 — gdUnit4 headless test harness

## Goal

Vendor gdUnit4 v6.2.0 into the game project, enable it, wire a headless runner entry driving the vendored 4.7-stable binary (#8) against a smoke suite, and land the `reports/` run convention — per `.issues/3/spec.md` (R-1/R-2/R-3 → SC-1/SC-2/SC-3/SC-4). This delivers the verification instrument the port work (#11) will consume.

## Execution surface

- Repo: `mukunum-akisuwok-mayuk` (workspace root; no registered submodules).
- Files: vendored tree `mukunum-akisuwok-mayuk/addons/gdUnit4/` (new); `mukunum-akisuwok-mayuk/project.godot` (enabled-plugins edit); `mukunum-akisuwok-mayuk/test/` (new smoke suite); `scripts/run-tests.sh` (new runner entry); report run directory `mukunum-akisuwok-mayuk/reports/report_1/` (runner output, committed as SC-1's artifact evidence).
- Vendor sources (read-only references, reviewed live 2026-12-02): `/home/muksihs/git/catacomb-paws/my-game/addons/gdUnit4/` (plugin.cfg v6.2.0; `runtest.sh`, `runtest.cmd`, `src/`, `bin/`) and its `test/SplashTest.gd` smoke shape. Inputs, never edits.
- Binary (provided, #8): `.godotengine/Godot_v4.7-stable_linux.x86_64` present (version-verified 2026-12-01 per merged PR #10).
- Branch: feature branch per `git-workflow-branch` conventions, created before the first file modification.
- No build framework declared; verification runs the harness's own instruments (runner runs, report reads, greps).

## Verified facts stated once (input to items)

- Runner contract (addon `runtest.sh`, read live 2026-12-02): accepts `--godot_binary <path>` or `GODOT_BIN` env (falls back, exits 1 with a clear message when unset — spec edge-case 1's missing-binary clear error comes from the addon shell itself); forwards filtered args to `GdUnitCmdTool.gd`; final `exit_code` propagates the suite outcome. Invocation of the addon's `GdUnitCmdTool.gd` uses `-s -d --remote-debug tcp://127.0.0.1:0`.
- The engine's own `--headless` flag is passed through the runner's filtered args (sibling usage: arguments after the binary flag).
- gdUnit4 report convention: run output lands under `res://reports/report_N/` (`results.xml` + HTML) inside the project dir — mirror of the reviewed `catacomb-paws/my-game/reports/report_1…report_6` layout.
- Smoke shape (sibling `test/SplashTest.gd`, read live 2026-12-02): `extends GdUnitTestSuite`, `assert_bool(ResourceLoader.exists("res://…")).is_true()` scene-presence assertions.
- Our project (post-#4, read live 2026-12-02): `run/main_scene="res://scenes/menus/main_menu/main_menu.tscn"`; `[autoload]` carries four maaacks template entries; `editor_plugins/enabled` currently `("res://addons/godot_mcp/plugin.cfg", "res://addons/maaacks_game_template/plugin.cfg")`.
- Core behavior available at baseline: the main-menu scene exists and loads as a `PackedScene` — that is the project-load + core-behavior pair SC-3 names; deeper game behaviors arrive with #11 and are spec-excluded (Not Included §2).
- `.godot/` is gitignored (project baseline); imports are built on first headless run — the runner's first run may perform import work before test execution.

## Dependency order

Items 1 → 2 → 3 → 4 → 5. The plugin must be vendored (1) before the enablement edit references it (2); the smoke suite (3) extends `GdUnitTestSuite` from the vendored addon; the runner (4) drives the suite (3); the failure-detection probe (5) exercises the delivered pipeline end-to-end and is committed only after its restore run confirms green.

## Verification summary

- Tiers: regression for all items (mark-on-creation). The item 3 smoke suite is authored test content (tier: regression) and is itself SC-3's deliverable; no other authored test files — scratch observation from items 4–5 is `ephemeral` and stays out of test files. Consuming-repo behavioral route: deliverable lives here, no `tests-v2` harness machinery imported.
- Items 1–3: structural instruments (file/grep checks), RED-confirmed failing first.
- Items 4–5: behavioral instruments — full headless runs at cycle time for RED/GREEN evidence and again at suite-green/PR-check against the final committed tree.

## Items

### Item 1 — vendor the gdUnit4 addon (SC-4, content half)

- **Deliverable**: `mukunum-akisuwok-mayuk/addons/gdUnit4/` — full vendored copy of the reviewed sibling's addon directory, as-is (v6.2.0; `plugin.cfg`, `plugin.gd`, `bin/`, `src/`, `runtest.sh`, `runtest.cmd`, LICENSE, icons).
- **RED**: directory absent (SC-4 grep precondition: `plugin.cfg` under `addons/gdUnit4/` fails).
- **GREEN**: copy from the read-only sibling reference; no content edits.
- **Instrument**: SC-4 grep — `plugin.cfg` present under `mukunum-akisuwok-mayuk/addons/gdUnit4/`, version line reports `6.2.0` (R-1 pin).

### Item 2 — project enablement (SC-4, wiring half)

- **Deliverable**: `mukunum-akisuwok-mayuk/project.godot` — `res://addons/gdUnit4/plugin.cfg` joined into `editor_plugins/enabled`.
- **RED**: grep fails on absent `gdUnit4` entry in `enabled`.
- **GREEN**: apply the edit (append to the existing PackedStringArray).
- **Instrument**: SC-4 grep — `project.godot` `editor_plugins/enabled` contains `gdUnit4`.

### Item 3 — smoke suite (SC-3)

- **Deliverable**: `mukunum-akisuwok-mayuk/test/` — `ProjectLoadTest.gd`: (a) project-load assertion — `ResourceLoader.exists` for `res://project.godot` context plus the suite's own headless execution loading the project; (b) core-behavior assertion — `res://scenes/menus/main_menu/main_menu.tscn` exists and loads as a `PackedScene` with its expected scene name. Tier: regression (mark-on-creation).
- **RED**: suite absent — the runner command (once present) cannot target a nonexistent test directory; at this item's cycle the RED is the file-absence fact check plus a dry run of the run invocation shape returning a not-found error.
- **GREEN**: write the suite following the sibling smoke shape.
- **Instrument**: file check + (with item 4's runner) passing run listing both test names in the report. Note: item 3's GREEN completes structurally (suite file exists, valid GDScript parse); its behavioral pass lands with item 4's run — dependency order above.

### Item 4 — headless runner entry + passing run (SC-1)

- **Deliverable**: `scripts/run-tests.sh` — repo-root entry that: guards the missing binary (clear error naming scripts/provision-godot.sh), resolves the vendored binary path, invokes `mukunum-akisuwok-mayuk/addons/gdUnit4/runtest.sh --godot_binary <binary> --path <project> --headless -a <testdir>` against the project, propagates the addon runner's exit code (zero = all pass, nonzero = any failure), and confirms the report run directory under `mukunum-akisuwok-mayuk/reports/report_N/` carries `results.xml` + HTML.
- **RED**: entry absent — invocation fails (file-absence fact check), and no report run directory exists with `results.xml`.
- **GREEN**: write the entry and execute the run end-to-end.
- **Instrument** (SC-1 as written, behavioral): run the runner headlessly against the suite; assert exit code 0; assert `mukunum-akisuwok-mayuk/reports/report_1/results.xml` and the HTML report exist. Report run directory committed as evidence per the spec's artifact criterion (R-2/SC-1) — `.gitignore` handling: the sibling ignores its own reports at its parent repo's `.gitignore` (`my-game/reports/`, verified live), while this repo's baseline carries no such entry (verified live); keep this repo's baseline as-is — the report run directory is committed here as SC-1's artifact evidence.

### Item 5 — failure detection exercised (SC-2)

- **Deliverable**: instrumented evidence cycle — temporarily inject a failing assertion into the smoke suite → run → verify nonzero exit and a failure record in `results.xml`; restore the suite → run → verify zero exit. No committed content change beyond the report run directories (the injected state is transient; the restored suite is item 3's deliverable unchanged).
- **RED**: precondition — the passing pipeline from item 4 is in place; the probe itself is the demonstration that the runner is not failing to detect (RED here is the injected run's nonzero exit).
- **GREEN**: restore, re-run green.
- **Instrument** (SC-2 as written, behavioral): injected run exits nonzero with the failure named in the report; restored run exits zero.

## Traceability

| Item | SC | Requirement |
|---|---|---|
| 1 | SC-4 (content) | R-1 |
| 2 | SC-4 (wiring) | R-1 |
| 3 | SC-3 | R-3 |
| 4 | SC-1 | R-2 (exit-code + report half) |
| 5 | SC-2 | R-2 (failure-detection half) |

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
