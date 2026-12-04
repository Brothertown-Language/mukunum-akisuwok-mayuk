# [SPEC] Godot 3.x→4.7+ conversion — P4: presentation + template wiring

## 1. Intent and Executive Summary

**Problem Statement.** The conversion's presentation layer still wires the game's UI the 3.x way, and the template framework the corpus registers sits unused by the game's flow. Grounded live 2026-12-03/04: `run/main_scene` points at the template entry (`res://scenes/menus/main_menu/main_menu.tscn`), but the game's `main/Main.tscn` never becomes a legitimately loaded game scene behind it — `main/Main.gd` reaches menus through its own `show_ui`/fader path (`FadeOutIn` instantiate → `transition_mid` → `ui.add_child`), bypassing the registered `SceneLoader` autoload entirely; the music/ui-sound relationship is purely game-side (`main/Music.gd` sets `channel.bus="Music"`; no `ProjectMusicController`/`ProjectUISoundController` API reads exist in the game surface); the menu family (`ui/menus/*`, `BaseMenu.tscn`) rides the 11k-line editor-icon theme (`themes/menu-theme.tres`, carrying the residue scan's 3.x Theme header and the `EditorIcons/icons/DynamicFontData` rows — not portable content); the OptionsMenu audio sliders don't bind the template's audio controls and `GameSettingsClass` loads but never rides the menu surface; `ui/hud/PlayerHud.tscn` rides the same editor-icon theme; and `main/Main.gd:38` carries the witnessed `await get_tree().idle_frame` on the removed 4.x `SceneTree` member (probed live 2026-12-03: `idle_frame=false`, `process_frame=true` — dormant until Main's close/back path runs, but live-fatal the moment it does).

**Root Cause / Motivation.** The migration roadmap's P4 line stages "presentation + template wiring" as the phase the template path wires: P1 registered the template autoloads (AppConfig, SceneLoader, ProjectMusicController, ProjectUISoundController) and the registration probe catches ordering early; P2/P3 kept behavior template-neutral deliberately. The roadmap's ownership map assigns every P4 surface: entry point (game's `Main.tscn` as the loaded scene behind `main_menu`'s play), scene transitions (SceneLoader for menu↔game, FadeOutIn in-game only), menus (3.x family rebuilt on the template framework or retired to equivalents), music (controller owns the bus relationship, game owns the per-level list), settings persistence (AppConfig conventions + GameSettingsClass bindings), theming (template theme + game `FontFile` fonts; editor-icon theme not ported), audio buses. It is the next point now that P3 is delivered (PR #32 merged 2026-12-03/04). P4's wired path is P5's launch-probe material.

**Approach Chosen.** Template-framework adaptation, verified in-engine headless through the project's full autoload set (the template's four + the game's four, declaration order preserved): the game's `Main.tscn` becomes the loaded game scene behind the template entry's play path with SceneLoader flow; FadeOutIn shrinks to in-game transitions; the 3.x menu family rebuilds on the template menu framework (the corpus's `BaseMenu`/menu family vs the template's `menus/base-menu` framework — the family adapts onto the framework, keeping the corpus's signals/flow) or retires to equivalents where the template already ships the surface; OptionsMenu binds the template's audio sliders; the music list rides `ProjectMusicController`; the save-slot flow writes the game's GameSlot files with `GameSettingsClass` loading at play time; the editor-icon theme retires from menu/HUD surfaces in favor of the template theme + the delivered `FontFile` fonts; `Main.gd:38`'s await lands `process_frame`; the launch-probe evidence asserts menu → play session → back-to-menu headless.

**Alternatives Considered & Why Discarded.**
- *Keeping the game's `show_ui` fader path as the scene flow* — discarded: it bypasses the registered SceneLoader (the dead registration is exactly what the ownership map's P4 row re-points), and the template's loader owns the menu↔game ownership edge P5's launch probe exercises.
- *Retiring the menu family wholesale for template menus* — partially discarded: the family carries the corpus's game-specific signals (`play_game`, `main_menu`, `options`, `quit`) and the game's HUD/track integration; the family rebuilds onto the framework's base node/structure rather than being replaced, preserving the game's flow.
- *Porting/cleaning the 11k-line editor-icon theme* — discarded per the mandate: the editor icon content is not portable or worth porting; the roadmap states it plainly ("the 11k-line editor-icon theme is not ported") and the template theme + game fonts own theming.
- *Migrating fonts to FontFile now* — discarded as already done: the P1 converter landed `fonts/CherokeeHandone-*.tres` as `gd_resource type="FontFile"` (read live); the font work P4 owns is the theme-surface wiring (fonts ride the template theme), not format conversion.
- *Binding GameSettingsClass directly into AppConfig's saved format* — discarded: the ownership map keeps GameSlot files game-side at `user://` and AppConfig conventions template-side; the binding rides the menus/settings surface (R-6), not a saved-format re-platforming.

