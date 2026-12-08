# [SPEC] Part 2 — the menu family restructured onto the template layout; every game menu surface migrated onto the variation system

## 1. Intent and Executive Summary

**Problem Statement.** The game-owned menu system lives in donor-shaped structure: `ui/menus/` holds PascalCase 3.x-named files (`SelectGameSlot`, `BaseMenu`, `HowToPlay`, `AboutMenu`, `OptionsMenu`, `StartMenu`, `menu_swap_fade`) with scripts not colocated with their scenes, while the template's own layout convention (which `scenes/menus/main_menu/` already follows) holds game scenes with colocated snake_case scripts under `scenes/`. Its text surfaces ride per-node `theme_override_fonts`/`theme_override_font_sizes` rows — several transposed (About's pair rendered 64/48 where the donor renders 48/64; HowToPlay's Exit at 48 where the donor renders 64) and the slot screen carrying none, so its ten slot buttons render at the theme default 96 where the donor rendered 64. The template entry's title carries its own font-reference override plus per-node `normal`/`focus` stylebox rows despite the project theme being global. The shell carries 3.x-eroded discovery (`_find_presenting_main_menu`, an `is StartMenu` special-case naming a class whose scene the flow retired), and the retired `StartMenu` files remain in the tree with a live reference from the committed probe.

**Root Cause / Motivation.** The menu family was converted file-for-file from the donor (`ui/menus/*` shape preserved), and the styling migration applied sizes site-by-site by hand — the transcription errors and omissions are that pass's residue. The developer's 2026-12-07 mandates: maaacks-template structural conformance with restructuring in scope, naming free across all resources and scripts, no per-node font overrides under the variation system, and dead 3.x-structure code deleted rather than maintained.

**Approach Chosen.** The menu system's scenes and scripts move from `ui/menus/` into the template-conforming `scenes/menus/<role>/` subdirectories with colocated snake_case scripts and PascalCase `class_name` declarations; every migrated text node states its style role via the pinned theme variations (`game_theme.tres` vocabulary, #49); the template entry's title and per-node stylebox rows migrate to the theme rows; the shell reshapes onto the framework's sub-menu mechanics (its own main-menu discovery and the `is StartMenu` branch deleted with it); the retired `StartMenu` files are deleted and every referencing surface (including the committed probe) updated; `SceneLoader` path strings and packed-scene exports update to the new layout.

