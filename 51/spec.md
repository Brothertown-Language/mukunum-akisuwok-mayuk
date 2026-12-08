# [SPEC] Part 3 — the HUD migrated onto the variation system: template layout, zero per-node font rows, the delivered outline look carried as theme rows

## 1. Intent and Executive Summary

**Problem Statement.** The in-game HUD (`ui/hud/PlayerHud.tscn/.gd`) is the last text surface still riding per-node font rows: nine text sites each carry `theme_override_fonts` + `theme_override_font_sizes` (+ three carrying outline color/size pairs), referencing the per-size wrapper font resources, and the scene binds the predecessor theme by path. Its file layout is donor-shaped (PascalCase scene name, script beside scene at the donor path) and — like the menu family — it sits outside the template's `scenes/` layout this point's batch moves the presentation surfaces onto, its styling riding entirely outside the variation system.

**Root Cause / Motivation.** The HUD was converted donor-structure-first like the rest of the family; #46 delivered its outline values as per-node overrides (SC-13) and its theme binding (SC-14), both being the correct delivered look in the wrong mechanism. The developer's 2026-12-07 mandate applies uniformly: the variation system owns sizes/outlines/colors, naming and layout are free, no per-node font rows.

**Approach Chosen.** The HUD moves to `scenes/hud/player_hud.tscn/gd` (snake_case files, `class_name PlayerHud` retained, the script colocated), every text node states its variation role — TL and Challenge become `HudHeader`, Score becomes `HudScore`, Paused becomes `HudOverlay`, the five instruction labels become `Body` — every per-node font/size/outline row leaves the scene, and the theme binding re-points to `res://themes/game_theme.tres`. No behavior changes: node names, signals, and the script's contract remain as delivered.

**Alternatives Considered & Why Discarded.**
- *Leave the HUD's per-node rows and migrate only menus* — discarded: the variation system's value collapses if surfaces keep their per-node overrides; the mandate is uniform.
- *Keep the donor path `ui/hud/`* — discarded: the donor tree name is 3.x residue; the template layout holds game scenes under `scenes/`, and the restructure is in scope by mandate.
- *Restore the 3.x resource outline numbers (3 at size 64, 4 at size 96; the 128 variant carries no outline row and renders none) as variation values* — discarded: #46's dev-review tuning (10/12/10) is the delivered rendered-match art data; the 3.x resource numbers are renderer-era values.

**Key Design Decisions.** The HUD's outline look lives in the `HudHeader`/`HudScore` variation rows as the values #46 delivered (10/12/10); `HudOverlay` carries size only, matching the Paused node's delivered state (no outline rows on trunk); the five instruction labels merge into `Body` (black 48, identical appearance). Node paths inside the HUD scene stay stable so signal wiring and tests stay valid.

**User Intent / Original Prompt.** Dated 2026-12-07, this session: "we do *NOT* want to cargo cult old code… modern 4.x code practices." / "none of the naming needs to remain the same across all resources and scripts." / "one of the mandates is… structured per maack template recommendations and requirements. restructuring to meet this is in scope." — with the defect statement from "the font sizes don't match between the 3.x donor and the 4.x project."

## 2. Not Included

