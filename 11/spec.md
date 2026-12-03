# [SPEC] Godot 3.x→4.7+ conversion — P1: ingest + conversion spine

## 1. Intent and Executive Summary

**Problem Statement.** The 3.x→4.7+ conversion is staged (migration roadmap `docs/migration/roadmap.md`, delivered PR #25), and the developer selected point **P1 — ingest + conversion spine** (2026-12-03). No spec owns that point: the #11 record (this document's prior form) still described the entire port — corpus conversion, core loop, harness driver — which the roadmap's phase graph superseded (P1 ingest/conversion spine; P2 level spine; P3 gameplay; P4 presentation; P5 parity regression). The port's conversion spine — landing the 3.x corpus into the baseline project, running the official converter, migrating `project.godot` (settings, input map), regenerating imports, and registering the game autoloads — has no spec'ed scope against the live tree.

**Root Cause / Motivation.** The rolling workflow contract (#24's design of record) files each point's spec only at selection, against the codebase as it then stands ("No phase spec is written before its point is selected"). P1's selection is this revision's trigger, and the mechanic for making it the point's ticket is fixed by the same record: the #11 record revises into P1's ticket (the developer's split-order precedent from #4 — the original becomes the first needed spec in the sequence). The revision is overdue the moment selection happens.

**Approach Chosen.** Per the roadmap's P1 lines: land the 3.x source corpus (sibling repo `NumbersMaze.godot`, read-only input) into `mukunum-akisuwok-mayuk/` under #18's standing naming contract, preserving the corpus's internal layout so `res://` references resolve; run the official CLI converter (`--validate-conversion-3to4` dry-run, then `--convert-3to4`) under the vendored 4.7-stable binary — on a scratch copy as the discovery run ("learn what 4.7 actually loads"), recording its results; migrate `project.godot` (converter-auto-renamed rows plus the manual mapping the converter provably skips); migrate the input map (converter-migrated serialization with the source's declared deadzone values carried); regenerate imports (`--headless --import`, zero-fail); let the 3.x scene formats load under the 4.7 compat shim and upgrade on re-save; register the four game autoloads beside the template layer with the registration probe in the exit evidence. A residue scan over the converted corpus records what the converter provably skipped — the rename-fix checklist P2–P4's specs cite. The record's derived-view surfaces (migration-roadmap progress markers, root `ROADMAP.md` extraction) re-derive in the same implementation cycle.

**Alternatives Considered & Why Discarded.**
- *File a new P1 ticket and close #11 as superseded* — discarded: the roadmap fixes the revision mechanic ("the #11 record revises into this point's ticket at selection", #24 Key Design Decision 2); closing #11 unimplemented would record a closed-but-never-delivered port ticket, and #18's amendments bind five live path-contract records to #11's live surface. One record, revised in place, reads standalone.
- *Pre-file P2–P5 specs alongside P1* — discarded: the same #24 record discarded exactly this ("specs are created at point selection so each spec's documentation sources cite the tree that exists then" — the converter's true residue and the TileMapLayer collision answer are unknowable until earlier phases run). Also this spec's own workflow contract: one point = one spec.
- *Hand-map the corpus conversion without the official converter* — discarded: the roadmap names the official converter as the spine ("run the official CLI converter"); a bespoke rename pass would diverge from the tool the engine vendors and forfeit the validated-conversion evidence P1's exit demands.
- *Run the converter directly on the landing tree with no scratch copy* — discarded: the discovery run exists to learn what 4.7 loads before the landing tree's state is committed to conversion choices (the research card's TileMap/TileSet loadability gap is answered there); the scratch copy isolates that experiment.