**Alternatives Considered & Why Discarded.**
- *Keep the `ui/menus/` shape and only re-style* — discarded: the structural divergence is half the problem statement; styling-only leaves the mandate unmet.
- *Delete the whole `ui/menus/` family for template equivalents* — discarded (#43's ground): the family carries game-specific content and behavior the template does not ship; it restructures onto the template layout, not into template scenes.
- *Migrate only the flow-active scenes and leave `StartMenu` files in place* — discarded: dead 3.x-structure code is deleted, not parked; its references (probe, shell special-case) go with it.
- *Keep the transposed About/HowToPlay values as rendered fact* — discarded: the donor art values (48/64) are the art program; the transcription errors are the defect this point exists to fix, and the developer's display-parity contract rides the art values.

**Key Design Decisions.** Target layout pinned as `scenes/menus/<role>/` with role directories `slot_select`, `how_to_play`, `about`, `options`, `menu_shell`; the slot row button lives inside the `slot_select` directory as `game_slot_button.*`; the shell class becomes `GameMenuShell`; `menu_swap_fade` moves with the family into `scenes/menus/`. Pure content art (`ui/backdrops/`, `ui/9patch/`) stays where it is — content resources, not scene structure. The focus-bar affordance becomes the theme's `Button` focus row; the per-node rows leave `main_menu.tscn`.

**User Intent / Original Prompt.** Dated 2026-12-07, this session: "none of the naming needs to remain the same across all resources and scripts. stop with the culting, it keeps causing you to generate trash." / "we do *NOT* want to cargo cult old code… switch to modern 4.x code practices." / "one of the mandates is to have the ported code be structured per maack template recommendations and requirements. restructuring to meet this is in scope." — with the defect statement from "the font sizes don't match… the start game screen that shows the slots for a very obvious example."

## 2. Not Included

- Audio-architecture changes (the shell keeps its `SoundFx`/`Music` instance nodes and listener pattern this part; the template-controller conformance is the ledger).
- Font-resource deletions (files stay until #52; this part only stops referencing them).
- HUD surfaces (`ui/hud/` — #51, a disjoint tree sharing only the two retained style-box resources and the theme vocabulary).
- `scenes/menus/main_menu/main_menu_game_flow.gd`'s behavior contract (R-2's gamepad carry, R-6/R-9's audio/fade lifecycle) — only its path strings and scene references update.
- Autoloads, `AppConfig`, and the vendored template base content — game-autoload names are a gameplay-corpus surface (the ledger), and the addon is consumed, not modified.

## 3. Requirements

- R-1. The menu system's scenes and scripts SHALL live at `scenes/menus/<role>/` with colocated snake_case file names and PascalCase `class_name` declarations, replacing the `ui/menus/` code/scene tree: `scenes/menus/slot_select/{slot_select.tscn, slot_select.gd, game_slot_button.tscn, game_slot_button.gd}`, `scenes/menus/how_to_play/{how_to_play.tscn, how_to_play.gd}`, `scenes/menus/about/{about_menu.tscn, about_menu.gd}`, `scenes/menus/options/{options_menu.tscn, options_menu.gd}`, `scenes/menus/menu_shell/{menu_shell.tscn, menu_shell.gd, backdrop.tscn}`, and `scenes/menus/menu_swap_fade.{tscn, gd}`. The `ui/menus/` directory SHALL end this part empty of code and scene files (its `logs/` artifact, if present, follows the runner's own lifecycle) and shall not remain as a script/scene tree.
- R-2. Every migrated text node SHALL state its style role via the #49 variation vocabulary and SHALL carry no `theme_override_fonts` and no `theme_override_font_sizes` rows: slot buttons (`SlotButton`), the Select/Erase hints and their donor siblings (`Prompt`), menu titles including the template entry's `TitleLabel` node (`Title`), the About credit text (`Body`), and the menu family's `RichTextLabel` body (type rows — its `normal_font` override, size, and `default_color` rows leave the scene). The migrated scenes' retained non-font styling state is explicit: the `OptionsMenu` ProgressBar's `theme_override_styles/fill` row keeps pointing at `res://ui/menus/title-bar-style-box.tres` (a scene-local widget style over a retained content resource), and the two style-box resources (`title-bar-style-box.tres`, `focus-bar-style-box.tres`) are retained content resources — the theme owns their content for the `Title`/`Button` rows and the HUD (a #51 surface) still references the file; they are neither moved nor deleted by this part.
- R-3. The transposed and defaulted values SHALL resolve to the donor art program: the slot screen's ten slot buttons render at the `SlotButton` value (64); About's paired sites render 48 (credit text) and 64 (title-adjacent label, donor site order), matching the donor's `custom_fonts` pairing (48-font site → 48; 64-font sites → 64); HowToPlay's Exit renders 64 and its Scroll label 64; every migrated size otherwise matches the donor value it replaced.
- R-4. The template entry's per-node styling rows SHALL leave `main_menu.tscn`: the title's font/size/`normal`-stylebox overrides (the `Title` variation owns them — R-4 of #49 carries the stylebox content) and the per-node `focus`-bar stylebox rows (the theme's `Button` `styles/focus` row owns them); the `OptionsMenu`' `Settings` title label's `theme_override_styles/normal` row SHALL also leave (the `Title` variation's stylebox row owns that surface's look, matching its 128 size); its packed-scene exports (`how_to_play_packed_scene`, `options_packed_scene`, `credits_packed_scene`) and every other reference SHALL point at the migrated paths, and its theme binding SHALL re-point to `res://themes/game_theme.tres`.
- R-5. The shell's script SHALL shed its 3.x-eroded discovery: the `_find_presenting_main_menu` custom main-menu lookup and the `is StartMenu` special-case SHALL leave (the framework's own sub-menu mechanics own presentation), the `class_name BaseMenu` declaration SHALL be renamed `GameMenuShell`, and every `BaseMenu` reference updated.
- R-6. The retired `StartMenu.tscn`/`StartMenu.gd` (with sidecars) SHALL be deleted, and every reference to it — the committed probe `test/P4WiredLoopProbe.gd` line 82, code comments, and any other surface the sweep finds — SHALL be updated or removed so zero references to the deleted paths remain repo-wide.
- R-7. Every reference to the migrated paths — `SceneLoader.load_scene` strings in the flow script, `PackedScenes`/`consts`-adjacent lookups, template exports, test/harness references — SHALL be swept and updated; the migrated scenes' `.uid` sidecars move with them in the same change (gdmcp authoring; `scripts/run-tests.sh` the only test route).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The pinned target tree exists with exactly the R-1 files (including the main_menu subtree), snake_case, colocated | structural | `find mukunum-akisuwok-mayuk/scenes/menus -type f` output compared against the R-1 file list |
| SC-2 | Zero `theme_override_fonts` and zero `theme_override_font_sizes` rows remain in any migrated scene; zero references to the deleted font wrapper resources remain in any migrated scene | structural | grep over `scenes/menus/` for `theme_override_fonts\|theme_override_font_sizes\|CherokeeHandone-` returning no rows |
| SC-3 | Every migrated node's style role resolves: in a live gdmcp session, the slot button's effective `font_size` = 64, the title = 128, prompts = 64, the About pair = 48/64, the RTL body = 64 — read back through the engine's lookup (liveness-consistent), per R-3 | behavioral | executed editor-script probe listing each node's read-back size; empty output is a failed call |
| SC-4 | Zero references to `ui/menus/` scene/script paths and to `StartMenu` remain repo-wide (outside store/docs history) — moved paths, probe, comments, packed-scene exports all swept; resource-path references to `ui/menus/*.tres` are out of this gate's object (the retained style-box resources) | structural | grep repo-wide for `ui/menus/[^"']*\.(tscn|gd)` and for `StartMenu` over `*.gd|*.tscn|*.cfg|project.godot` returning no rows |
| SC-5 | The template entry's per-node `normal`/`focus` stylebox rows and font rows are gone; its theme binding and three packed-scene exports point at the R-4 targets | structural | grep of `scenes/menus/main_menu/main_menu.tscn` for `theme_override_styles|theme_override_fonts|title-bar-style-box|focus-bar-style-box|menu-theme` returning no rows; grep for `game_theme` + the three migrated packed-scene paths returning rows |
| SC-6 | The menu flow runs on the chain: main menu opens, the slot select opens through `SceneLoader`, a sub-menu opens and closes back | behavioral | executed launch probe in a live engine session (the shell's presentation path driven through the framework), output listing the completed transitions; plus `scripts/run-tests.sh` green on the chain including its probe suite |
| SC-7 | The shell's rename lands: `class_name GameMenuShell` exists, `BaseMenu` and `_find_presenting_main_menu` return zero rows repo-wide (outside store/history); `ui/menus/` holds no `.gd`/`.tscn` files (its `logs/` artifact follows the runner lifecycle) | structural | grep repo-wide for `class_name BaseMenu\|_find_presenting_main_menu` (no rows), for `class_name GameMenuShell` (one row); `find mukunum-akisuwok-mayuk/ui/menus -name '*.gd' -o -name '*.tscn'` returns an empty set |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #49 | Provides the theme of record, the variation rows, and the pinned vocabulary; its `Title`/`Button` rows own the stylebox content; this part's probes require the rows to exist live | pending (implement first) |
| #51 | Disjoint file trees, two shared seams: the retained `title-bar-style-box.tres` (this part's OptionsMenu ProgressBar + #51's HUD both reference it) and the theme binding re-point — the resource is retained by both parts' scopes | pending |
| #43 (delivered) | The takeover flow shape, the wrapper retirement, SceneLoader as the loader | satisfied |
| #46 (delivered) | The delivered chrome look preserved outside this part's named rows | satisfied |
| #48 | Umbrella record; ordering R-3 | satisfied |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-3 |
| R-3 | SC-3 |
| R-4 | SC-5 |
| R-5 | SC-1, SC-4, SC-7 |
| R-6 | SC-4 |
| R-7 | SC-4, SC-6 |
| (retained styling state; R-2) | SC-2, SC-5 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Vendored template layout (scenes + colocated scripts; examples under scenes/) | vendored doc + code | addons/maaacks_game_template/docs/MainMenuSetup.md, examples/scenes/, base/nodes/menus/ | read live 2026-12-07 |
| Current trunk menu tree (ui/menus file set, base-menu discovery, template entry ext_resources + packed-scene exports at lines 35–40) | code | mukunum-akisuwok-mayuk/{ui/menus,scenes/menus} | read live 2026-12-07 |
| Donor art program (per-site font sizes/roles: slot 64, title 128, prompts 64, About 48/64 pairing, HowToPlay 64/RTL 64) | code (read-only sibling) | ../NumbersMaze.godot/{ui/menus,nodes} | read live 2026-12-07 |
| #43 delivered spec (takeover shape; wrapper retirement; R-8 dead save machinery) | store spec | .issues/43/spec.md | read live 2026-12-07 |
| Godot 4.7 skinning docs (local overrides as least-preferred; type variations; project theme) | official docs | docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html | fetched live 2026-12-07 |

## 8. Cost Frame

Per-SC verification economics:

- SC-1 (target-tree inventory): acting costs two find/grep sweeps (seconds); skipping it risks a partial move shipping with split-brain structure — scenes half-moved, `ui/menus/` half-occupied — that every later surface inherits.
- SC-2 (row-removal greps): acting costs a grep pass (seconds); skipping it lets a transposed, defaulted, or duplicated per-node row survive unseen — the exact defect class this part fixes.
- SC-3 (effective-size read-backs): acting costs one launcher-session probe (minutes); skipping it means sizes verified as text only — the transposition class was invisible until rendered truth was checked.
- SC-4 (reference sweep): acting costs a repo-wide grep (seconds); skipping it strands a moved-path reference until a run-time error surfaces it.
- SC-5 (entry per-node rows gone): acting costs one grep (seconds); skipping it leaves the entry's chrome half-migrated — theme rows plus surviving overrides fighting.
- SC-6 (flow probe + suite): acting costs one engine session plus one suite run (tens of minutes); skipping it leaves the flow's packed-scene retargeting — where silent breakage hides — unverified.
- SC-7 (shell rename + emptiness): acting costs two greps and one find (seconds); skipping it leaves 3.x-eroded naming in the class hierarchy while files have moved — the residue the mandate dies.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The committed probe references the deleted `StartMenu` path at run time | The probe's updated route asserts the current flow instead (slot select / framework path); the suite stays green | R-6; SC-4 + SC-6 |
| A reference surface the R-7 list missed emerges after the move (e.g. an export string in project.godot) | The repo-wide grep gate (SC-4) names it; it is fixed inside this part before its gates close | SC-4's sweep is the completeness instrument |
| The template's own example layer expects a sub-menu scene shape the moved scenes must satisfy (`sub_menu` contract) | The migrated scenes keep their shell ancestry (`GameMenuShell` instances), so the framework's mechanics keep working | SC-6's flow probe exercises open/close both directions |
| `ui/menus/logs/` holds a stale godot.log from a past session | The runner's lifecycle owns it; it does not block the tree migration and follows the reports policy (#34) | Excluded from the gates; not migrated |

## 10. Completion gate

Every success criterion above passes before this part is complete; partial implementation is not permitted.

---

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
