# [SPEC] Part 2 — the menu family restructured onto the template layout; every game menu surface migrated onto the variation system

## 1. Intent and Executive Summary

**Problem Statement.** The game-owned menu system carries donor-shaped structure and per-node styling: `ui/menus/` holds the family as PascalCase 3.x-named scene/script pairs (`BaseMenu`, `HowToPlay`, `AboutMenu`, `OptionsMenu`, `SelectGameSlot`, retired `StartMenu`, `menu_swap_fade`, plus style-box resources and a `logs/` artifact), the flow script (`main_menu_game_flow.gd`) lives in `ui/menus/` while the template entry scene it drives sits at `scenes/menus/main_menu/main_menu.tscn` (colocated scripts are the template's convention; the only properly-colocated part is the entry scene itself, whose script it binds from `ui/menus/`), the slot-row button component lives at `nodes/SlotButtonNode.*`, and the backdrop scene sits at `ui/backdrops/backdrop.tscn`. Text surfaces ride per-node fonts/size rows with several defects: the ten slot buttons carry no size row (rendering at the theme default 96 where the donor renders 64 — the developer's named example); the RichTextLabel body similarly carries no size row (rendering 96 where the donor renders 64); About's `custom_fonts` sites are transposed (rendered 64/48 where the donor renders 48/64); HowToPlay's Exit renders 48 where the donor renders 64. The template entry carries per-node font/size/`normal`-stylebox rows and per-node `focus`-bar rows despite the project theme being global, the `OptionsMenu`' `Settings` title carries the same per-node `normal` stylebox treatment, and the shell carries 3.x-eroded code: its own main-menu discovery (`_find_presenting_main_menu`), a live `is StartMenu` special-case, and a zero-caller `_nav_to_start_menu` method, under a `class_name BaseMenu` the donor named. The retired `StartMenu` files remain referenced by the committed probe (`test/P4WiredLoopProbe.gd` line 82).

**Root Cause / Motivation.** The menu family was converted file-for-file from the donor, keeping the donor's directory/naming shape, and the styling migration applied sizes site-by-site by hand — the transcription errors and omissions are that pass's residue. The developer's 2026-12-07 mandates: maaacks-template structural conformance with restructuring in scope, naming free across all resources and scripts, no per-node font overrides under the variation system, and dead 3.x-structure code deleted rather than maintained.

**Approach Chosen.** The menu system's members move into the template-conforming `scenes/menus/<role>/` layout with colocated snake_case scripts and PascalCase `class_name` declarations — the `ui/menus/` scene/script tree (including the flow script, the slot-row button from `nodes/`, and the backdrop *scene* — its PNG art content stays), every text node migrates onto the pinned theme variations (#49), the transposed/defaulted sites resolve to the donor art values, the entry's and `OptionsMenu`'s per-node style/title-font rows leave (theme rows own that look), the shell reshapes onto the framework's sub-menu mechanics with its dead 3.x-eroded code deleted, the retired `StartMenu` files are deleted with every reference swept (the committed probe included), and every moved path's referencing surfaces — flow strings, exports, project docs — update in the same change.

