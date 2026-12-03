# Plan — Godot 3.x→4.7+ conversion — P1: ingest + conversion spine (mukunum-akisuwok-mayuk#11)

## 1. Goal

Implement the P1 conversion spine the validated spec (`.issues/11/spec.md`, SC-1…SC-9) defines: land the 3.x source corpus into `mukunum-akisuwok-mayuk/`, run the official converter (discovery run on a scratch copy, then the landing conversion), migrate `project.godot` (settings mapping table + migrated input map), regenerate imports zero-fail, upgrade scene formats, register the four game autoloads beside the template layer with a gdUnit probe, record the residue scan, and re-derive the record's derived-view surfaces — every criterion verified by a runnable instrument with evidence recorded at `.issues/11/evidence/`. The plan is the ticket's implementation stage surface; the pipeline's PR gate closes the cycle (human merge).

## 2. Execution surface

- Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session-init rooted); branch `feature/11-p1-ingest-and-conversion-spine` off the verified trunk tip — main and origin/main verified equal at `88cd77d` (fetch+compare run live at branch creation; no registered submodules exist, so the branch card's per-submodule steps are n/a).
- Landing project: `mukunum-akisuwok-mayuk/` (config_version=5 baseline, five-entry autoload block incl. `MCPRuntimeProbe`, template `main_menu` entry).
- Source input (read-only): the sibling checkout `~/git/NumbersMaze.godot` (3.x corpus + 3.x `project.godot`; never modified — porcelain baseline protects it).
- Engine: vendored binary `.godotengine/Godot_v4.7-stable_linux.x86_64`; harness runner `scripts/run-tests.sh`; store record `.issues/11/` (its own `issues-data` worktree; evidence artifacts write there via `local-issues sync-file`/`sync`).
- Scratch workspace: `/tmp/opencode/` (pre-created, approved) — copy trees under `/tmp/opencode/p1-*`.

## 3. Items — one item per success criterion

**Item 1 — evidence baseline + committed instrument runner (SC-1's instrument, pre-state REDs).**
- **Deliverable**: `scripts/check_p1_spine.py` — the committed fact-check instrument runner implementing the SC-1/SC-3/SC-4/SC-6/SC-9 instruments and the SC-7 registration fact check (modes `--census`, `--porcelain-baseline`, `--settings`, `--input-map`, `--formats`, `--residue`, `--autoloads`), root-agnostic like the repo's existing checker precedent (`scripts/check_migration_doc.py`); plus the recorded filing-time baselines at `.issues/11/evidence/`: `census.txt` (per-directory file-class counts of the sibling corpus, exclusions per spec §2) and `porcelain-baseline.txt` (the sibling's pre-landing `git status --porcelain` output — untracked residue `?.issues/`, `?.opencode/` only).
- **RED**: the runner does not exist and no baseline evidence is recorded — the SC-1 instrument cannot run (fact: `scripts/check_p1_spine.py` absent).
- **GREEN**: the runner committed; its `--census` mode executed against the pre-landing tree produces a recorded FAIL output (missing directories) — the SC-1 RED evidence baseline.
- **Tier marks**: the runner is a fact-check instrument script, not a test suite; its docstring marks `Tier: regression` per mark-on-creation (the committed-instrument precedent of the repo's checker). No test files authored in this item.
- **Instrument**: run `python3 scripts/check_p1_spine.py --census` post-write — the recorded pre-landing FAIL is the artifact.

**Item 2 — corpus landing (SC-1).**
- **Deliverable**: the 3.x game-content corpus copied into `mukunum-akisuwok-mayuk/` with internal layout preserved: the census directories (`assets`, `audio`, `enemies`, `fonts`, `gamepad`, `graphics`, `levels`, `main`, `misc`, `nodes`, `player`, `scripts`, `text`, `themes`, `ui`) plus every root game file the recorded census counts — `NumbersMaze.gd`, `default_bus_layout.tres`, `default_env.tres`, `world_environment.tres`, `icon.png` (+ its `.import` sidecar) — and the corpus's `.import` sidecars (the card's documented reimport-flow input); publish/export scaffolding (android/, html5/, gradle/, docs/, tmp/, VCS metadata) excluded per spec §2. The sibling is copied FROM, never written TO. The recorded census is the exhaustive inventory basis; the prose list names the root files, the census recording governs.
- **RED**: Item 1's recorded census FAIL output (missing corpus directories).
- **GREEN**: the census compare passes (per-directory counts equal the recorded census; exclusions applied); the sibling's porcelain output still equals the recorded baseline (nothing added/modified/deleted on tracked paths).
- **Tier marks**: no test files authored; instrument class = fact check (the committed runner).
- **Instrument**: `python3 scripts/check_p1_spine.py --census --porcelain-baseline` — both modes exit 0; outputs captured to `.issues/11/evidence/`.

**Item 3 — converter discovery run on a scratch copy (SC-5, first half; the DD-3 record).**
- **Deliverable**: the recorded discovery evidence at `.issues/11/evidence/`: `converter-validate-scratch.txt` (the `--validate-conversion-3to4` dry-run listing), `converter-convert-scratch.txt` (the `--convert-3to4` run output), `scratch-import-loadability.txt` (a `--headless --import` run on the converted scratch, recording what 4.7 loads — the TileMap/TileSet loadability answer and the DynamicFont/Theme `.tres` parse outcomes the research card's gap rows name). The scratch copy: the full source tree (3.x `project.godot` + corpus) copied to `/tmp/opencode/p1-scratch/`, converted there under the vendored binary.
- **RED**: the discovery evidence files do not exist at the store record (decidable pre-run).
- **GREEN**: the three evidence files exist and carry the commands' outputs; the discovery facts (loadability answers, the converter's input-serialization mapping incl. deadzone behavior, the post-conversion scene-format header state) are stated in `scratch-import-loadability.txt` — recorded before the landing conversion (spec DD-3's decision 3).
- **Tier marks**: no test files authored; instrument class = recorded dispatch evidence.
- **Instrument**: the evidence files' presence + the commands' exit codes as captured; the header-state observation feeds Item 7's conditional.

**Item 4 — landing conversion run (SC-5, second half).**
- **Deliverable**: the official converter's token migration applied to the landed corpus: `--validate-conversion-3to4` on the landing project (its file listing inspected), then `--convert-3to4`; evidence at `.issues/11/evidence/converter-validate-landing.txt` + `converter-convert-landing.txt`. **Collateral-gate route (recorded at the 2026-12-03 cycle):** the validate listing showed ~65 4.x-authored addon/template files carrying false-positive rewrite rows (string/comment content matches — `"Directory not found"`→`"DirAccess..."`, `Path`→`Path3D` inside a doc comment, `list_dir_begin()` TODO-appenders on correct 4.x calls) — running convert with no exclude flag would corrupt the delivered addons. Route: the convert run executes on the landing project as stated, then every non-corpus landing path (addons/, scenes/, test/, project.godot, and all tracked paths outside the corpus set) is `git restore`d in the same step — the corpus keeps its conversion, the addons stay byte-identical to git HEAD, and the scratch-converted corpus (Item 3) serves as the cross-check that the deterministic conversion produced identical corpus bytes in both runs.
- **RED**: the landing-tree conversion evidence is absent; the landed corpus still carries 3.x-only serialization tokens (the scratch discovery's converted-output diff demonstrates what the landing tree should gain — e.g. `map_to_world`→`map_to_local`-class renames absent pre-run).
- **GREEN**: both landing-run evidence files recorded; the validate listing inspected and the collateral class recorded; the convert run executed on the landing project; the post-convert restoration leaves `git status` showing changes ONLY on corpus paths; a corpus-wide byte-diff against the scratch-converted corpus reports zero divergence.
- **Tier marks**: no test files authored; instrument class = recorded dispatch evidence.
- **Instrument**: the evidence presence + exit-code capture; the corpus byte-diff (landing vs scratch) + the restoration verification (`git status --short` filtered to non-corpus paths = empty).

**Item 5 — settings migration merge (SC-3).**
- **Deliverable**: `mukunum-akisuwok-mayuk/project.godot` gains the migrated game configuration per the recorded mapping table at `.issues/11/evidence/settings-mapping.md` — every migrated row carries source key → landing key/value → basis (converter-auto per the research card's rename families: window sizes→viewport/override keys, `use_vsync`→`vsync_mode` with the value mapped 0, environment defaults→`defaults/*`, bus layout; manual per trap row 8: stretch value `"2d"`→`"canvas_items"`, fullscreen bool→`display/window/size/mode` enum at the parity value the table records (the 4.x `Fullscreen` equivalent of the source's bool — the choice and its basis recorded, never silent), pixel-snap keys→`rendering/2d/snap/snap_2d_transforms_to_pixel` + `snap_2d_vertices_to_pixel` with the per-key assignment and any no-equivalent dropouts recorded in the table; `vsync_via_compositor` and the GLES2-fallback key dropped; 3.x-only keys with no 4.x row recorded as dropped); `importer_defaults` reconciled to the 4.7 importer's current option names (stale keys reconciled per the import run's observations, each reconciliation recorded); `[application]` presentational rows carried (boot splash, icon, quit-on-go-back), `config/name` stays the baseline's (recorded as baseline-owned, not migrated). The `[autoload]` block is deliberately not touched by this item — R-6's registration owns that surface at Item 10.
- **RED**: `python3 scripts/check_p1_spine.py --settings` against the pre-merge tree FAILs (source-declared rows absent: viewport sizes, snap keys, mode enum — the 4.7-migrated set missing).
- **GREEN**: the settings mode passes (every mapped row's key+value matches the recorded table; the dropped keys' greps return zero; no migrated row sits on a 3.x-only key).
- **Tier marks**: no test files authored; instrument class = fact check (the committed runner's settings mode).
- **Instrument**: `python3 scripts/check_p1_spine.py --settings` exit 0.

**Item 6 — input-map migration merge (SC-4).**
- **Deliverable**: `mukunum-akisuwok-mayuk/project.godot`'s `[input]` section set to the converter-migrated serialization (the converted scratch's `[input]` merged; the source's declared deadzone values carried — if the converter's output reset them to 4.x defaults, the merge applies the source's 0.5 values per the recorded table, the trap's fix shape); the 3.x→4.x event-serialization mapping (property renames + key-code recodes, e.g. arrow `scancode` values→4.x `keycode` constants) recorded in `settings-mapping.md` as the compare basis.
- **RED**: `python3 scripts/check_p1_spine.py --input-map` FAILs pre-merge (zero game actions on the landing project).
- **GREEN**: the input mode passes with the spec's enforcing assertions: the recorded 3.x→4.x serialization mapping applied to the SOURCE side, then per-action event-set equality between the source-mapped events and the landing block's migrated events (event types, joypad button/axis identifiers, key codes under the recorded mapping), order-insensitive within an action's event array; per-action deadzone compare against the source (0.5 throughout); the action-name set equal to the source's 24; the serialization-token scan — zero 3.x-only event property tokens (e.g. `scancode`) remaining in the migrated section. The landing-vs-scratch-converted section equality rides as an additional transcription check, never as a substitute.
- **Tier marks**: no test files authored; instrument class = fact check.
- **Instrument**: `python3 scripts/check_p1_spine.py --input-map` exit 0.

**Item 7 — scene-format upgrade (SC-9).**
- **Deliverable**: the landing corpus free of 3.x `format=2` resource/scene headers. The route is the observed post-conversion header state: if the converter's own re-save upgraded all corpus files (the Item-3/Item-4 observation), the item records the observed state with no new machinery; otherwise `mukunum-akisuwok-mayuk/tools/upgrade_scene_formats.gd` (an `extends SceneTree` headless pass: load each corpus `.tscn`/`.tres`, `ResourceSaver.save` to the same path, quit) runs under the vendored binary and its result is committed.
- **RED**: `python3 scripts/check_p1_spine.py --formats` FAILs against the post-conversion tree (format=2 headers present) — the scan output is the decision record.
- **GREEN**: the formats mode passes (zero `format=2` in the landing corpus's `.tscn`/`.tres`).
- **Tier marks**: no test files authored; the tool script (when needed) is a migration utility, marked in its header as a one-pass conversion tool; instrument class = fact check.
- **Instrument**: `python3 scripts/check_p1_spine.py --formats` exit 0.

**Item 8 — residue scan (SC-6).**
- **Deliverable**: `.issues/11/evidence/residue-scan.md` — the scan over the converted landing corpus enumerating each later-phase-owned class with its finding count or a stated zero: TileMap usage, node-level collision layer/mask, shape `extents`, `angle_to_point`, 2-arg `apply_impulse`, `MODE_CHARACTER`, `to_json`/`parse_json`, setget residue, DynamicFont/Theme resources (the 12k-line menu theme included); the report names itself as the P2–P4 rename-fix checklist.
- **RED**: the residue evidence file does not exist (decidable pre-scan).
- **GREEN**: `python3 scripts/check_p1_spine.py --residue` passes — every class present in the report with a stated count/zero, and the checklist naming recorded.
- **Tier marks**: no test files authored; instrument class = fact check (the runner's residue mode).
- **Instrument**: `python3 scripts/check_p1_spine.py --residue` exit 0.

**Item 9 — import regeneration zero-fail (SC-2).**
- **Deliverable**: the landing project importing zero-fail under the vendored binary: `.issues/11/evidence/import-log.txt` — a captured `--headless --import --path mukunum-akisuwok-mayuk` run with exit 0 and no `ERROR`/`FAIL` entries naming corpus paths. The first captured run on the freshly converted tree is the honest RED observation (any surfaced failures — stale `importer_defaults` option keys, converter-partial setget syntax, non-portable resource forms per the discovery record — are resolved in this item per the edge-case dispositions, each resolution recorded in the mapping table or the residue scan, never suppressed); the resolving re-run is the GREEN evidence. The import's generated script `.uid` sidecars and updated `.import` files commit with the item.
- **RED**: the first captured import run on the post-conversion tree — its log (failures or clean) recorded at `.issues/11/evidence/import-red.txt`; if failures exist, they are the RED; if the first run is already clean, the recorded run is the baseline and the item's GREEN evidence is a confirming second capture (the zero-fail bar is state-decidable from the recorded log).
- **GREEN**: the final captured run's log shows exit 0 and zero corpus-path `ERROR`/`FAIL` entries; the reconciliation steps that produced it are recorded.
- **Tier marks**: no test files authored; instrument class = recorded dispatch evidence.
- **Instrument**: the captured log's parsed bar (exit code + entry scan), stated in the evidence set.

**Item 10 — autoload registration + probe (SC-7).**
- **Deliverable**: the R-6 registration and its behavioral verification, owned together at the SC's own item: the `[autoload]` block lands the four game entries in the source's declaration order (after the template + MCP layer: `MCPRuntimeProbe`, `AppConfig`, `SceneLoader`, `ProjectMusicController`, `ProjectUISoundController`, then `dieTracker`, `consts`, `numberAudio`, `PackedScenes`), and `mukunum-akisuwok-mayuk/test/AutoloadRegistrationProbe.gd` — a gdUnit4 suite test (`extends GdUnitTestSuite`) asserting the scene-tree root carries the nine project autoloads in that order and the boot reaches the template entry scene. The captured engine output records at `.issues/11/evidence/probe-run.txt`. Report directories are NOT committed: the harness manages its own report history and prunes older `report_N` directories after every run (gdUnit4 `GdUnitTestSessionRunner.cleanup_report_history()`, observed live 2026-12-03 pruning the tracked `reports/report_1` during the cycle's baseline suite run) — the repo's reports-tracking precedent collides with the harness's own lifecycle, so the report dir stays a transient run artifact; before each item commit, any report-dir content the harness pruned is `git restore`d so no report churn enters the cycle's commits.
- **RED**: two assertions fail against this item's daisy-chain precondition (the post-Item-9 state, where no earlier item touches `[autoload]`): the runner's `--autoloads` structural mode FAILs (the block lacks the four game entries), and the probe test file does not exist.
- **GREEN**: the block edit landed (`--autoloads` mode passes — the nine-name order asserted at the file level); the probe authored and green: `bash scripts/run-tests.sh` exits 0 with the probe asserting the nine-name order at runtime, and the captured engine output's script-error scan (`SCRIPT ERROR`/`Parse Error`) returns zero.
- **Tier marks**: the probe test marks `smoke` in its file header at creation (critical-path boot + registration, seconds-scale, rides the default suite); the `--autoloads` mode is a fact-check instrument of the committed runner (runner docstring marks `Tier: regression`).
- **Instrument**: `python3 scripts/check_p1_spine.py --autoloads` exit 0; `bash scripts/run-tests.sh` exit 0 with the report's assertions and the captured-output error scan recorded at evidence.

**Item 11 — derived-view re-derivation + checker generalization (SC-8).**
- **Deliverable**: the extraction pass the record's contracts mandate: `scripts/check_migration_doc.py`'s SC-2 P0 clause generalized to marker↔state consistency (selected↔open, delivered↔closed — the delivery-static `store #24 open` hard-code replaced; the P0-under-#24 ticket-reference check stays); `docs/migration/roadmap.md` progress table re-derived (P0 `delivered`/#24, P1 `selected`/#11, dates 2026-12-03) and its phase-graph P1 ticket cell set to `#11`; root `ROADMAP.md` re-extracted (Delivered rows for the merged #4/#9/#3/#24; #18's row to its live `open (spec-validated)` state; #11's row re-titled per the filing; the conversion staging line narrowed to P2–P5; the narrative sentence updated to the delivered ladder).
- **RED**: the checker's recorded trunk failure, re-run live: `python3 scripts/check_migration_doc.py` exits 1 at SC-2 (`store #24 exists and is open` against the closed record) — the failure is reproducible against the current tree and recorded at `.issues/11/evidence/checker-red.txt`.
- **GREEN**: `python3 scripts/check_migration_doc.py` exits 0 across all modes after the generalization + the doc re-derivations.
- **Tier marks**: no test files authored; instrument class = fact check (the repo's existing committed checker, Tier: regression by its own docstring).
- **Instrument**: `python3 scripts/check_migration_doc.py` exit 0 (all modes).

**Item 12 — consolidated verification sweep + PR preparation.**
- **Deliverable**: the full SC instrument set re-run as one recorded sweep at `.issues/11/evidence/` (every mode of the runner exit 0; the checker green; the suite green), and the PR opened from `feature/11-p1-ingest-and-conversion-spine` → `main` per the PR contract: one squashed commit, the body carrying the spec/plan summary, the Provenance section (branch, base tip `88cd77d`, issue #11 — the trunk tip verified at branch creation), and the executed-instrument evidence. The PR is the cycle's boundary — it is filed, never merged (human gate).
- **RED**: the evidence set is not yet a single recorded green sweep (decidable: the sweep file absent).
- **GREEN**: the sweep recorded; the PR filed.
- **Tier marks**: no test files authored; instrument class = recorded dispatch evidence (the sweep) + the PR contract.
- **Instrument**: the sweep's exit codes + the PR's existence with its body's evidence section.

## 4. Dependency order

1. Item 1 first: every later item's instrument runs through the committed runner; the baselines protect the sibling before any landing action.
2. Item 2 next: the landing creates the corpus surface every later item reads; its RED is Item 1's recorded census FAIL.
3. Item 3 before Item 4: the discovery run's recorded facts gate the landing conversion choices (spec decision 3 — the loadability answers and the converter's mapping behavior record before the landing tree is committed to conversion); Item 3 has no dependency on Item 2's state beyond ordering convenience — sequencing them linearly keeps the record readable.
4. Item 4 after Items 2+3: the landing conversion needs the landed corpus and the recorded discovery.
5. Items 5–6 next, in that order: both merge into the same `project.godot`; settings rows land first, then the input section; both consume the scratch-converted output (Item 3) and precede any import verification — the input-serialization compare needs no import state.
6. Item 7 next: the format scan needs the converted corpus (Item 4) and precedes the import pass so the zero-fail log covers the final file state.
7. Item 8 after Item 4: the residue scan reads the converted corpus; independent of Items 5–7 but sequenced before the import pass's reconciliation outputs are final.
8. Item 9 after Items 4–7: the import bar is the last content gate — its zero-fail log must cover the final converted, merged, format-upgraded corpus.
9. Item 10 after Item 9 — the normal daisy-chain: its precondition is the post-Item-9 tree, where `[autoload]` still lacks the four game entries (no earlier item touches the block — Item 5 deliberately owns only the settings surfaces), so both of its RED assertions fail honestly (the structural `--autoloads` check and the absent probe); its GREEN lands the registration and runs the probe against an imported, error-free corpus.
10. Item 11 after Item 10: the extraction pass runs once the implementation's own surfaces are final (the marker table's `P1 selected` state and the checker's green run both read the finished tree); the checker run also closes the store↔doc consistency the PR asserts.
11. Item 12 last: the consolidation sweep re-runs every instrument against the finished tree, then the PR preparation consumes the evidence set. No cycles: every item's RED is observable against the state its predecessors created, and no item's GREEN depends on a later item.

## 5. Traceability

| Item | Success criteria |
|---|---|
| 1 | SC-1 (instrument + baselines) |
| 2 | SC-1 |
| 3 | SC-5 (discovery run) |
| 4 | SC-5 (conversion run) |
| 5 | SC-3 (settings mapping) |
| 6 | SC-4 |
| 7 | SC-9 |
| 8 | SC-6 |
| 9 | SC-2 |
| 10 | SC-7 |
| 11 | SC-8 |
| 12 | SC-1…SC-9 (consolidated sweep) |

## 6. Verification summary

- **Fact-check instruments** (committed runner `scripts/check_p1_spine.py`, `Tier: regression` marked in its docstring): Items 1, 2, 5, 6, 7, 8, and 10's `--autoloads` mode — cycle-time and PR-check re-runs.
- **Recorded dispatch evidence**: Items 3, 4, 9 (converter/import runs under the vendored binary) and Item 12's sweep — captured command outputs at `.issues/11/evidence/`.
- **Authored test**: exactly one — Item 10's gdUnit registration probe, `smoke` tier at creation, rides the default suite (default gate stays seconds-scale; no heavy-tier tests authored).
- **Committed checker**: `scripts/check_migration_doc.py` (existing, `Tier: regression` by its own docstring) — Item 11's instrument.
- **Cycle time**: every item's instrument runs at its execution; the consolidated sweep (Item 12) re-runs all modes suite+checker at PR-check time.

## 7. Status boundary

The plan body carries no STATUS fields, completion markers, or progress indicators — implementation state lives in the pipeline; measured loop history goes to `.issues/11/audit/validation.yaml`.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