- HUD behavior/signal contracts and node structure — styling and location only.
- Font-resource deletions (files stay until #52; this part only stops referencing them).
- The HUD-local `ui/hud/PlayerHud-StyleBoxFlat.tres`'s deletion (unreferenced on trunk — dead conversion residue) — its disposition rides #52's dead-file set (that record's R-1, verified); this part deletes nothing and only notes the routing.
- The `PlayerHud`'s theme's predecessor file's deletion (`menu-theme.tres` — #52).
- In-game capture parity — #52's assembly suite captures the HUD in its game context.

## 3. Requirements

- R-1. The HUD's scene and script SHALL live at `scenes/hud/player_hud.tscn` and `scenes/hud/player_hud.gd` (snake_case, colocated; the `PlayerHud` class declaration retained), with its script's `.uid` sidecar moving in the same change (scene uids ride embedded in the file text; no `.tscn.uid` files exist or are produced) (gdmcp authoring; `scripts/run-tests.sh` the only test route).
- R-2. The HUD's text nodes SHALL carry zero `theme_override_fonts`, `theme_override_font_sizes`, and `theme_override_colors` rows (outline colors and the instruction labels' per-node ink rows alike — the variations carry the values: black ink on `Body` from #49 R-3, the outlines on `HudHeader`/`HudScore`), and zero `theme_override_constants/outline_size` rows: TL and Challenge state `HudHeader`, Score states `HudScore`, Paused states `HudOverlay`, the five instruction labels state `Body`.
- R-3. The HUD's themed surface — its `Control` node's `theme` binding row (the root `CanvasLayer` carries no theme surface in Godot 4; on trunk the binding sits on the `Control` child) — SHALL re-point to `res://themes/game_theme.tres`.
- R-4. The HUD's retained non-font styling state SHALL stand: the Paused label's `theme_override_styles/normal` row keeps binding `res://ui/menus/title-bar-style-box.tres` (the delivered panel look — the same retained content resource #50's OptionsMenu ProgressBars reference), and the `VSeparator_1/2/3` nodes' `theme_override_styles/separator` rows keep binding the scene-local empty stylebox (the delivered separator geometry). The HUD-local `PlayerHud-StyleBoxFlat.tres` is unreferenced on trunk (verified repo-wide) — dead conversion residue: its deletion rides #52's dead-file set with this part's scope noting it.
- R-5. The rendered HUD look SHALL be preserved outside this part's mechanism change: the effective sizes and outlines the nodes resolve SHALL equal the delivered values (TL 64/outline 10, Score 96/outline 12, Challenge 64/outline 10, Paused 128/no outline, instructions 48/no outline), read back through the engine's lookup under the liveness discipline, with no node-path or signal-wiring changes.
- R-6. Every reference to the old HUD paths (`ui/hud/PlayerHud`) repo-wide — scripts, scenes, tests, project rows — SHALL sweep to the new path; zero references to the old paths remain repo-wide outside store/history surfaces.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The pinned files exist at `scenes/hud/player_hud.tscn/.gd` (+ the script's `.uid` sidecar; scene uids ride embedded), with the `Control` node's `theme` binding row pointing at `res://themes/game_theme.tres` and no `menu-theme` row; the HUD scene/script tree vacates `ui/hud/` | structural | `find mukunum-akisuwok-mayuk/scenes/hud -type f`; the binding check as the two-step ext-id resolution (extract the `game_theme` ext id from the scene's `ext_resource` row, then match the `theme = ExtResource("<id>")` row on the `Control` node) with no `menu-theme` ext id or binding row remaining; `find mukunum-akisuwok-mayuk/ui/hud -name 'PlayerHud.tscn' -o -name 'PlayerHud.gd*'` returning an empty set |
| SC-2 | The migrated scene carries zero per-node font/size/outline rows, zero wrapper-font references (node rows and `ext_resource` path rows alike), and states the R-2 variation roles at the named nodes; the R-4 retained rows stand | structural | grep of `scenes/hud/player_hud.tscn` for `theme_override_fonts\|theme_override_font_sizes\|theme_override_colors\|outline_size\|CherokeeHandone-` (no rows — the CherokeeHandone token hits node rows and the `ext_resource` path rows alike); grep for each `theme_type_variation` (rows at TL, Challenge, Score, Paused, Instructions_1..5); the retained Paused `theme_override_styles/normal` row via the two-step ext-id resolution (extract the `title-bar-style-box` ext id from the scene's `ext_resource` row — binding rows carry `ExtResource("N")`, the path literal lives only on the ext row — then match binding rows against that id: one row, the Paused `theme_override_styles/normal`) | ; grep for the three `theme_override_styles/separator` rows on `VSeparator_1/2/3` binding the scene-local `StyleBoxEmpty` sub-resource — rows present and the scene-local sub-resource definition unchanged
| SC-3 | In a live gdmcp session, each text node's effective size and outline read back at the R-5 delivered values through the engine lookup (liveness-consistent) | behavioral | executed editor-script probe listing each node's read-back size/outline; empty output is a failed call |
| SC-4 | Zero references to the old HUD paths remain repo-wide (outside store/history and engine-managed cache), across code, scenes, project rows, configs, and the checker scripts | structural | repo-wide grep (excluding `.godot/`, `reports/`, `.issues/`) for `ui/hud/PlayerHud` over `*.gd|*.tscn|*.py|project.godot` returning no rows; a checker-sweep targeting the batch's old-path token forms — grep of `scripts/check_p4_presentation.py` for `ui/hud`, for `"ui" / "hud"`, for `ui/menus/`, and for `StartMenu` (no rows after the sweep; the updated checker carries the new paths' forms — the HUD forms from this part and the menu forms from #50 — and the router map keys read the live trees), so the checker's coverage rides the post-batch layout |
| SC-5 | The committed gdUnit suite runs green on the chain carrying this part | behavioral | `bash scripts/run-tests.sh` from the repo root; zero failing tests in the report |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #49 | Provides the variations and the theme binding target; the probes require the rows live | pending (implement first) |
| #46 (delivered) | The delivered HUD outline values (10/12/10) and chrome this part carries as theme rows | satisfied |
| #48 | Umbrella record; ordering | satisfied |
| #50 | Disjoint code/scene trees; two named seams — the shared `game_theme.tres` vocabulary, and the retained `ui/menus/title-bar-style-box.tres` resource the HUD's Paused label references (retained by both parts' scopes) | pending (implement second, immediately before this part — the serialized batch order; this part's pass carries the shared checker surface's full update) |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-3 |
| R-3 | SC-1, SC-5 |
| R-4 | SC-2 |
| R-5 | SC-3, SC-5 |
| R-6 | SC-4 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Current trunk HUD (nine per-node text sites; outline rows 52–53, 60–61, 82–83; size rows; donor-path layout) | code | mukunum-akisuwok-mayuk/ui/hud/PlayerHud.tscn | read live 2026-12-07 |
| The trunk HUD's binding placement: `theme = ExtResource("2_qhbjo")` (menu-theme) sits on the `Control` child (line 35, node declared 28 — the `CanvasLayer` root carries only the script); the wrapper-font `ext_resource` rows 6, 7, 9, 10 (line 8 is the `audio/SoundFx.tscn` row — not a wrapper font) and the Paused's anchor row at line 246 | code | mukunum-akisuwok-mayuk/ui/hud/PlayerHud.tscn | read live 2026-12-08 |
| #46 delivered spec (SC-13 outline tuning, SC-14 theme carry) | store spec | .issues/46/spec.md | read live 2026-12-07 |
| #49 (the variation values + theme path this part consumes — the value table single-sources there) | store spec | .issues/49/spec.md | read live 2026-12-08 |
| Godot 4.7 skinning docs (type variations; local-override discipline) | official docs | docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html | fetched live 2026-12-07 |
| The checker script's path construction: literal old-path rows and the segment-built resolver (`PROJECT / "ui" / "hud" / "PlayerHud.gd"`) — the segment-form sweep's load-bearing ground | code | mukunum-akisuwok-mayuk/scripts/check_p4_presentation.py (lines 32/33/71 literal; 67 segment) | read live 2026-12-08 |
| The HUD-local `PlayerHud-StyleBoxFlat.tres` unreferenced-on-trunk sweep (the R-4 deletion-routing ground) | code sweep | repo-wide grep for the file stem across project surfaces (only cache/store rows outside the file) | grep live 2026-12-08 |
| #50 (the shared style-box seam both parts retain; the ProgressBar fill rows + the HUD's Paused row reference the same resource) | store spec | .issues/50/spec.md | read live 2026-12-08 |
| Donor HUD (font roles per site: TL/Challenge 64-outlined, Score 96-outlined, Paused 128, instructions 48) | code (read-only sibling) | ../NumbersMaze.godot/ui/hud/PlayerHud.tscn | read live 2026-12-07 |

## 8. Cost Frame

Per-SC verification economics:

- SC-1 (tree + binding gates): acting costs a find, two greps, and one find-emptiness check (seconds); skipping it risks a scene carrying a stale or absent theme binding — the batch's central mechanism — passing unobserved.
- SC-2 (row-removal greps + retained row): acting costs a grep pass (seconds); skipping it lets a per-node font/size/ink row or a missing variation row survive unseen — the exact defect class this part fixes.
- SC-3 (effective-value read-backs): acting costs one launcher-session probe (minutes); skipping it means the delivered outline/size look verified as text only — the delivered values were established by rendered review, and text can lie.
- SC-4 (reference sweep): acting costs two greps (seconds); skipping it strands an old-path reference until a run-time or checker-run error surfaces it — the checker's resolver crashing is the discovered-late shape.
- SC-5 (binding + suite): acting costs one grep (in SC-1) plus one suite run (minutes); skipping the run lets a HUD regression into the committed suite pass unobserved.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The HUD scene's internal node paths change during migration and a signal or test loses its target | Node paths inside the scene stay stable by design; the probe asserts read-backs at the same node paths | R-5's no-node-path-change clause; SC-3 |
| The HudOverlay node's delivered state carries no outline and the donor's 128-variant resource likewise carries no outline row | No donor-vs-delivered outline delta exists for this node; parity is exact | R-5's delivered-value statement; #52's parity record (no accepted-delta row needed for this site) |
| A reference surface the sweep missed resolves the old path at run time | SC-4's repo-wide grep names it; fixed inside this part before gates close | SC-4 |

## 10. Completion gate

Every success criterion above passes before this part is complete; partial implementation is not permitted.

---

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
