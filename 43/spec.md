# [SPEC] Menu-system takeover — the maaack main menu owns the app flow; the source menu logic ports onto it; the legacy menu wrappers retire from the flow

**Problem Statement.** The port boots into the maaack template menu and then immediately reveals a *second*, legacy 3.x menu system behind it: template New Game → (confirm dialog) → `Main.tscn` loads for one frame → `Main._ready()` auto-routes through `SceneLoader` into the legacy `StartMenu.tscn`, whose buttons each full-swap the current scene via the template `SceneLoader`. The player faces a menu system inside a menu system, a boot menu that is a permanent dead end (nothing in the flow ever returns to it), a New-Game confirmation dialog speaking for save state the game does not write, and menu edges that engine-logged errors (duplicate `main_menu` connect at `BaseMenu._init`; the template `ProjectMusicController` racing scene teardown with `add_child()` failed + "Playback can only happen when a node is inside the tree").

**Root Cause / Motivation.** P4 (#33, delivered PR #35) wired only the *inward* direction: `game_scene_path = "res://main/Main.tscn"` from the template entry, leaving the game's full legacy menu family downstream of it (R-3's "rebuild on the template framework" landed as the family keeping itself). The template menu therefore wraps a redundant legacy menu system instead of replacing it, and `Main`'s no-`pending_start` fallback pushes every template-menu launch into the legacy start menu. The developer has now directed the takeover: the maaack menu replaces the legacy menu and takes over its job, with the source game's menu logic ported onto the template framework — not the currently broken implementation preserved, no cargo cult, modernized.

**Approach Chosen.** The template `main_menu` becomes the app's only menu system: entry (unchanged `run/main_scene`), source action set (Play Game / Options / How to Play / About / Quit, source-consistent labels and game theme/fonts), the game's slot-select logic riding the framework's sub-menu/window pattern, Options bound to the game's `GameSettings` on a framework window, About/How-To-Play as framework-presented sub-menus carrying source content, app exit acting directly, `Main`'s no-slot fallback and the HUD's quit edge routing back to the template menu, and the retired wrappers (`StartMenu`, the legacy `OptionsMenu`/`AboutMenu`/`HowToPlay` screens as flow references) removed from every active flow path. SceneLoader remains the loader for the two real scene edges (menu → slot select → game; game → menu).

**Alternatives Considered & Why Discarded.**
- *Fold the 10-slot grid fully into the template main-menu scene* — discarded: it reshapes a player-facing screen away from the source look against the "appearance stays as the source" directive.
- *Collapse slot selection to the template's single Continue/New-Game model* — discarded: it deletes the game's real 10-slot save model; the developer's directive ports the source logic, not a redesign of it.
- *Keep the legacy StartMenu as the visible menu but hide the template menu after boot* — discarded: that preserves the broken double-system and the dead-end seam the developer called out; the takeover direction is the template framework owning the job.
- *Retrofit the legacy screens' scripts in place and leave the template menu's default action set* — discarded: ports nothing; the template default set (New Game/Credits) does not carry the source's Options/How-To-Play/Quit jobs, and the confirm/Continue machinery stays reachable with its dead save state.

**Key Design Decisions.**
1. **The template menu drives; the game screens keep their look.** The flow controller is the template `MainMenu` (its action/sub-menu/SceneLoader idioms); the player-visible screens it presents (slot select, options, how-to-play, about) carry the game's delivered visuals (game theme + `FontFile` fonts, source content and labels). Trade-off: template surfaces receive game-facing theming — bought for "appearance stays as the source" without re-skining every window.
2. **The 10-slot `GameSlot` model owns new-game/resume.** Selecting a played slot resumes its level+score; an empty slot starts fresh (source semantics, live-verified in the 3.x source). The template's confirm/Continue machinery is configured out of the flow rather than half-wired to the dead template save state. Trade-off: template save (`GameStateExample`) stays unused by the flow — bought for a single truthful save model.
3. **Sub-menus ride the framework; scene swaps shrink to the real boundaries.** Options/How-To-Play/About open as framework sub-menus/windows inside the main menu (no scene swap, no teardown race); `SceneLoader` remains for menu→slot-select→game and game→menu. Trade-off: two idioms side by side — bought for source appearance on flow screens and for killing the observed mid-teardown engine errors.
4. **Exit acts directly, as the source.** The app-exit action quits without the template's exit-confirmation window; hidden on web like the source's `Quit`. Trade-off: no accidental-exit safety — bought for source-parity behavior.
5. **Modernization mandate rides with the new code.** Current 4.x idiom only (typed scripts, current signal/connect forms, current APIs per the engine reference); no 3.x-era pattern resurrected onto the new surfaces.

**User Intent / Original Prompt.**
- 2026-12-06 (chat): "the game pretty doesn't work and seems to have a menu system inside a menu system" — the observed failure, after the live flow trace had verified the double-menu chain (`MainMenu → Main → StartMenu → SelectGameSlot → Main`) and the round-trip behavior.
- 2026-12-07 (chat): "the maack menu needs to be made to replace the original 3.x menu and to take over its job."
- 2026-12-07 (chat): "file specs and remediate" — the filing and remediation directive.
- 2026-12-07 (chat): "the app appearance to the end-user should stay pretty much the same so you shouldn't be asking asinine questions of me" — the appearance constraint, with the complaint that inferable choices were not to be re-asked.
- 2026-12-07 (chat): "appearance stays as the source" — the appearance anchor is the 3.x source's look.
- 2026-12-07 (chat): "not the currently broken implementation / port the logic into the maack framework / do not cargo cult" — port the source logic onto the framework; do not preserve the broken port wrappers or cargo-cult legacy scripts.
- 2026-12-07 (chat): "modernize" — current-idiom code only.
- 2026-12-07 (chat): "add an SC, the default should be Xvfb for running Godot unless live display is needed" — the operational default for the session surfaces this work launches.

## Not Included

- Game HUD (`PlayerHud`), pause-menu, and in-game flow changes beyond the quit→template-menu edge (R-7): the in-game surface is outside the stated problem.
- Music-system rework beyond the delivered arrangement (per-menu track lists ride; the controller relationship stands): no observed failure names music selection.
- Save-format re-platforming (GameSlot files stay `user://` JSON; the template save state stays unused, not re-platformed): no source basis.
- P5's remaining harness scope beyond the committed default-gate suite (the corridor-sweep riders' additional scenarios, trap-table sweep reporting, closure-bar instrumentation): not part of this deliverable. #40's committed default-gate launch probe (`mukunum-akisuwok-mayuk/test/P5LaunchProbeTest.gd`, merged via PR #42) IS an affected consumer of this change — the committed route pins contradict the re-pointed edges, and its alignment is this deliverable's own blast-radius work (R-12/SC-14), not deferred work.
- Template addon upgrades or changes to template internals beyond game-owned configuration/overriding: the framework is consumed, not forked.
- Pixel-perfect 3.x reconstruction beyond the delivered theme/fonts/content parity: appearance rides the delivered game surfaces.

