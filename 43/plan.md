# [PLAN] Menu-system takeover — the maaack main menu owns the app flow; source menu logic ported into the framework; legacy wrappers retire

## 1. Goal

This plan implements the #43 spec ([`43/spec.md`](43/spec.md)): the maaack template main menu becomes the app's single menu system and takes over the legacy 3.x menu's job — the source action set (Play Game / Options / How to Play / About / Quit) with game theming; the game's slot select riding the framework as the flow's play surface; Options/How-to-Play/About presented as framework sub-menus; the game→template-menu edges re-pointed; the dead template save machinery out of the flow; the duplicate-connect error fixed; the committed launch probe aligned. Nine items' change surfaces: `mukunum-akisuwok-mayuk/` game content (`scenes/menus/main_menu/`, `ui/menus/`, `main/Main.gd`, a new game-owned main-menu script, `test/P5LaunchProbeTest.gd`), the root launcher `launch.sh` with its doc rows (Item 9's Xvfb-default wrap, SC-15), and the root runner `scripts/run-tests.sh` as SC-14's instrument. Store artifacts for this ticket carry the executed probe evidence.

## 2. Execution surface

- Repo root: this repository (session `project_root`). Game project: `mukunum-akisuwok-mayuk/` in the working tree. The 3.x source `NumbersMaze.godot` is a read-only reference — never modified.
- Branch: `feature/43-menu-maaack-takeover`, created from trunk verified at remote tip before creation (the `git-workflow-branch` card verifies freshness live at that step). No commit lands on trunk.
- Engine authoring: the gdmcp-only mandate — every `.gd`/`.tscn`/`.uid` change runs through `.tools/gdmcp/bin/gdmcp` against the live editor session (`./launch.sh --editor-only`, background shell; MCP service on loopback :9080). `.uid` sidecars this work generates or touches commit with the same change. The working tree carries the session's editor-resave payload before implementation starts (`default_env.tres` gained its uid; `fonts/CherokeeHandone-64.tres` gained its uid; `project.godot` key reordering from the editor's own resave) — the payload commits on the new branch in the first item's change with the accidental untracked shell-artifact file removed.
- Runtime instruments: the `gdmcp` tool surface (`tool-call run_project` with `{"allow_window": true}` and optional `"scene_path"`; `evaluate_runtime_expression`; `runtime info`; `debug logs`) against the live editor. Runtime probe outcomes record under `.issues/43/evidence/` per item (the trace window's facts); the probes themselves are scrap instruments — never test files.
- Test harness: `scripts/run-tests.sh` from the repo root — the committed headless gdUnit4 runner (P8's instrument). Suite changes follow the `GdUnitTestSuite` pattern; reports land under `mukunum-akisuwok-mayuk/reports/report_N/` (transient per #34).

## 3. Items — one item per success criterion

**Item 1 — the game→template-menu edges re-point (SC-2, SC-4, SC-13).**
- **Deliverable**: two route owners flipped to one target — `mukunum-akisuwok-mayuk/main/Main.gd`'s `_nav_to_start_menu()` (the no-`pending_start` fallback branch and the HUD `quit_level()` path call it) AND `mukunum-akisuwok-mayuk/ui/menus/BaseMenu.gd`'s `_nav_to_start_menu()` (the menu-family edges: the slot-select back action's `main_menu` signal routes here) — both loaded targets become `res://scenes/menus/main_menu/main_menu.tscn`.
- **RED**: the live trace of both edges ends in the legacy menu: `project run` boots into the template menu → Main → auto-swaps to `StartMenu` (the no-pending fallback); the driven `_on_World_pause_level()` → `quit_level()` lands `StartMenu` — both observable via `gdmcp runtime info` today (recorded 2026-12-07: `current: /root/StartMenu`); the slot-select back edge (`BaseMenu` `btn_select` → `main_menu` signal → `_nav_to_start_menu`) inherits the legacy target.
- **GREEN**: the two site-level re-points flip all three edges to the template entry in the existing flow functions — no call-site restructuring; each commit carries its site's uid payload where the edit triggers one.
- **Tier marks**: instruments are scratch runtime probes (ephemeral — never committed as test files); no test authored.
- **Instrument**: gdmcp trace — (a) `tool-call run_project {"allow_window": true, "scene_path": "res://main/Main.tscn"}` → after settle, `runtime info` reports the template menu as current scene (SC-2); (b) from a slotted game session, drive `_on_World_pause_level()` then `quit_level()` → current scene = template menu, `get_tree().paused == false`, `playerHud.visible == false` (SC-4); (c) in the slot-select surface, drive the back action → current scene = template menu (SC-13's back leg); seed a played `GameSlot` file via `evaluate_runtime_expression` (`GameSlot.new(1)` + assignment + save) and drive the erase action → the slot re-reads at defaults (SC-13's erase leg).

**Item 2 — the dead template save machinery leaves the flow (SC-8).**
- **Deliverable**: `mukunum-akisuwok-mayuk/scenes/menus/main_menu/main_menu.tscn` keys only in this item's commit — `confirm_new_game = false`; the `ContinueGameButton`/`LevelSelectButton` `[connection]` entries removed (the buttons stay `visible = false`; `level_select_packed_scene` stays null — the same-file preservation guard). The script-side completion (`_show_continue_if_set`/`_add_level_select_if_set` no longer called) rides Item 3's subclass, whose `_ready` replaces the example class's.
- **RED**: tscn inspection today reads `confirm_new_game = true` and two `[connection]` entries wiring the hidden continue/level-select buttons; the live trace shows the New-Game action opening `NewGameConfirmation` instead of routing to play (the spurious dialog, `SceneLoader._scene_path` stayed empty — recorded 2026-12-07).
- **GREEN**: the machinery keys go off in the scene file; no script path shows/wires the buttons.
- **Tier marks**: fact-check instrument; no test authored.
- **Instrument**: grep/inspection of the tscn (`confirm_new_game = false`; connection count for the two buttons = 0) + the Item 3 trace showing the play action landing directly in slot select with no dialog.

**Item 3 — the template menu's game-owned action set, slot route, and appearance (SC-1, SC-3, SC-10, SC-11).**
- **Deliverable**: a game-owned script subclass for the port's main-menu scene (`scenes/menus/main_menu/main_menu.gd`'s script — a new game-side `.gd` under `ui/menus/` extending the example-layer class) + its tscn updates: buttons labeled to the source set (Play Game / Options / How to Play / About / Quit), each wired to its job — Play Game → `SceneLoader.load_scene("res://ui/menus/SelectGameSlot.tscn")` (the game's delivered slot-select scene, unchanged visually); Options → the delivered `ui/menus/OptionsMenu.tscn` via the framework sub-menu mechanism (`options_packed_scene` re-pointed to it; `_open_sub_menu`); the new How to Play button and the Credits button (re-labeled About) → `ui/menus/HowToPlay.tscn` / `ui/menus/AboutMenu.tscn` opened through the same mechanism; the close-path adaptations for those sub-menus are Items 4/5's own deliverables; Exit → direct `get_tree().quit()` (web exit hidden per the source's `is_html` carry); no `GameStateExample` save-state calls in the subclass; the delivered title label and game theme/fonts stay (the tscn's existing `TitleLabel`/theme config preserved); `_ready` skips the dead-state checks Item 2 removed.
- **RED**: the live trace of the boot flow: menu action set currently New Game / Options / Credits / Exit (the template defaults; `options_packed_scene` non-null keeps Options visible), the play action goes straight toward `Main.tscn` (never slot select) — the R-1 flow fails; control reads show the delivered labels differ from the source set.
- **GREEN**: the subclass + tscn edits; the slot-select scene needs no content change — its own `_on_start_level` → `pending_start` → `SceneLoader("res://main/Main.tscn")` already lands (verified live 2026-12-07); the appearance set (labels + theme + fonts + title) asserts by reading the delivered state.
- **Tier marks**: instruments are scratch runtime probes + fact checks (ephemeral / no test file); P8's suite run covers the wired flow's regression pin.
- **Instrument**: gdmcp trace — boot → evaluate the menu's button set (each button's `text` and theme/font resource; the title control's text) → drive Play Game → `runtime info` reports `SelectGameSlot` as current scene, then slot 1's real button press → `Main` live with `world.level == 1`, challenge text set, no `StartMenu` in the sequence (SC-1, SC-11); seeded slot (level 3, score 500) press → `world.level == 3`, `playerHud.score.text == "500"`; empty-slot press → level 1, score 0 (SC-3); drive the Exit action → the game session terminates (`runtime info` reports no active session) (SC-10); `scripts/run-tests.sh` green as the committed harness pin (Item 8 carries it).

**Item 4 — Options as a GameSettings-bound sub-menu (SC-5).**
- **Deliverable**: the close-path adaptation for the presented sub-menu — the minimal game-owned `BaseMenu.gd` change so a menu presented via the framework's sub-menu mechanism closes the window on its `main_menu` edge (main-menu context restored in place) instead of driving a `SceneLoader` swap; the delivered OptionsMenu's `GameSettings` slider chain rides unchanged.
- **RED**: after Item 3, the options action opens the delivered OptionsMenu as a sub-menu, but its back edge performs a full `SceneLoader` swap (the `main_menu` signal routes to `_nav_to_start_menu`'s load) instead of closing the sub-menu window — a live-trace observable: the menu context tears down on back.
- **GREEN**: the sub-menu presentation with the delivered options screen; volume change reads/applies/persists through the existing chain (`settings.save()` → `user://global-settings.json`; `Utils.set*Volume` → `AudioServer`).
- **Tier marks**: scratch runtime probes (ephemeral); no test authored.
- **Instrument**: gdmcp trace — drive the options sub-menu's inc path; read the persisted file value AND `AudioServer`'s bus volume for the target bus before/after; reopen → the persisted value shows (SC-5).

**Item 5 — How-to-Play and About as framework sub-menus (SC-6).**
- **Deliverable**: How to Play and About ride the Item 4 close-path mechanism (delivered content, delivered look); both return to the main-menu context on their back edge.
- **RED**: after Item 3, the How to Play and About actions open the delivered content scenes as sub-menus whose back edge full-swaps (the Item 4 RED premise's class on the other two surfaces); the content-value assertions cannot pass a close-in-place contract that does not exist yet.
- **GREEN**: the sub-menu presentations ride the Item 4 mechanism; content nodes read the source strings (About's `AboutTextClass` text, the delivered How-to-Play text).
- **Tier marks**: scratch runtime probes (ephemeral); no test authored.
- **Instrument**: gdmcp trace — open each sub-menu, assert the content node's text/value against the source-derived strings, assert the main-menu context on return (SC-6).

**Item 6 — the duplicate-connect fix and the zero-error round trip (SC-7).**
- **Deliverable**: `ui/menus/BaseMenu.gd` — the `_init` `main_menu` connect guarded (`is_connected` check or equivalent idempotent form) so a menu re-entering the tree never fires the duplicate-connect engine error; no addon edits — if the music-controller mid-teardown race still reproduces at the flow's remaining edges, the fix shape stays game-owned (the menu's own teardown stops its music before the `SceneLoader` swap).
- **RED**: the recorded 2026-12-07 engine log carries the duplicate-connect error at `BaseMenu.gd:20` during `StartMenu._on_play_game → load_scene(SelectGameSlot)`; the round trip's `gdmcp debug logs` Error sweep is nonzero today.
- **GREEN**: the guarded connect; the assembled round trip (boot → play → slot select → game → pause → quit → menu → exit) sweeps zero Error-level entries.
- **Tier marks**: scratch runtime probes (ephemeral); no test authored.
- **Instrument**: gdmcp trace — the full round-trip drive (Items 1–5's surfaces), then `gdmcp debug logs` scoped to the trace window: zero Error entries (SC-7).

**Item 7 — the residue and idiom sweeps (SC-9, SC-12).**
- **Deliverable**: zero active-flow references to retired screens (`StartMenu.tscn` absent from every flow code path — `main/`, `ui/`, `scenes/`; the retired screen's own directory excepted); the touched scripts carry no 3.x-era call forms, no deprecated-API tokens (`docs/engine-reference/deprecated-apis.md`), typed declarations (`var`/`@onready var` with `:`, `func` with `->`).
- **RED**: greps today: `main/Main.gd` references `StartMenu.tscn`; touched scripts carry untyped forms (`@onready var ui = $UI`, `func _notification(what):` — live-read 2026-12-07).
- **GREEN**: Items 1–6's edits remove the references; the touched lines' declarations typed by the same edits; any residue this sweep finds fixes in this item.
- **Tier marks**: fact-check instruments; no test authored.
- **Instrument**: greps over the flow paths and touched files — all exit 0 (SC-9, SC-12).

**Item 8 — the committed launch-probe alignment and the default-gate suite green (SC-14).**
- **Deliverable**: `mukunum-akisuwok-mayuk/test/P5LaunchProbeTest.gd` — the return-to-menu section's route pin asserts `loader.is_loading_scene("res://scenes/menus/main_menu/main_menu.tscn")` (the post-takeover edge); the entry-state menu pins ride the delivered action set's real nodes; the whole default-gate suite green.
- **RED**: the committed route pin — `loader.is_loading_scene("res://ui/menus/StartMenu.tscn")` asserted after the quit drive — fails deterministically once Item 1's re-point lands; `scripts/run-tests.sh` goes red on the probe suite.
- **GREEN**: the pin edits with the flow; `scripts/run-tests.sh` exit 0.
- **Tier marks**: this item modifies an existing committed **regression** test (the P5 launch probe, default gate) — the tier marker on the file states `regression (default gate)` on modification too; no new test files authored.
- **Instrument**: `bash scripts/run-tests.sh` from the repo root — exit 0 (SC-14); the run's report records under `.issues/43/evidence/`.

**Item 9 — the Xvfb default for the session surfaces (SC-15).**
- **Deliverable**: `launch.sh` (repo root) — the editor launch line wraps in `xvfb-run` by default (`LAUNCH_DISPLAY=xvfb`, an explicit `-screen 0 1920x1080x24` server), with the live display by `LAUNCH_DISPLAY=live`; the MCP health-check/reporting unchanged; the root `AGENTS.md` launcher row and `docs/godotengine-directory.md`'s launcher mentions re-point to the default; the wrap's own live evidence records under this ticket's store evidence root.
- **RED**: the launcher starts the editor on the caller's live display today (the pre-R-13 form) — observable from the launcher source and from the developer's desktop window presence (the directive's stated problem).
- **GREEN**: the env-checked wrapper + the doc rows; the wrapped editor answers :9080 and a `gdmcp project run` boots a session on the virtual display.
- **Tier marks**: scratch runtime probes (ephemeral); no test authored.
- **Instrument**: drive `./launch.sh --editor-only` under the default path → MCP :9080 answers + `gdmcp project run` boots `/root/MainMenu` (SC-15); the launcher's own source carries the opt-out flag.

## 4. Dependency order

1. Item 1 precedes everything: the edges' target is the substrate Items 2–7's instruments walk; the slot back edge's new behavior (SC-13) exists only once the re-point lands.
2. Item 2 precedes Item 3 and is independently committable: its keys are tscn-only (the trace asserts no dialog with the current script once `confirm_new_game = false` — the example class's `new_game()` takes the direct-load branch). The script-side completion rides Item 3's subclass from its own first commit.
3. Item 3 follows Item 2: the subclass's `_ready` completes what Item 2's keys started (the dead-state checks no longer call); it precedes Items 4/5 — the sub-menu mechanism and action buttons Items 4/5 wire exist once the action set lands; the flow trace (SC-1) is the substrate the later instruments walk.
4. Item 5 follows Item 4 only for sequencing cleanliness (same close-path mechanism, one adaptation landed first) — no cyclical dependency.
5. Item 6 follows Items 1–5: its round-trip instrument walks the assembled flow; its GREEN (the guarded connect) stands alone but the SC-7 sweep asserts on the whole flow.
6. Item 7 follows Items 1–6: the residue greps read the final flow state (the Main.gd reference disappears in Item 1's edit; typed declarations land with Items 1–6's script edits).
7. Item 8 precedes nothing and follows Item 1: the probe's route pin breaks when Item 1 lands; the suite run closes the cycle after all flow items (executed when Item 1 landed — the gate's disposition; the suite re-runs at the cycle's close).
8. Item 9 is launcher infrastructure the other items' instruments ride (the editor session): it executes at the developer's mid-cycle directive (2026-12-07), independent of Items 1–8's flow order.

## 5. Traceability

Items map to multiple SCs only where one atomic edit unit carries them (Item 1: the route-target unit across both owner files; Item 3: the one action-set land).

| Item | SC(s) implemented |
|---|---|
| Item 1 | SC-2, SC-4, SC-13 |
| Item 2 | SC-8 |
| Item 3 | SC-1, SC-3, SC-10, SC-11 |
| Item 4 | SC-5 |
| Item 5 | SC-6 |
| Item 6 | SC-7 |
| Item 7 | SC-9, SC-12 |
| Item 8 | SC-14 |
| Item 9 | SC-15 |

## 6. Verification summary

- **Runtime instruments** (Items 1–6, 9): `gdmcp`-driven live-editor probes — scratch observation, `ephemeral`, never test files; outcomes recorded as executed evidence under `.issues/43/evidence/` (probe commands + observed values per SC; Item 9's launch drive + `gdmcp project run` boot on the virtual display record to the same root).
- **Fact checks** (Items 2, 7, 9's flag leg): grep/inspection instruments — run locally, no harness.
- **Authored tests**: none new; Item 8 **modifies** one committed `regression (default gate)` test file (`test/P5LaunchProbeTest.gd`) in place — its existing tier marker stays.
- **Cycle-time runs**: `bash scripts/run-tests.sh` (Item 8's instrument; also every commit's default gate). **PR-check runs**: the same default-gate suite from the PR's clean checkout; the runtime probes re-runnable per their recorded commands when a live editor session exists (Item 9's Xvfb default makes that session self-hosting).

## 7. Status boundary

No STATUS fields, completion markers, or progress indicators in this plan body — implementation state lives in the pipeline; measured loop history lives in `.issues/43/audit/validation.yaml`.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