**Key Design Decisions.**
1. **Revision-in-place, whole-artifact.** This record's title, scope, requirements, and criteria restated from the full-port spec to the P1 slice; the port's remaining scope is owned by the roadmap's phase graph and named by reference, never restated (self-containment; validation record round 2 records the `whole-artifact` verdict). Trade-off: one record to re-read at P2–P4, bought for a single truthful surface.
2. **Landing inventory = the game-content corpus.** The source tree's game-content directories (census in §7) land under `mukunum-akisuwok-mayuk/` preserving internal layout; publish/export scaffolding and build intermediates (android/, html5/, gradle/, docs/ itch runbooks, export presets, itch config) do not land — #11's standing exclusions, unchanged. Trade-off: the corpus's own directory shape rides into the landing project, which keeps every internal relative `res://` reference valid without reshaping.
3. **Discovery before commitment.** The converter's dry-run and discovery run happen on a scratch copy first and their results are recorded before the landing conversion proceeds — the recorded residue is what P2–P4 plan their fixes against. Trade-off: one extra tree on disk, bought for a recorded, evidence-backed conversion rather than an in-place accident.
4. **The registration probe rides the delivered gdUnit surface (#3).** A suite test asserting the project's autoload registrations in declaration order runs through `scripts/run-tests.sh`'s documented headless path — not a bespoke probe script. Trade-off: probe authoring within the existing harness surface, bought for an instrument others can re-run.
5. **Entry point stays the template's during P1.** `run/main_scene` remains the maaacks `main_menu` (template ownership map, P1 "registration" column); the game's `Main.tscn` lands and loads but is not the entry — the P4 wiring owns that flip. Trade-off: P1's probe proves registration + boot cleanliness without coupling P1 to the template-wiring work P4 owns.
6. **Derived-view re-derivation rides this cycle's implementation, not the record.** The marker-table and `ROADMAP.md` extraction (`R-8`) executes with P1's implementation (same authorized scope, one branch); the recorded observed-failure drifts (stale closure rows, the derivation checker's delivery-static P0 clause) are repaired there on the same pass.

**User Intent / Original Prompt.** (verbatim, dated)
- "setup specs for: P1 — ingest + conversion spine" (2026-12-03 — the point selection and this spec stage's order)
- "so maybe we do 'migration roadmaps', then select each point on the roadmap to create the issues for, implement the issues, then select the next point on the roadmap for follow up specs. this way the specs are always spec'ed against the live codebase as we go along." (2026-12-02 — the rolling workflow contract)
- "the migration needs to be handled in spec'ed phases so that the agent isn't trying to do everything all in one session" (2026-12-02)
- "split the ticket out into proper specs, revising the original to be the first needed spec in the sequence" (2026-12-01 — the split-order precedent this revision applies)
- "add spec to upgrade code for godot 4.7+" (2026-11-30 — the port's origin, whose spine P1 carries)

## 2. Not Included

- The level spine's TileSet rebuild and `TileMapLayer` migration — roadmap P2 (files at its selection; P1's residue scan feeds its checklist).
- Gameplay/physics porting (dice, enemies, player movement off `MODE_CHARACTER`, challenges, `body is` checks) — roadmap P3; P1 lands the code unported where the converter leaves it, and records what must change.
- Presentation/template wiring (HUD/menus/fonts as `FontFile`, music/UI-sound controllers, save slots, `Main.tscn` entry wiring) — roadmap P4.
- Harness port of the scratch-harness pattern onto gdUnit, parity regression, trap-table sweep, template-path launch probe — roadmap P5. P1's registration probe is a registration assertion, not the loop driver.
- Mohegan language-content replacement — founding record #1's gates (R-5 entry-canon, R-7 consultation register, R-8 tribal-property gate) stage it as a later spec, unchanged from the port's original exclusion.
- Export presets (android/html5/tv — the 3.x source carries `export_presets*.cfg`) and itch publishing — desktop runtime only; their scaffolding stays out of the landing inventory.
- Any modification of the source repo `NumbersMaze.godot` — read-only dependency; its files are inputs, never edits.
- Multiplayer/co-op work — no reviewed requirement calls for it (inherited exclusion).

## 3. Requirements

- **R-1.** The 3.x source corpus SHALL land into `mukunum-akisuwok-mayuk/` under #18's standing naming contract: the game-content directories and root game files of the census in §7 copied with their internal layout preserved (so existing relative `res://` references resolve), the publish/export scaffolding and build intermediates excluded per §2, and the source repo left byte-unchanged.
- **R-2.** The official CLI converter SHALL run under the vendored 4.7-stable binary: `--validate-conversion-3to4` as the dry-run check, then `--convert-3to4`; on a scratch copy of the landed corpus as the recorded discovery run, and on the landing project as the conversion run. Both runs' outputs SHALL be recorded as this ticket's evidence.
- **R-3.** The landing project's `project.godot` SHALL carry the migrated game configuration: `config_version=5` (the baseline's, standing); the source's settings rows migrated per a recorded mapping table — converter-auto-renamed rows applied where the source declared them (window sizes, `vsync_mode`, environment defaults, bus layout), the manual mappings hand-applied (stretch value `"2d"` → `canvas_items`; fullscreen bool → the `display/window/size/mode` enum; pixel-snap keys → the `rendering/2d/snap/*` keys; `vsync_via_compositor` and the GLES2-fallback key dropped, never carried), and the importer-defaults section reconciled so no 3.x-only option key survives the zero-fail import. The mapping table SHALL be recorded as this ticket's evidence.
- **R-4.** The input map SHALL migrate via the converter's serialization map: the source's 24 declared actions (13 `ui_*` rows with empty event arrays, 11 game actions) present by name, no 3.x-only event property token (e.g. `scancode`) remaining, and the source's declared event bindings and deadzone values (0.5 throughout) carried — no silent substitution by 4.x defaults.
- **R-5.** Imports SHALL regenerate under the vendored binary: `--headless --import` completes with zero failures and no error entries on corpus files in the captured log; 3.x `format=2` scenes load under the 4.7 compat shim and the converted corpus re-saves at the upgraded format.
- **R-6.** The four game autoloads (`dieTracker`, `consts`, `numberAudio`, `PackedScenes`) SHALL register in `mukunum-akisuwok-mayuk/project.godot` beside the template layer, preserving the source's declaration order among the four; the project boots headlessly with all registrations clean of script errors; `run/main_scene` stays the template's `main_menu`.
- **R-7.** The modernization mandate SHALL hold on P1's own surfaces: no deprecated 4.x surface enters the corpus through P1's conversion steps — the settings/input/import/scene-format/registration surfaces carry current 4.x keys, values, and classes — and the corpus's remaining 3.x surface that later phases own (TileMap usage, node-level collision layer/mask, shape `extents`, `angle_to_point`, `apply_impulse` argument order, `MODE_CHARACTER`, `to_json`/`parse_json`, setget syntax, DynamicFont/Theme resources) SHALL be enumerated in the recorded residue scan, never silently left.
- **R-8.** At the close of this ticket's implementation cycle, the record's derived-view surfaces SHALL match the store: the migration roadmap's progress markers (`P0 delivered` under #24, `P1 selected` under #11 — marker states consistent with ticket states), the phase graph's P1 ticket cell, and root `ROADMAP.md`'s extracted rows (including the drifted closure rows discovered 2026-12-03), with the derivation checker green.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The game-content corpus is landed: every census directory of §7 exists under `mukunum-akisuwok-mayuk/` and per-directory file-class counts equal the source census (recorded this filing, exclusions per §2); the source repo's tracked content is untouched | structural | scripted census compare: per-directory `.gd`/`.tscn`/`.tres` counts and content-asset counts, source-census file vs. landing tree; `git -C ../NumbersMaze.godot status --porcelain` output equals a baseline captured at this filing (pre-existing untracked residue only — `.issues/`, `.opencode/` — no added, modified, or deleted tracked paths) |
| SC-2 | The landing project imports with zero failures under the vendored binary | behavioral | run `.godotengine/Godot_v4.7-stable_linux.x86_64 --headless --import --path mukunum-akisuwok-mayuk` with output captured; exit 0 and no `ERROR`/`FAIL` entries naming corpus paths in the captured log |
| SC-3 | The migrated `project.godot` carries the recorded settings mappings: converter-auto rows present where the source declared them; the manual mappings applied (`canvas_items` stretch value, mode-enum value per the recorded table, `rendering/2d/snap/*` keys); the dropped keys absent; no migrated row on a 3.x-only key | structural | scripted parse of `mukunum-akisuwok-mayuk/project.godot` against the recorded mapping table (evidence file): each mapped row's key+value checked; `grep` for `vsync_via_compositor`, `fallback_to_gles2`, value `"2d"` under stretch — zero |
| SC-4 | The migrated input map equals the source's declared set: all 24 action names, no `scancode` token, per-action event bindings and deadzone values equal the source's (0.5 throughout) under the 3.x→4.x serialization mapping | structural | scripted compare of the `[input]` section: source `project.godot` vs. migrated `mukunum-akisuwok-mayuk/project.godot` — action-name set; serialization-token scan; the recorded 3.x→4.x event-serialization mapping applied to the source side, then per-action event-set equality (event types, joypad button/axis identifiers, key codes under the recorded mapping), order-insensitive within an action's event array; per-action deadzone value compare |
| SC-5 | The converter ran: the validate dry-run and both conversion runs executed under the vendored binary, with outputs recorded | behavioral | evidence files at the ticket's store record (`evidence/`) carry the `--validate-conversion-3to4` listing and the `--convert-3to4` run outputs (discovery + landing runs); scripted presence + command-flag check |
| SC-6 | The residue scan is recorded and enumerates the later-phase-owned classes it found: TileMap usage, node-level collision layer/mask, shape `extents`, `angle_to_point`, 2-arg `apply_impulse`, `MODE_CHARACTER`, `to_json`/`parse_json`, setget residue, DynamicFont/Theme resources (including the 12k-line menu theme) | structural | scripted check on the recorded scan report (evidence file): each enumerated class present with its finding count (or a stated zero), and the report names itself as the P2–P4 name-fix checklist |
| SC-7 | The autoload registration probe passes: the project boots headlessly with all nine project autoloads (`MCPRuntimeProbe`, the four template autoloads, the four game autoloads) present at the scene-tree root in declaration order, and the boot reaches the template entry scene without script errors | behavioral | run `scripts/run-tests.sh` with engine output captured: the registration-probe suite test asserts root children carrying the nine autoload names in the project's declaration order (template + MCP layer first, then `dieTracker`, `consts`, `numberAudio`, `PackedScenes`); a scripted scan of the captured engine output for `SCRIPT ERROR`/`Parse Error` lines returns zero |
| SC-8 | The derived views match the store: migration-roadmap progress markers and P1 ticket cell consistent (`P0 delivered`/#24, `P1 selected`/#11), root `ROADMAP.md` rows extracted (title-derived work lines; delivered rows for the merged #4/#9/#3/#24; open rows carrying their live label states, #18 and #11 included) and the derivation checker green | structural | scripted marker/table parse against `.issues/*/issue.yaml` states + `python3 scripts/check_migration_doc.py` exits 0 across all modes |
| SC-9 | The converted corpus carries no 3.x scene-format headers: every `.tscn`/`.tres` under the landing tree's corpus declares a current scene/resource format (3 or 4, the 4.7 compat shim forms), none left at 3.x's `format=2` | structural | scripted header scan over the landing tree's corpus `.tscn`/`.tres` files: parse each file's header line; zero occurrences of `format=2` |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #24 (migration roadmap, delivered) | design of record: the P1 lines, the rolling contract, the #11-revision mechanic, trap row 8, ownership map, mandate | satisfied (closed, PR #25 merged 2026-12-03) |
| #4 (project baseline, delivered) | the landing project — `mukunum-akisuwok-mayuk/` skeleton + maaacks template autoload layer the corpus lands and registers into | satisfied (closed, PR #20 merged 2026-12-03; `project.godot` read live 2026-12-03) |
| #3 (gdUnit harness, delivered) | the test surface carrying the P1 registration probe (`scripts/run-tests.sh` headless path) | satisfied (closed, PR #22 merged 2026-12-03) |
| #8 (binary + CLI provisioning, delivered) | the vendored 4.7-stable binary every probe and converter run executes under | satisfied (`.godotengine/Godot_v4.7-stable_linux.x86_64` present, verified live 2026-12-03) |
| #9 (launcher + godot_mcp, delivered) | the `MCPRuntimeProbe` autoload the registration order asserts | satisfied (closed, PR #21 merged 2026-12-03) |
| #18 (game-folder naming default, open) | the standing `mukunum-akisuwok-mayuk/` name the landing locations inherit | satisfied (name live on the landing tree; deliverable merged as PR #19 2026-12-02 — ticket state open pending its post-merge closure, extracted as-is by SC-8) |
| #23 ([BITROT] TileMap deprecation) | the witnessed deprecation the modernization mandate resolves; P2 owns the `TileMapLayer` migration — P1's record scan feeds its checklist | satisfied as evidence (open ticket; closes per its promotion path through the spec'd migration) |
| #12 (root ROADMAP derivation rule, delivered) | the extraction rule SC-8's `ROADMAP.md` rows derive under | satisfied (closed) |
| Source repo `NumbersMaze.godot` (read-only sibling) | the 3.x corpus being ingested — 38 `.gd`, 29 `.tscn`, 14 `.tres` game files + content assets | satisfied (read live 2026-12-03) |
| `.issues/research-cards/godot-3to4-migration-20261202.yaml` | the conversion-facts dossier: converter behavior and proven skips, manual settings map, import/scene-format facts, input-serialization facts | satisfied (store-synced 2026-12-02; re-read live 2026-12-03) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-2 |
| R-2 | SC-5 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-2, SC-9 |
| R-6 | SC-7 |
| R-7 | SC-3, SC-4, SC-6 |
| R-8 | SC-8 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Migration roadmap | P1 scope/seams/exit lines; the selection mechanic; trap row 8; ownership map (entry P1, autoloads P1); modernization mandate; progress-marker contract | `docs/migration/roadmap.md` | read live 2026-12-03 |
| Migration research card | converter CLI behavior (`--validate-conversion-3to4`/`--convert-3to4`, what it provably skips), manual settings map, input-serialization facts, import/scene-format facts, TileMap/TileSet loadability gap | `.issues/research-cards/godot-3to4-migration-20261202.yaml` | store-synced 2026-12-02; read live 2026-12-03 |
| #24 spec (delivered) | the rolling workflow contract; the #11-revises-into-P1 mechanic; "one point = one spec" session sizing | `.issues/24/spec.md` | read live 2026-12-03 |
| #11 spec, prior form | the revision's source content: original port requirements/exclusions and their redistribution | `.issues/11/spec.md` (round-1 form, in the issues-data store branch's history) | read live 2026-12-03 |
| #18 spec (open) | the naming contract the landing locations inherit | `.issues/18/spec.md` | read live 2026-12-03 |
| Source project configuration | `config_version=4`; the four game autoloads in declaration order; 24 declared input actions (deadzone 0.5); settings rows incl. the trap-row-8 manual set; stretch `"2d"`; fullscreen bool; pixel-snap keys; GLES2 fallback; default gravity 200 | `~/git/NumbersMaze.godot/project.godot` | read live 2026-12-03 |
| Source corpus census | game-content inventory: 38 `.gd` (root 1, audio 2, enemies 2, levels 1, main 3, misc 1, nodes 8, player 2, scripts 11, ui 7), 29 game `.tscn` (incl. `levels/Tiles1.tscn`, `main/Main.tscn`, `misc/TestScene.tscn`), 14 `.tres`, asset files (996 png, 195 ogg, 31 svg, 2 ttf, 2 wav), root `default_bus_layout.tres`/`default_env.tres`/`icon.png` | `~/git/NumbersMaze.godot` (exclusions: android/, html5/, gradle/, docs/, tmp/, .import metadata) | census executed live 2026-12-03 |
| Source README | the 3.x engine constraint ("never a Godot 4.x editor"), core-loop description, scratch-harness invocation | `~/git/NumbersMaze.godot/README.md` | read live 2026-12-03 |
| Landing project configuration | `config_version=5`, features 4.7; five-entry autoload block (`MCPRuntimeProbe`, AppConfig, SceneLoader, ProjectMusicController, ProjectUISoundController — the four game autoloads of R-6 land to make nine); enabled plugins (godot_mcp, maaacks, gdUnit4); `run/main_scene` = template `main_menu` | `mukunum-akisuwok-mayuk/project.godot` | read live 2026-12-03 |
| #4 spec (delivered) | baseline verification shape (headless import probe, autoload/plugin greps, menu launch) the landing inherits | `.issues/4/spec.md` | read live 2026-12-03 |
| #3 spec (delivered) | harness surface: runtest path, report convention, zero-exit contract | `.issues/3/spec.md` | read live 2026-12-03 |
| Repo runner scripts | the documented headless execution surfaces: import pass + runtest invocation + vendored binary path | `scripts/run-tests.sh`, `launch.sh` | read live 2026-12-03 |
| [BITROT] #23 | the TileMap deprecation record; P2's promotion path | `.issues/23/issue.yaml` | read live 2026-12-03 |
| Store ticket states | the closure facts SC-8's extraction re-derives (#3/#4/#8/#9/#24 closed; #11/#5/#14/#15/#18/#23 open per `issue.yaml`) | `.issues/*/issue.yaml` | read live 2026-12-03 |

## 8. Cost Frame

- SC-1/SC-2: one census compare + one headless import run — minutes each; skipping the census compare leaves the landing claim to zero-fail imports, which an empty project also satisfies; skipping the import run leaves a landed corpus whose loadability — the whole point of the spine — is unevidenced.
- SC-3/SC-4: two scripted compares against recorded tables — minutes; skipping them lets the silent-default and dropped-key traps (trap row 8) ship in `project.godot` where every later phase inherits them blind.
- SC-5/SC-6: recorded converter runs + a scripted scan — the discovery run is the ticket's memory; skipping recording leaves P2–P4 to re-derive the residue from scratch, the exact re-derivation the roadmap's workflow contract exists to prevent.
- SC-7: one suite run — minutes; skipping it defers the template/game autoload interaction to P4, where the roadmap warns it must already be known.
- SC-8: one checker run + one extraction pass — minutes; skipping it repeats the derivation rot already witnessed on trunk (stale closure rows; the checker's delivery-static P0 clause failing against a closed #24).
- SC-9: one scripted header scan — minutes; skipping it takes loading-for-upgraded (the compat shim loads 3.x headers forever) as evidence the format upgrade happened — P2's TileSet work would then design against unconverted resource serialization.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The converter's setget conversion is partial (serialized setters/getters survive unmigrated) | the residue scan flags the surviving setget syntax; the owning phase (P3/P4) converts it — P1 never suppresses or hand-repairs silently without recording | R-7 + SC-6 |
| `importer_defaults` carries 3.x option keys 4.x importers name differently | the first import run surfaces the mismatch; the keys reconcile against the current importer's options; the zero-fail bar decides — no option key survives merely because its section loaded | R-3 + SC-2 |
| A 3.x TileMap/TileSet resource's loadability under 4.7 is unknown (docs gap) | the scratch-copy discovery run answers what loads and what the converter leaves; the answer is recorded for P2 before its TileSet rebuild designs against it | R-2 + SC-5 |
| The converted corpus carries assets the converter renames inside scene text (node properties, fonts) | the converter's rename map applies; anything it provably skips lands in the residue scan — never a silent partial rename | R-2, R-7 + SC-6 |
| Template autoloads and game autoloads interact at registration order (e.g. an AppConfig-consumer initializing before its template dependency) | the registration probe boots the real project headlessly and fails on script errors or order violations — the interaction surfaces at P1, per the roadmap's own invariant | R-6 + SC-7 |
| A game autoload script errors only at main-menu boot (template scene, not a game scene) | the probe boots the template entry scene (P1's `run/main_scene`), so registration-time execution of the four game autoload scripts is exercised — an error there is P1's defect to record and fix | R-6 + SC-7 |
| The input map's migrated serialization re-numbers or re-orders event bindings | the SC-4 compare is by action: the recorded 3.x→4.x serialization mapping applied to the source side, then per-action event-set equality and deadzone values — order within an action's event array is not game behavior; a substituted or re-numbered event is | R-4 + SC-4 |
| The source repo carries pre-existing untracked residue (observed live 2026-12-03: `?.issues/`, `?.opencode/` — untracked, predating this spec) | the SC-1 instrument compares against a baseline captured at this filing: equal post-landing output proves nothing was touched; the residue itself is outside this spec's scope and is never cleaned from the source repo | R-1 + SC-1 |
| The checker's P0 clause refuses a closed deliverable state (observed on trunk 2026-12-03 post-#25) | the implementation cycle generalizes the clause to marker↔state consistency (selected↔open, delivered↔closed) before running SC-8 — the drift repair the extraction contract prescribes | R-8 + SC-8 |

## 10. Completion gate

Every success criterion (SC-1 … SC-9) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