**Key Design Decisions.**
1. **The game's Main flow mounts behind the template entry via SceneLoader.** `run/main_scene` stays the template `main_menu`; the template entry's play path already routes through `SceneLoader.load_scene(get_game_scene_path())` (`addons/.../menus/main_menu/main_menu.gd:41,44`) — the P4 wiring value is the `game_scene_path` binding resolving to the game's `main/Main.tscn`. Trade-off: the loader's loading-screen path is template-owned — bought for the ownership map's entry-point row.
2. **FadeOutIn is in-game-only.** The pause select/close paths (Main's `event_select` → `btn_select`, World's pause flow, level transitions `load_level`) keep FadeOutIn; menu↔game edges route SceneLoader. Trade-off: two transition idioms side by side — bought for not rewriting the game's level-transition choreography P3 evidences.
3. **The menu family adapts onto the framework, signals preserved.** `BaseMenu.gd`'s signal contract (`play_game`/`options`/`quit`/…) stays; the framework's base node/layout/theme conventions carry the family. Trade-off: a bounded rewrite of menu scenes — bought for template theming ownership without losing game flow.
4. **Music: the list is game's, the bus relationship is the controller's.** `main/Music.gd`'s per-level `availableTracks` cycling feeds `ProjectMusicController`'s API; the game's Master/Music/Fx bus structure stays. Trade-off: some indirection — bought for the ownership map's music row and P5 probe compatibility.
5. **The HUD rides the harness boot of this cycle.** The launch probe boots the full wired path with `PlayerHud.tscn` present (its theme surface now the template theme + game fonts); the HUD's member forms migrate with the Control surfaces if 3.x-era member forms exist. Trade-off: HUD asserts inside the P4 probe rather than a dedicated suite — bought for the exit-evidence bar ("menus reach a play session; the loop runs with HUD clean").
6. **The derived-view re-derivation rides this cycle** (the #30 precedent): roadmap markers (`P3 delivered`/PR #32; `P4 selected`/#33), the phase graph's P4 ticket cell, root `ROADMAP.md` rows (the #30 delivered row with PR #32, the staging line narrowed to P5, this ticket's pending row) and derived state claims, checker green.

**User Intent / Original Prompt.** (verbatim, dated)
- "pr merged. file spec for next item on migration roadmap" (2026-12-04 — the P4 selection and this spec stage's order, the phase graph's next point after P3's delivery)
- "so maybe we do 'migration roadmaps', then select each point on the roadmap to create the issues for, implement the issues, then select the next point on the roadmap for follow up specs. this way the specs are always spec'ed against the live codebase as we go along." (2026-12-02 — the rolling workflow contract)
- "it should be a step in the plan to migrate from deprecated features to the newer ones like TileMapLayer" (2026-12-02 — the mandate's origin)
- "the migration needs to be handled in spec'ed phases so that the agent isn't trying to do everything all in one session" (2026-12-02)

## 2. Not Included

- The trap-table corridor sweep, the scratch-harness port (`misc/TestScene` onto the gdUnit surface), and the launch-parity gates closing the conversion — roadmap P5 (P3's loop-driver asserts are already recorded; P5 consumes P4's wired path).
- Mohegan language-content replacement (founding record #1's gates) — unchanged standing exclusions.
- Export presets and itch publishing — unchanged exclusions.
- Any modification of the source repo `NumbersMaze.godot` — read-only dependency.
- HUD cosmetic re-design beyond member-form migration and theme re-pointing — the HUD's content/interaction stays the corpus's.
- Template addon file changes beyond configuration wiring (bus/layout setting, entry scene path) — the template's own machinery is consumed, not edited, except where the ownership map assigns a wiring value.
- The GameSlot save-file format or game save logic (P3 delivered its write; only the menu-side selection flow binds here).

## 3. Requirements

- **R-1.** The game's `Main.tscn` SHALL be the loaded game scene behind the template's `main_menu` entry: `run/main_scene` stays the template entry and the entry's play path reaches the game's Main flow through `SceneLoader` (no game-side direct-path bypass for menu↔game transitions).
- **R-2.** `FadeOutIn` SHALL ride only in-game transitions behind the loader's edges (the level `load_level` flow, the pause/close paths); menu↔game edges route SceneLoader.
- **R-3.** The 3.x menu family (StartMenu/OptionsMenu/AboutMenu/SelectGameSlot/HowToPlay with BaseMenu) SHALL build on (or be replaced by) the template's menu framework with the corpus's signal contract preserved, and the flow SHALL reach a play session and return to menu headless.
- **R-4.** The 11k-line editor-icon `themes/menu-theme.tres` SHALL retire from the menu/HUD surfaces: BaseMenu/PlayerHud re-point onto the template theme conventions with the delivered game `FontFile` fonts; post-migration the corpus carries zero `DynamicFont`/`DynamicFontData`/3.x-Theme-header references on those surfaces.
- **R-5.** The game's per-level track cycling SHALL ride `ProjectMusicController`'s API (the recorded Master/Music/Fx bus relationship), and the game's sfx targets SHALL keep the game-side bus structure with the `ProjectUISoundController` relationship respected.
- **R-6.** The OptionsMenu audio sliders SHALL bind the template's audio controls writing through the AppConfig/GameSettingsClass surface, and the save-slot selection flow (SelectGameSlot/SlotButtonNode) SHALL wire the game's GameSlot files with `GameSettingsClass` settings loading at play time.
- **R-7.** The HUD (`PlayerHud`) SHALL carry no 3.x-era member forms and the wired loop (menu → play → level → HUD) SHALL run clean under the vendored binary with the P2/P3 level-flow claims untouched.
- **R-8.** The witnessed `main/Main.gd:38` `idle_frame` await SHALL land `process_frame`.
- **R-9.** At cycle close the derived views SHALL re-derive: `docs/migration/roadmap.md`'s markers (`P3 delivered`/PR #32, `P4 selected`/#33), the phase graph's P4 ticket cell, root `ROADMAP.md`'s rows (the #30 delivered row with PR #32, the staging line narrowed to P5, this ticket's pending row) and derived state claims, with the derivation checker green across all modes.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Template entry → play reaches the game's Main flow through SceneLoader; menus exit to menu and to the game session; headless in-engine (the roadmap's exit-evidence line) | behavioral | gdUnit launch-probe suite via `scripts/run-tests.sh`, exit 0 |
| SC-2 | Zero game-side bypass of SceneLoader for menu↔game transitions; FadeOutIn references confined to in-game sites (the R-2 surface set) | structural | migration-scan class (or grep instrument) over the game corpus, exit 0 |
| SC-3 | Menu family scenes/carriers carry no 3.x-only framework rows and sit on the template menu framework (or template equivalents); menus render headless | structural + behavioral | scan exit 0 + the launch probe's menu-render scenarios, exit 0 |
| SC-4 | Zero DynamicFont/DynamicFontData references and no editor-icon theme rows on the menu/HUD surfaces; fonts ride `FontFile` theme resources | structural | scan class exit 0 |
| SC-5 | Music cycling runs through ProjectMusicController's API on the recorded bus relationship; ui-sound targets stay game-side | behavioral | gdUnit music-cycling scenario, exit 0 |
| SC-6 | OptionsMenu slider writes land through the AppConfig/GameSettingsClass surface and survive a reload step | behavioral | gdUnit scenario, exit 0 |
| SC-7 | Save-slot selection writes the recorded GameSlot file content and the play session starts from the selected slot | behavioral | gdUnit scenario, exit 0 (`user://` JSON content asserted) |
| SC-8 | The HUD-attached wired loop completes clean under the vendored binary | behavioral | gdUnit scenario, exit 0 |
| SC-9 | Main's close/back path completes without the `idle_frame` member error | behavioral | gdUnit scenario, exit 0 |
| SC-10 | Derived views match the store, checker green across all modes + root ROADMAP prose claims clean | structural | `scripts/check_migration_doc.py --sc1 --sc2 --sc3 --prose` + scripted prose scan, exit 0 |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Migration roadmap (delivered, #24) | the P4 lines, the ownership map's P4 rows, the mandate, the template-neutral invariant | satisfied (closed, PR #25; read live 2026-12-04) |
| #4 (project baseline) | the template scaffold the wiring adapts (`addons/maaacks_game_template/`, scenes/menus, autoload registrations) | satisfied (closed, PR #20) |
| #3 (gdUnit harness) | the driver surface (the launch probe rides `scripts/run-tests.sh`) | satisfied (closed, PR #22) |
| #11/#27/#30 (P1/P2/P3, closed) | the delivered corpus + the template-neutral level flow this phase must keep untouched; the loop driver's HUD-attach mount point; the P1 registration probe's autoload order | satisfied (closed; PRs #26/#29/#32 merged; read live 2026-12-04) |
| #8/#9 (#engine tooling) | the gdmcp-primary route + launcher this cycle's in-engine evidence rides; the vendored binary | satisfied (closed; PRs #21/#23) |
| docs/godotengine-directory.md | the gdmcp-primary contract; AGENTS.md's authoring mandate (#31) | satisfied (on trunk; read live 2026-12-04) |
| `addons/maaacks_game_template/` (vendored template) | the framework the family adapts onto: SceneLoader API, AppConfig, menu framework, controllers | satisfied (in tree; read live 2026-12-04) |
| Source repo `NumbersMaze.godot` (read-only sibling) | the 3.x contrast (menu family, music, save-slot UI) | satisfied (read live 2026-12-04) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-2 |
| R-2 | SC-2 |
| R-3 | SC-3, SC-1 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-6, SC-7 |
| R-7 | SC-8 |
| R-8 | SC-9 |
| R-9 | SC-10 |

Every requirement traces to at least one SC; every SC traces to at least one requirement — no orphans in either direction.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Migration roadmap P4 lines + ownership map | project doc | `docs/migration/roadmap.md` §P4, §Template ownership map | read live 2026-12-04 |
| Template autoloads + SceneLoader API | vendored template code | `project.godot` autoload block (AppConfig/SceneLoader registered 2026-12-03), `addons/maaacks_game_template/base/nodes/autoloads/scene_loader/scene_loader.gd`; the template main menu's play path already routes `SceneLoader.load_scene(get_game_scene_path())` (`base/nodes/menus/main_menu/main_menu.gd:41,44`) | read live 2026-12-04 |
| The game's menu family + fader flow | game code | `main/Main.gd` (`show_ui`/`__show`, `event_select` at :38), `ui/menus/*` + `BaseMenu.tscn` | read live 2026-12-04 |
| The editor-icon theme + its residue | corpus content | `themes/menu-theme.tres` (line 1 3.x Theme header; `EditorIcons/icons/DynamicFontData` at :9208; 2 DynamicFont token rows — the residue scan's P4-attributed rows) | read live 2026-12-04 |
| Fonts already FontFile | corpus content | `fonts/CherokeeHandone-*.tres` (`gd_resource type="FontFile"`) | read live 2026-12-04 |
| GameSettings/GameSlot game-side | game code | `scripts/classes/GameSettingsClass.gd` (`user://global-settings.json`), `scripts/classes/GameSlot.gd` (`user://{slot}.json`), `ui/menus/SelectGameSlot.gd` | read live 2026-12-04 |
| The witnessed idle_frame finding | probed engine API | `main/Main.gd:38`; vendored 4.7 `SceneTree` signal set (idle_frame absent, process_frame present) | probed live 2026-12-03 (recorded in #30's validation record round 1) |
| Music/sfx bus structure | game code | `main/Music.gd` (`channel.bus="Music"`), audio buses per template bus-layout respect | read live 2026-12-04 |
| `run/main_scene` | project setting | `mukunum-akisuwok-mayuk/project.godot:15` (template main_menu entry) | read live 2026-12-04 |

## 8. Cost Frame

- **SC-1/SC-3/SC-5–SC-9** (behavioral probe): acting — one gdUnit probe suite (~seconds per scenario, the P2/P3 driver pattern); skipping — P5's launch probe has no wired path to exercise and the phase's exit-evidence line goes unevidenced.
- **SC-2/SC-4** (scan classes): acting — one scripted scan pass, seconds; skipping — the dead registration stays dead, the editor-icon theme keeps the menu/HUD surfaces unportable, and the conversion's completion bar (P5) inherits the debt.
- **SC-10** (derived views): acting — one checker pass; skipping — the record drifts from the store exactly on the transitions this cycle created.

## 9. Edge Cases

- **Condition**: the template's `change_scene_to_resource` runs against a scene path with no registered loading screen configured. **Expected behavior**: the loader's direct-change path completes the transition (the loader's own status API reports completion); no loading-screen dependency is added. **Resolution**: the launch probe asserts the play path's completion state, not the loading screen.
- **Condition**: the game's per-level track list contains a track the template controller's bus doesn't carry (a `user://` or `res://audio/music` path variation). **Expected behavior**: cycling continues through the controller with the recorded bus relationship; a missing file falls to the next track per the game's cycling logic. **Resolution**: the probe asserts cycling through a seeded list, not asset presence.
- **Condition**: OptionsMenu slider writes occur before the controller autoload finished registering. **Expected behavior**: the write surfaces through the registered autoload (the P1 registration probe's declared order holds); the scenario awaits boot completion before touching the sliders. **Resolution**: covered by the probe's boot-then-interact ordering.
- **Condition**: the save-slot selection targets `user://{slot}.json` at slot 0 that already carries content from an earlier cycle. **Expected behavior**: selection overwrites through the game's GameSlot flow as the game intends (erase/load per its own surface); the probe asserts post-selection content, not a pristine state. **Resolution**: recorded here so the probe asserts current content post-write.

## 10. Completion gate

All ten success criteria pass before the deliverable is complete; partial implementation is not permitted. The behavioral probes through `scripts/run-tests.sh` plus the structural scan/checker gates constitute the cycle's instrument set; SC-10's derived-view pass is the last.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