## Requirements

- **R-1.** The template `main_menu` SHALL be the app's single menu system: from boot, the player's play action reaches the game's slot-select surface directly — no legacy `StartMenu` screen ever appearing as a current scene in the flow. (Trace: developer statement 2026-12-07 "replace ... take over its job"; observed double-menu failure 2026-12-06.)
- **R-2.** The main menu's action set SHALL carry the source `StartMenu`'s job set — Play Game (→ slot select), Options, How to Play, About, Quit — each wired to its job, with source-consistent labels. (Trace: "take over its job"; appearance from the source.)
- **R-3.** The game's slot-select logic SHALL be ported onto the framework as the main menu's play surface: 10 `GameSlot` slots rendered per the delivered slot-select scene's look; a played slot resumes its saved level and score; an empty slot starts at level 1, score 0; the surface's back action returns to the main menu; the slot-erase action resets a slot to empty as the source does. (Trace: source logic ported — live-read of the source `SelectGameSlot` back/erase actions 2026-12-07; appearance from the source.)
- **R-4.** The Options surface SHALL be a framework-presented sub-menu binding the game's audio controls: Master/Fx/Music volume sliders reading and writing `GameSettings` and applying through the game's `Utils.set*Volume` setters; volume changes persist across app restarts. (Trace: OptionsMenu's job taken over; the port's `ui/menus/OptionsMenu.gd` already carries this binding shape live-read 2026-12-07.)
- **R-5.** How-To-Play (source content, delivered look) and About (source content — the game's about/credits text) SHALL each be reachable from the main menu and return to it. (Trace: source action set; "port the logic into the maack framework".)
- **R-6.** `Main.tscn` booted with no pending slot request SHALL route to the template main menu via `SceneLoader` — no legacy menu auto-open, no second-menu flash; the direct/dev launch path stays harmless. (Trace: observed one-frame `Main → StartMenu` auto-swap failure, live-verified.)
- **R-7.** The HUD's quit-level action SHALL return to the template main menu via `SceneLoader`, tearing the game session down (paused=false, HUD cleared) — the template menu no longer a boot-only dead end. (Trace: observed dead-end failure; live-verified `Main → StartMenu` on HUD quit today.)
- **R-8.** The template's dead-save-state machinery SHALL be out of the flow: no confirmation dialog gates the play action (`confirm_new_game = false`), and the template Continue/Level-Select buttons stay hidden and unwired (the slot list owns new-game/resume). (Trace: observed spurious "All progress in the current game will be lost" dialog, live-fact: the game never writes `GameStateExample` state.)
- **R-9.** A full menu round trip SHALL emit zero engine errors: the duplicate `main_menu` connect at `BaseMenu._init` fixed; the music-controller mid-teardown `add_child`/playback errors not reproduced at the flow's remaining edges. (Trace: observed engine errors in the live trace window, 2026-12-06/07 launch logs.)
- **R-10.** Player-visible surfaces SHALL keep the source appearance: the delivered game theme + `FontFile` fonts on every menu surface; the main menu carrying the game's title (as today) and the source action set's look; slot-select/Options/How-To-Play/About content and layout as the source game presented them; no new template-look chrome introduced on player-visible screens. (Trace: developer statements 2026-12-07 "appearance stays as the source" / "pretty much the same".)
- **R-12.** The committed default-gate launch-probe regression that pins the pre-takeover edges (`mukunum-akisuwok-mayuk/test/P5LaunchProbeTest.gd` — P4/#40's assembled-flow probe, merged through PR #42) SHALL be aligned to the re-pointed flow within this change: its route pins (the quit→loader route observable and the template-menu pin it makes) assert the post-takeover edges, and the committed default-gate suite passes through `bash scripts/run-tests.sh`. (Trace: blast-radius fact — the committed probe's quit-route pin asserts `StartMenu.tscn` is loading, which R-7's re-point makes false; developer directive to remediate, 2026-12-07.)
- **R-13.** The Godot session surfaces this work launches (the editor session behind `gdmcp`, and any in-work game sessions) SHALL default to Xvfb virtual display(s); a live display ride is opt-in only when live display is needed. (Trace: developer directive 2026-12-07; the harness container's Xvfb display affordance is the deck's precedent class.)
- **R-11.** New flow code SHALL use current Godot 4.x idiom — typed scripts, current signal/connect forms, APIs per the delivered engine reference — and no deprecated or 3.x-era pattern survives on the surfaces this change touches. (Trace: "modernize"; roadmap modernization mandate.)

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Boot → main menu → play action reaches the slot-select surface with no legacy menu screen ever current; slot press lands in a live game (level 1, HUD visible, challenge text set) | behavioral | gdmcp-driven runtime trace (evaluate/runtime-info sequence across the flow): assert current-scene sequence `MainMenu → <slot-select surface> → Main`; no `StartMenu` node name appears in the sequence |
| SC-2 | `Main.tscn` launched directly with an empty `pending_start` ends in the template main menu as current scene | behavioral | gdmcp runtime trace on a direct-`Main` launch: `get_tree().current_scene` reports the template menu after settle |
| SC-3 | Slot resume semantics: a pre-seeded slot (level 3, score 500) resumes at level 3 with HUD score 500; an empty slot starts level 1 score 0 | behavioral | gdmcp trace: runtime expression seeds `GameSlot` at `user://`, the real slot button path drives `start_level`, `world.level`/`playerHud.score.text` asserted per case |
| SC-4 | The HUD's quit-level action returns to the template main menu as current scene with the session torn down — `paused == false`, HUD hidden | behavioral | gdmcp trace: from the paused in-game context drive the HUD quit path; assert current scene, `get_tree().paused`, and `playerHud.visible` after settle |
| SC-5 | Options reachable from the main menu: a volume change persists to `user://global-settings.json` and applies through `Utils.set*Volume` | behavioral | gdmcp trace: drive the Options sub-menu's inc path; read the persisted settings file value AND the applied audio state (`AudioServer` bus volume for the target bus) before/after the change; re-read after a simulated reopen |
| SC-6 | How-To-Play and About reachable from the main menu; each displays its source content and returns to the main menu | behavioral | gdmcp trace: open each sub-menu and assert the content node's text/value against the source-derived content strings (About's `AboutTextClass` text, How-To-Play's delivered text — value comparison, not presence); assert the main-menu context on return |
| SC-7 | The full round trip (boot → menu → slot select → game → pause → quit → menu → exit app) emits zero `ERROR` lines in the engine log during the trace window | behavioral | gdmcp `debug logs` sweep scoped to the trace window: zero Error-level engine entries |
| SC-8 | No confirmation dialog gates the play action; the template Continue/Level-Select machinery stays hidden and unwired in the flow | structural | tscn inspection (`confirm_new_game = false`, `level_select_packed_scene = null`) + SC-1's trace passing no-dialog; grep for un-hidden `%ContinueGameButton` wire-up in the menu script, exit 0 |
| SC-9 | Zero active-flow references to the retired legacy screens; `run/main_scene` unchanged | structural | grep over the loaded-flow code (main/, ui/, scenes/): no `StartMenu.tscn` scene-load references outside the retired scene's own directory; `project.godot` line asserted `run/main_scene="res://scenes/menus/main_menu/main_menu.tscn"` |
| SC-10 | The main menu's app-exit action terminates the game process | behavioral | gdmcp trace: drive the exit action; `runtime info` reports session termination |
| SC-11 | Player-visible menu surfaces carry the source appearance: the main menu, each presented sub-menu/window, and the slot-select surface read the delivered game theme + `FontFile` fonts; the main menu carries the game's title control; the main menu's and slot-select's button labels are the source action set's texts (Play Game / Options / How to Play / About / Quit; the slot grid's rendered labels) | structural | gdmcp in-trace evaluation reads the controls: theme/font resources resolve to the delivered game `FontFile`/theme set on all three surface classes; the title control's text equals the delivered title; each asserted button's `text` equals its source label — with the tscn/theme grep re-running clean at exit |
| SC-12 | New/touched flow scripts carry no 3.x-era call forms or removed-API tokens and no deprecated-API reference, and their declarations are typed | structural | grep over the touched files: zero string-callable connect forms and zero deprecated-API tokens (`docs/engine-reference/deprecated-apis.md`) AND zero untyped `var`/@onready-var declarations and zero untyped `func` forms (declarations missing `:`/`->`) — all greps exit 0 |
| SC-13 | The slot-select surface's back action returns to the main menu, and its slot-erase action resets a seeded played slot to empty (source behavior) | behavioral | gdmcp trace: drive the back action (assert main-menu context); seed a played slot, drive the erase action, re-read the slot (defaults) |
| SC-14 | The committed default-gate suite runs green with the aligned launch-probe pins (route pins assert the post-takeover edges) | behavioral | `bash scripts/run-tests.sh` from the repo root — exit 0, with the launch-probe scenario's route assertions updated to the re-pointed edges |
| SC-15 | The launcher wraps the Godot editor session in Xvfb by default (live display only via explicit opt-in), and the wrapped editor's MCP service answers | behavioral | drive `./launch.sh --editor-only` under the default path: the MCP service on :9080 answers and a `gdmcp project run` boots a session on the virtual display; the live-display opt-out is a launcher flag, its presence asserted by the launcher's own help/source |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #33 (P4, delivered PR #35) | Supplies the template registration, `main_menu.tscn` overrides, delivered fonts/theme, SceneLoader wiring this change re-points | satisfied |
| #31 (gdmcp authoring mandate) | All engine-file edits (`.gd`, `.tscn`, `.tres`) run exclusively through `gdmcp` against a live editor session; the editor relaunches before implementation | satisfied (mandate live; editor relaunch is an implementation preflight) |
| #36 (run-tests resave race, delivered) | Test authoring through `scripts/run-tests.sh` is safe; no race remains | satisfied |
| #40's committed launch probe (P4/#40, merged PR #42) | `test/P5LaunchProbeTest.gd` exists in the base tree this change builds on; R-12's alignment edits it in place | satisfied (present on the trunk tip after PR #42) |
| `docs/engine-reference/` (#15) | API modernization claims (R-11) verified against the curated reference before writing engine APIs | satisfied |
| Editor session (vendored Godot 4.7 via `./launch.sh --editor-only`) | `gdmcp` needs the live editor + :9080 service for implementation and runtime instruments; R-13 wraps it in Xvfb by default | satisfied (relaunched under the default path at Item 3's cycle) |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1, SC-9 |
| R-2 | SC-1 (action set exercised), SC-6, SC-10, SC-11 (labels) |
| R-3 | SC-1, SC-3, SC-13, SC-11 (delivered look) |
| R-4 | SC-5 |
| R-5 | SC-6 |
| R-6 | SC-2 |
| R-7 | SC-4 |
| R-8 | SC-8 |
| R-9 | SC-7 |
| R-10 | SC-11 |
| R-11 | SC-12 |
| R-12 | SC-14 |
| R-13 | SC-15 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| 3.x source flow (`show_ui` overlay chain, slot semantics, quit/exit behavior) | code | `/home/muksihs/git/NumbersMaze.godot` (`main/Main.gd`, `ui/menus/StartMenu.gd`, `ui/menus/SelectGameSlot.gd`) | read 2026-12-06–07 (detailed flow comparison in this session's record) |
| Port flow + template `SceneLoader` semantics (`change_scene_to_packed` swap) | code | `mukunum-akisuwok-mayuk/main/Main.gd`, `addons/maaacks_game_template/base/nodes/autoloads/scene_loader/scene_loader.gd` | read + live gdmcp trace 2026-12-07 |
| Template MainMenu action contract (actions, sub-menu `_open_sub_menu`, exit confirmation) | code | `addons/maaacks_game_template/base/nodes/menus/main_menu/main_menu.gd` | read 2026-12-07 |
| Layer carrying confirm_new_game/Continue machinery (`%ContinueGameButton`, `NewGameConfirmation`, `GameStateExample` save wiring) | code | `addons/maaacks_game_template/examples/scenes/menus/main_menu/main_menu.gd` (assigned to `scenes/menus/main_menu/main_menu.tscn`) | read 2026-12-07 |
| Template save-state statics (`GlobalState.open()` at AppConfig init; the example `GameStateExample` statics the example menu layer uses) | code | `addons/maaacks_game_template/base/nodes/autoloads/app_config/app_config.gd`, `addons/maaacks_game_template/base/nodes/state/global_state.gd`, `addons/maaacks_game_template/examples/scripts/game_state.gd` | read 2026-12-07 |
| Engine-error observations (duplicate connect, music-controller race) | runtime log | editor session log, launch shell `sh_24d85db77001T6Ob9w6ayzQuQL` (completed 2026-12-07) | executed evidence in the session record |
| Slot resume/new facts (played slot resumes level+score; empty starts 1/0) | code | `ui/menus/SelectGameSlot.gd` (port + source) | read 2026-12-07 |
| Corrupt/blank slot tolerance (defaults on bad file) | code | `scripts/classes/GameSlot.gd` (`load()` fallback paths) | read 2026-12-07 |
| Committed default-gate launch probe (route pins the pre-takeover edges) | code + executed evidence | `mukunum-akisuwok-mayuk/test/P5LaunchProbeTest.gd` (quit-route pin at its return-to-menu section; menu pins at the entry-state section) | read 2026-12-07 (+ PR #42 merge state `MERGED`, live `gh` query) |
| Godot 4.7 API modernization surfaces | reference | `docs/engine-reference/` | entrypoint read 2026-12-06; per-API claims verified at implementation |

## Cost Frame

- **Per behavioral SC (SC-1..SC-7, SC-10, SC-13):** the gdmcp-driven runtime trace costs one scripted editor session + a handful of evaluate calls per claim — minutes; skipping it costs shipping a menu flow whose every edge is user-visible breakage, the exact failure class this ticket remediates. The behavioral instruments are the deliverable's acceptance.
- **Per behavioral SC-13's economics:** one more trace section inside SC-1's same editor-session — minutes; skipping it ships the slot surface's back/erase edges undemonstrated (the erase edge is a destructive input — a silent drop is a regression the player would only find by data loss).
- **Per structural SC (SC-8, SC-9, SC-11, SC-12):** grep/inspection costs seconds; skipping it costs silently resurrected legacy wrappers — the cargo-cult failure the developer prohibited.
- **SC-14's economics:** the committed suite already runs at every change (the default gate) — the alignment costs the existing run plus the route-pin edits; skipping it costs a red default gate the moment the flow lands (a committed regression failing deterministically).
- **SC-15's economics:** the Xvfb wrap is a launcher-level change asserted once per relaunch — minutes; skipping it costs every session surfacing display dependencies and uncontrolled window state on the developer's desktop.
- **The zero-error sweep (SC-7):** one log sweep per trace; costs nothing beyond SC-1/SC-4's own traces — skipping it ships the observed duplicate-connect/music-race class unverified.

## Edge Cases

- **Condition**: a slot's save file is corrupt or unreadable. **Expected behavior**: the slot renders/loads to its defaults (empty start: level 1, score 0, lives 5), no crash — `GameSlot.load()` warns and resets (`push_warning("BAD SAVE FILE")` path). **Resolution**: verified live 2026-12-07 (`scripts/classes/GameSlot.gd` read); SC-3's empty-slot case exercises the fresh-start outcome.
- **Condition**: the player pauses during play and quits from the HUD pause menu. **Expected behavior**: tree unpauses, HUD clears, template menu becomes current (R-7). **Resolution**: SC-4.
- **Condition**: `pending_start` set while `Main` is already the current scene (harness/dev composition, P5's loader-debug precedent). **Expected behavior**: the pending request still drives `start_level`; the fallback route (R-6) fires only when the scene boots with none. **Resolution**: SC-2 asserts the empty-request path; the seeded path is SC-3's exercised one.
- **Condition**: web/HTML5 export. **Expected behavior**: the app-exit action hides as the source does (source `is_html` handling); no quit call fires on web. **Resolution**: carried from source logic in R-2's job set; asserted structurally at plan/implement (the delivered source's `is_html` check ports).
- **Condition**: gamepad/keyboard menu navigation (source `btn_a`/`up/down` flow). **Expected behavior**: navigation works on the framework's main menu as it did on the source screens (the ported action set responds to the same input actions). **Resolution**: SC-1's trace includes a driven button activation; full input-map parity is the delivered input map's standing behavior (out of scope to re-verify beyond the trace's use).
- **Condition**: the player triggers the slot-erase action on a played slot. **Expected behavior**: the slot resets to empty (defaults written), as in the source — a deliberate, player-initiated destructive input with no additional gate (source behavior preserved). **Resolution**: SC-13; the destructive-input semantics are the source's own, carried unchanged.
- **Condition**: the player uses the slot-select surface's back action. **Expected behavior**: return to the main menu (the template menu), no legacy menu reachable. **Resolution**: SC-13.
- **Condition**: mid-trace scene swap lands while `ProjectMusicController` clones its player (the observed race window). **Expected behavior**: zero engine errors at the remaining edges (R-9's fix shape removes or defers the race's trigger). **Resolution**: SC-7's sweep.

## Completion gate

Every success criterion above passes before this deliverable is complete — an all-or-nothing bar; partial implementation is not permitted. The issue's validation record owns the loop history.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