**Alternatives Considered & Why Discarded.**
- *Keep the `ui/menus/` shape and only re-style* — discarded: the structural divergence is half the problem statement; styling-only leaves the maaacks conformance mandate unmet.
- *Delete the whole family for template equivalents* — discarded (#43's ground): the family carries game-specific content and behavior the template does not ship; it restructures onto the template layout, not into template scenes.
- *Migrate only the flow-active scenes and leave `StartMenu` files in place* — discarded: dead 3.x-structure code is deleted, not parked; its references go with it.
- *Keep the transposed/defaulted values as rendered fact* — discarded: the donor art values are the art program; the transcription errors are the defect this part fixes, under the display-parity contract.
- *Move the backdrop's PNG art with the backdrop scene* — discarded: the PNGs are content resources (like `ui/9patch/`); only the scene structure moves.

**Key Design Decisions.** Target layout pinned as `scenes/menus/<role>/` with the role directories and file plan below; the slot-row button lands inside `slot_select` as `game_slot_button.*`; the shell class becomes `GameMenuShell`; `menu_swap_fade` moves with the family. The two style-box `.tres` resources (`title-bar-style-box.tres`, `focus-bar-style-box.tres`) are retained content resources — the theme (#49's `Title`/`Button` rows) owns their content for the entry's title and focus look, the HUD (#51) still references the file — neither moved nor deleted by this part. The `OptionsMenu`' three ProgressBar `styles/fill` rows are retained scene-local widget styles. The flow script sits beside its scene in `scenes/menus/main_menu/`, and the project's own AGENTS.md updates with the move (the same-change doc mandate).

**User Intent / Original Prompt.** Dated 2026-12-07, this session: "none of the naming needs to remain the same across all resources and scripts. stop with the culting, it keeps causing you to generate trash." / "we do *NOT* want to cargo cult old code. We must switch to modern 4.x code practices." / "one of the mandates is to have the ported code be structured per maack template recommendations and requirements. restructuring to meet this is in scope." — with the defect statement from "the font sizes don't match between the 3.x donor and the 4.x project. look at the start game screen that shows the slots for a very obvious example of this."

## 2. Not Included

- Audio-architecture changes (the shell keeps its `SoundFx`/`Music` instance nodes and listener pattern; the template-controller conformance is the umbrella #48's ledger) — a functional redesign sequenced as its own future point.
- Font-resource deletions (files stay until #52; this part only stops referencing them).
- HUD surfaces (`ui/hud/` — #51, a disjoint tree sharing the retained `title-bar-style-box.tres` resource and the theme vocabulary).
- The flow script's behavior contract (#43 R-2's gamepad carry, #43 R-6/R-9's audio/fade lifecycle, both qualified to that record's requirement numbering) — only its path strings and scene references update.
- The two style-box content resources (`ui/menus/title-bar-style-box.tres`, `focus-bar-style-box.tres`) — retained (theme + HUD referents); any future move is future scope.
- Autoloads, `AppConfig`, and the vendored template base content — game-autoload names are a gameplay-corpus surface (the umbrella #48's ledger), and the addon is consumed, not modified.
- Backdrop PNG art content (`ui/backdrops/*.png`) and `ui/9patch/` — content resources, not scene structure.

## 3. Requirements

- R-1. The menu system's scenes and scripts SHALL live at `scenes/menus/<role>/` with colocated snake_case file names and PascalCase `class_name` declarations, replacing the `ui/menus/` code/scene tree: `scenes/menus/slot_select/{slot_select.tscn, slot_select.gd, game_slot_button.tscn, game_slot_button.gd}` (the button sourced from `nodes/SlotButtonNode.*`), `scenes/menus/how_to_play/{how_to_play.tscn, how_to_play.gd}`, `scenes/menus/about/{about_menu.tscn, about_menu.gd}`, `scenes/menus/options/{options_menu.tscn, options_menu.gd}`, `scenes/menus/menu_shell/{menu_shell.tscn, menu_shell.gd}` (sourced from `ui/menus/BaseMenu.*`) and `scenes/menus/menu_shell/backdrop.tscn` (sourced from `ui/backdrops/backdrop.tscn`), `scenes/menus/menu_swap_fade.{tscn, gd}`, and the entry's own subtree `scenes/menus/main_menu/{main_menu.tscn, main_menu_game_flow.gd}` (the flow script vacating `ui/menus/` to sit beside its scene). The `ui/menus/` directory SHALL end this part holding none of the moved code, scene, or script files (the retained style-box resources, the `logs/` artifact, and any PNG content excepted — the runner lifecycle owns the log).
- R-2. Every migrated text node SHALL state its style role via the #49 variation vocabulary (#48 R-2's pinned row set) and SHALL carry no `theme_override_fonts` and no `theme_override_font_sizes` rows: slot buttons (`SlotButton`), the Select/Erase hints and their donor `custom_fonts` siblings in About/HowToPlay/Options — the Exit/Scroll labels and the instruction labels — (`Prompt`, with their delivered per-node ink rows riding unchanged), menu titles including the template entry's `TitleLabel` node (`Title`), the About credit text (`Body`), and the menu family's `RichTextLabel` body (type rows — its `normal_font` row leaves the scene; it carries no size row today, which is the defect: the type row restores the donor 64).
- R-3. The transposed and defaulted values SHALL resolve to the donor art program, applied by the pairing rule (a donor site's font resource size is the site's value): the slot screen's ten slot buttons render at 64; About's sites render 48 (its 48-font site) and 64 (its two 64-font sites); HowToPlay's Exit renders 64 and its Scroll label renders 64; the RichTextLabel body renders 64; every other migrated site matches the donor value it replaced.
- R-4. The named stylebox bindings SHALL leave: the template entry title's `normal`-stylebox override (the `Title` variation owns that look — #49 R-3 carries the title-bar stylebox content), the entry's per-node `focus`-bar rows (the theme's `Button` `styles/focus` row serves the same affordance), and the `OptionsMenu` `Settings` title label's `theme_override_styles/normal` row (the `Title` variation's stylebox row owns that surface's look — its 128 size rides #49 R-3's `Title` pin; its font/size rows leave under R-2's menu-titles clause). The entry's and other migrated nodes' ink rows and empty-`StyleBox` rows stay. The entry's packed-scene exports (`how_to_play_packed_scene`, `options_packed_scene`, `credits_packed_scene`) and every other reference SHALL point at the migrated paths, and every moved scene binding the predecessor theme — `menu_shell` (sourced from `BaseMenu.tscn`) and the entry — SHALL re-point to `res://themes/game_theme.tres`.
- R-5. The shell's script SHALL shed its 3.x-eroded code: the `_find_presenting_main_menu` custom main-menu lookup, the `is StartMenu` special-case, and the zero-caller `_nav_to_start_menu` method SHALL leave (the framework's own sub-menu mechanics own presentation), the `class_name BaseMenu` declaration SHALL be renamed `GameMenuShell`, and every `BaseMenu` reference updated.
- R-6. The retired `StartMenu.tscn`/`StartMenu.gd` (with sidecars) SHALL be deleted, and every reference to it — the committed probe `test/P4WiredLoopProbe.gd` line 82, code comments, and any other surface the sweep finds — SHALL be updated or removed so zero references to the deleted paths remain repo-wide (outside store/docs history and engine-managed cache state).
- R-7. Every reference to the moved paths — `SceneLoader.load_scene` strings in the flow script, template exports, test/harness references, docs state (`mukunum-akisuwok-mayuk/AGENTS.md`'s flow-script path row and its flow-shape description) — SHALL be swept and updated in the same change; the moved scripts' `.uid` sidecars move with them and stay tracked (scene uids ride embedded in their file text — no `.tscn.uid` files exist or are produced; texture imports carry tracked `.import` sidecars, and none moves under this part) (gdmcp authoring; `scripts/run-tests.sh` the only test route).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The pinned target tree exists with exactly the R-1 files (including the main_menu subtree), snake_case, colocated, script sidecars tracked beside the moved scripts (scene uids embedded; texture `.import` sidecars tracked where they exist) | structural | `find mukunum-akisuwok-mayuk/scenes/menus -type f` output compared against the R-1 file list; grep for PascalCase scene file names under `scenes/menus/` returning none |
| SC-2 | The migrated scenes carry zero font/size carrier rows and zero wrapper-font references; the retained styling class (ink rows, empty-`StyleBox` rows, the RTL's empty normal/focus rows, and the three ProgressBar `styles/fill` rows binding `title-bar-style-box.tres`) stands, with zero `theme_override_styles/normal` rows binding that resource anywhere in the migrated scenes; the R-2 variation rows sit at their named nodes | structural | grep over `scenes/menus/` for `theme_override_fonts\|theme_override_font_sizes\|CherokeeHandone-` returning no rows; grep over `scenes/menus/` for `theme_override_styles/normal` rows binding `title-bar-style-box` returning no rows; grep for `title-bar-style-box` returning exactly the three `styles/fill` rows (all `OptionsMenu` ProgressBars) plus the theme-side file reference if any; grep for the `Prompt`/`Body`/`SlotButton`/`Title` variation rows at their R-2 nodes |
| SC-3 | The migrated sizes match R-3's values: live gdmcp read-backs (liveness-consistent) of the slot button = 64, entry title = 128, prompts = 64, About's pairing = 48/64/64, HowToPlay Exit/Scroll = 64, the RTL body = 64 | behavioral | executed editor-script probe listing each node's read-back size; empty output is a failed call |
| SC-4 | Zero references to `ui/menus/` scene/script paths and to `StartMenu` remain repo-wide outside store/history and engine-managed cache; swept surfaces: code, scenes, project rows, configs, docs state | structural | grep repo-wide (excluding `.godot/`, `reports/`, `.issues/`, and docs history) over `*.gd|*.tscn|project.godot|AGENTS.md` for `ui/menus/[^"']*.(tscn|gd)` and for `StartMenu` returning no rows; cache rows are transient engine state, not source references |
| SC-5 | The entry's title `normal` row, per-node `focus`-bar rows, and font rows are gone; the `OptionsMenu` `Settings` title's `normal` row and its font/size rows are gone; the re-point objects (`menu_shell.tscn`, `main_menu.tscn`) bind `game_theme` and no longer `menu-theme`; the entry's three packed-scene exports point at the migrated paths | structural | grep of `scenes/menus/main_menu/main_menu.tscn` for `theme_override_fonts\|theme_override_font_sizes\|focus-bar-style-box` and for `theme_override_styles/normal` binding `title-bar-style-box` (no rows); grep of `scenes/menus/options/options_menu.tscn` for `theme_override_fonts\|theme_override_font_sizes` and its Settings-title `theme_override_styles/normal` row (no rows; this scene carries no theme binding of its own — it inherits through `menu_shell`); grep of `scenes/menus/menu_shell/menu_shell.tscn` for `menu-theme` (no rows) and `game_theme` (rows present); grep of `scenes/menus/main_menu/main_menu.tscn` for `game_theme` + the three migrated export paths (rows present) |
| SC-6 | The menu flow runs on the chain: main menu opens, the slot select opens through `SceneLoader`, a sub-menu opens and closes back | behavioral | executed launch probe in a live engine session (the shell's presentation path driven through the framework), output listing the completed transitions; plus `scripts/run-tests.sh` green on the chain including its probe suite |
| SC-7 | The shell's modernization lands: `class_name GameMenuShell` exists; `BaseMenu`, `_find_presenting_main_menu`, the `is StartMenu` branch, and the shell's dead `_nav_to_start_menu` return zero rows in the migrated menu surfaces (`scenes/menus/`, `ui/menus/`); `ui/menus/` holds no `.gd`/`.tscn` files. `main/Main.gd`'s live `_nav_to_start_menu` (its own definition and callers, the #43 delivered fallback edges) is out of this gate's object | structural | grep over `scenes/menus/` + `ui/menus/` for `BaseMenu\|_find_presenting_main_menu\|_nav_to_start_menu\|is StartMenu` (no rows — the bare class name covers `extends BaseMenu` rows and type annotations; `main/Main.gd`'s live method sits outside these surfaces), and for `class_name GameMenuShell` (one row); `find mukunum-akisuwok-mayuk/ui/menus -name '*.gd' -o -name '*.tscn'` returning an empty set |
| SC-8 | The retained content state holds: both style-box files exist at their paths; the `OptionsMenu` ProgressBar's `fill` row references its file; the project's AGENTS.md carries the post-move flow-script path and no pre-move path | structural | file-existence checks on the two `.tres`; grep of `scenes/menus/options/options_menu.tscn` for the three `styles/fill` rows' references; grep of `mukunum-akisuwok-mayuk/AGENTS.md` for `ui/menus/main_menu_game_flow` (no rows) and for the new path (a row present) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #49 | Provides the theme of record, the variation rows, and the pinned vocabulary; its `Title`/`Button` rows own the stylebox content; this part's probes require the rows to exist live | pending (implement first) |
| #51 | Disjoint file trees, two shared seams: the retained `title-bar-style-box.tres` (this part's OptionsMenu ProgressBars + #51's HUD both reference it) and the theme binding re-point — the resource is retained by both parts' scopes | pending (parallel after #49) |
| #43 (delivered) | The takeover flow shape, the wrapper retirement, SceneLoader as the loader; the behavior contract this part preserves | satisfied |
| #46 (delivered) | The delivered chrome look preserved outside this part's named rows (the theme-owned content replaces the per-node rows by reference, not by appearance change) | satisfied |
| #48 | Umbrella record; ordering R-3 | satisfied |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-3, SC-8 |
| R-3 | SC-3 |
| R-4 | SC-5 |
| R-5 | SC-1, SC-7 |
| R-6 | SC-4, SC-7 |
| R-7 | SC-4, SC-6, SC-8 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Current trunk menu tree: `ui/menus/` file inventory (pairs, the non-colocated flow script, the entry's binding of it at `main_menu.tscn` line 4, the two style-box resources, `logs/`), `nodes/SlotButtonNode.*`, `ui/backdrops/backdrop.tscn` | code | mukunum-akisuwok-mayuk/{ui/menus,nodes,ui/backdrops,scenes/menus/main_menu} | read live 2026-12-08 |
| Current trunk per-node rows: `main_menu.tscn` (exports at lines 35–40, theme binding, TitleLabel rows, per-node normal/focus rows), `OptionsMenu.tscn` (Settings title-bar row + ProgressBar `fill` row, its font rows), `BaseMenu.tscn` (theme binding lines 4/16) | code | mukunum-akisuwok-mayuk/{scenes/menus/main_menu,ui/menus,ui/backdrops} | read live 2026-12-08 |
| Current trunk defaults/transpositions: slot buttons carry no size row (render 96), RTL carries no size row (render 96; donor renders 64), About 64/48 vs donor 48/64, HowToPlay Exit 48 vs donor 64; `default_font_size = 96` | code | mukunum-akisuwok-mayuk/{ui/menus,nodes,themes}/...; ../NumbersMaze.godot/ui/menus | read live 2026-12-08 |
| Shell's 3.x-eroded code: `_find_presenting_main_menu`, `is StartMenu`, `_nav_to_start_menu` (zero callers), `class_name BaseMenu` | code | mukunum-akisuwok-mayuk/ui/menus/BaseMenu.gd | read live 2026-12-08 |
| Retired `StartMenu` references incl. the probe | code + test | mukunum-akisuwok-mayuk/ui/menus/StartMenu.*; mukunum-akisuwok-mayuk/test/P4WiredLoopProbe.gd line 82 | read live 2026-12-08 |
| Project doc naming the flow-script path (the same-change doc mandate's object) | code | mukunum-akisuwok-mayuk/AGENTS.md line 36 | read live 2026-12-08 |
| Vendored template layout (scenes + colocated scripts; examples under scenes/) | vendored doc + code | addons/maaacks_game_template/docs/MainMenuSetup.md, examples/scenes/, base/nodes/menus/ | read live 2026-12-07 |
| Godot 4.7 skinning docs (local overrides least-preferred; type variations; project theme) | official docs | docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html | fetched live 2026-12-07 |
| #43 delivered spec (takeover shape; wrapper retirement) | store spec | .issues/43/spec.md | read live 2026-12-07 |

## 8. Cost Frame

Per-SC verification economics:

- SC-1 (target-tree inventory): acting costs two find/grep sweeps (seconds); skipping it risks a partial move shipping with split-brain structure — scenes half-moved, `ui/menus/` half-occupied — that every later surface inherits.
- SC-2 (row-removal greps): acting costs a grep pass (seconds); skipping it lets a transposed, defaulted, or duplicated per-node row survive unseen — the exact defect class this part fixes.
- SC-3 (effective-size read-backs): acting costs one launcher-session probe (minutes); skipping it means sizes verified as text only — the transposition class was invisible until rendered truth was checked.
- SC-4 (reference sweep): acting costs a repo-wide grep (seconds); skipping it strands a moved-path reference until a run-time error surfaces it.
- SC-5 (entry + options per-node rows): acting costs a scoped grep (seconds); skipping it leaves chrome half-migrated — theme rows plus surviving overrides fighting.
- SC-6 (flow probe + suite): acting costs one engine session plus one suite run (tens of minutes); skipping it leaves the flow's packed-scene retargeting — where silent breakage hides — unverified.
- SC-7 (shell modernization + emptiness): acting costs two greps and one find (seconds); skipping it leaves 3.x-eroded naming and dead methods in the class hierarchy while files have moved — the residue the mandate dies.
- SC-8 (retained-state + doc state): acting costs file checks and two greps (seconds); skipping it risks silently deleting a resource two surfaces reference, or shipping a project doc whose paths lie.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The committed probe references the deleted `StartMenu` path at run time | The probe's updated route asserts the current flow instead (slot select / framework path); the suite stays green | R-6; SC-4 + SC-6 |
| A reference surface the R-7 list missed emerges after the move (e.g. an export string in project.godot) | The repo-wide grep gate (SC-4) names it; it is fixed inside this part before its gates close | SC-4's sweep is the completeness instrument |
| The template's example layer expects the sub-menu scene shape the moved scenes must satisfy (`sub_menu` contract) | The migrated scenes keep their shell ancestry (`GameMenuShell` instances), so the framework's mechanics keep working | SC-6's flow probe exercises open/close both directions |
| A moved file's uid references resolve against stale importer state | The headless import regenerates cache state; cache is transient engine state, not a source reference | SC-4's exclusion clause; #34's import lifecycle |
| The theme's embedded/referenced stylebox content and the retained `.tres` file's content drift | The single-source rule: the theme owns the entry look via #49's rows; the HUD and ProgressBar rows reference the file — divergence shows in #52's captures and is a finding there | Umbrella R-5 routes it; #52's capture gate |
| `ui/menus/logs/` holds a stale godot.log from a past session | The runner's lifecycle owns it; it does not block the tree migration | Excluded from the gates; not migrated (#34's reports policy) |

## 10. Completion gate

Every success criterion above passes before this part is complete; partial implementation is not permitted.
