# [SPEC] Part 1 — font consolidation and the theme of record: one font resource, the type-variation system, the rebuilt theme

## 1. Intent and Executive Summary

**Problem Statement.** The single typeface is described by eleven files on the 4.x trunk — eight wrapper `.tres` resources (seven per-size `fonts/CherokeeHandone-*.tres` wrappers plus the `fonts/data/CherokeeHandone-data.tres` indirection) and two `.ttf` copies (the imported `fonts/data/CherokeeHandone.ttf` with its `.import` sidecar, and an unreferenced duplicate at `assets/fonts/CherokeeHandone.ttf`) — because 3.x `DynamicFont` resources each baked one size and the port preserved the per-size-file shape while dropping what 4.x fonts cannot carry. Sizes therefore have neither a home in the font resources (where they rode in 3.x) nor a systematic home in the theme (which carries only the default pair). The theme file itself still carries the converted 3.x editor-derivative row families the converted donor's theme left behind — `Editor*`, `GraphEdit*`, `GraphNode*`, `GraphEditMinimap`, `FileDialog`, `ProjectSettingsEditor`, and the 3.x-only `ToolButton` class — none consumed by any surface of the shipped project. Nothing about this shape is a 4.x idiom: in 4.x the font contains every rendering setting except size, and size, color, and outline live in theme items.

**Root Cause / Motivation.** P4 (#33) treated the 3.x DynamicFont `.tres` resources as non-portable and rebuilt them as same-glyph `FontFile` wrappers, without a size-reinstallation pass (the sizes became site-scattered per-node overrides, applied inconsistently); #46 delivered the default sizing carrier (`default_font`/`default_font_size`) but not a role-level system. The developer's 2026-12-07 mandate: modern 4.x practice — one font resource, styling in the theme, naming free, display parity through that idiom with minor pixel deltas accepted.

**Approach Chosen.** A rebuilt theme of record at `res://themes/game_theme.tres` — the existing file's functional row families preserved (only families with zero consumers in the shipped project removed), plus the design's row set: default font/size pair, the seven role type variations, the `RichTextLabel` type rows, and the `Button` focus style row — created from the typeface's single imported `.ttf` resource, renamed to `fonts/cherokee_handone.ttf` with its `.import` sidecar. The project setting `gui/theme/custom` re-points to the new file. The existing `themes/menu-theme.tres`, the 8 wrapper `.tres` resources, the `fonts/data/` wrapper, and the unreferenced `assets/fonts/` duplicate stay in place untouched at this part. The remaining reference classes at this part's chain state are: scene bindings (owned by #50/#51), the predecessor theme's own rows (`menu-theme.tres` binds the `-96` wrapper through its `WindowDialog` row), and wrapper→`CherokeeHandone-data.tres` internal rows — every reference holder stays whole until #52 deletes them as a set, so no intermediate chain state dangles.

**Alternatives Considered & Why Discarded.**
- *Keep `menu-theme.tres` as the theme of record and edit it in place* — discarded on naming grounds the developer freed: the file's name describes only menus while the rebuilt theme serves the HUD and the project-wide fallback; the rename is part of the modern shape, and the re-point cost is exactly this part's one setting row.
- *Per-node size overrides matching the donor (the discarded "Option A")* — discarded by developer directive: it re-entrenches the 3.x mechanism per node and repeats per future site.
- *`LabelSettings` resources per HUD label* — discarded: a second styling system split from the theme, no `Button` coverage, and the corpus's styling consistency dies.
- *Re-carrying the 3.x `extra_spacing_*` spacing compensations via `FontVariation`* — discarded: they compensate the 3.x DynamicFont renderer that no longer exists; the developer accepted the resulting minor pixel deltas as in scope (capability exists on `FontVariation` if a future design ever needs it — documented, not used).
- *Removing residue families by an enumerated blacklist* — discarded: it is whack-a-mole against the grep; the consumer rule ("a row family carries only when some shipped surface consumes its control type") covers every current and future residue case in one decidable rule, verified per carried family.

**Key Design Decisions.** Role-first variation names over pixel-spelled names (roles survive content churn); HUD outline values pinned to #46's delivered rendered-match values (`HudHeader` 10, `HudScore` 12, and `HudOverlay` carrying size only, matching its delivered rendered state) rather than the 3.x resource outline numbers; `Button`'s focus style row in the theme (the game's focus affordance becomes uniform across the app's single menu system — a small delivered-look delta across template chrome, accepted and captured by #52); `RichTextLabel` covered by a type row rather than a variation (one site in the corpus); the imported `.ttf` renamed to the snake_case style-guide form with its sidecar, ending the `fonts/data/` indirection's file layout.

**User Intent / Original Prompt.** Dated 2026-12-07, this session: "we do *NOT* want to cargo cult old code. We must switch to modern 4.x code practices." / "we need display parity that is based on the modern 4.x recommendations for proper modern Godot." / "minor pixel size differences are in scope" / "the theme naming does not need to stay the same" / "none of the naming needs to remain the same across all resources and scripts. stop with the culting, it keeps causing you to generate trash." — with the problem statement from "the font sizes don't match between the 3.x donor and the 4.x project. look at the start game screen that shows the slots for a very obvious example of this."

## 2. Not Included

- Deletion of `themes/menu-theme.tres`, of the 8 wrapper resources, of the `fonts/data/` wrapper, or of the unreferenced `assets/fonts/CherokeeHandone.ttf` duplicate — #52 owns every deletion, after #50/#51's scenes stop referencing their wrappers.
- Any scene edit — #50/#51 own every scene; this part edits `fonts/` (the rename), `themes/`, and the one `project.godot` row.
- The HUD outline history's 3.x numbers rebinding anywhere — #46's delivered rendered-match values are the art of record.
- Audio, save machinery, autoloads — the umbrella's ledger (#48).

## 3. Requirements

- R-1. The theme of record SHALL be created at `res://themes/game_theme.tres` as a rebuilt `Theme` resource whose carried row families, taken together, satisfy two rules: (a) a row family carries only when at least one consuming surface consumes the family's control type — a consuming surface being a project file the shipped game's runtime loads: the game content trees (`scenes/`, `scripts/`, `ui/`, `nodes/`, `main/`, `player/`, `enemies/`, `levels/`, `audio/`, `fonts/`, `themes/`), the `project.godot` rows, and the vendored template content the flow consumes (`addons/maaacks_game_template/base/` and `examples/`); editor-time tooling (the template `installer/`, the `gdUnit4` addon, `test/`) is not a shipped surface; and (b) outside the rows this spec's R-2..R-4 explicitly name, every carried row SHALL preserve its current value from `themes/menu-theme.tres` — the preservation is the change, nothing else alters.
- R-2. The typeface SHALL consolidate to one imported resource: `fonts/data/CherokeeHandone.ttf` SHALL be renamed to `fonts/cherokee_handone.ttf` with its `.import` sidecar (sidecar contents updated with the move; imports regenerated headlessly), and the rebuilt theme's `default_font` SHALL bind `res://fonts/cherokee_handone.ttf` (`FontFile`) with `default_font_size = 96`.
- R-3. The rebuilt theme SHALL carry these type variations, with these values and no others: `Title` (base `Label`): `font_size 128` and `styles/normal` = the current title-bar stylebox content (no font-color row — the title renders the preserved theme default ink, as both the donor and the delivered state do); `SlotButton` (base `Button`): `font_size 64`; `Prompt` (base `Label`): `font_size 64`, `font_color Color(0.247059, 0.247059, 0.247059, 1)`; `Body` (base `Label`): `font_size 48`, `font_color Color(0,0,0,1)`; `HudHeader` (base `Label`): `font_size 64`, `outline_size 10`, `font_outline_color Color(0,0,0,1)`; `HudScore` (base `Label`): `font_size 96`, `outline_size 12`, `font_outline_color Color(0,0,0,1)`; `HudOverlay` (base `Label`): `font_size 128` (no outline rows — its delivered rendered state).
- R-4. The rebuilt theme SHALL carry a `RichTextLabel` type row set: `normal_font` = the consolidated font, `normal_font_size = 64`, `default_color = Color(0,0,0,1)`; and a `Button` type row `styles/focus` = the current focus-bar stylebox content.
- R-5. The project setting `gui/theme/custom` SHALL be re-pointed to `res://themes/game_theme.tres`.
- R-6. The theme's variation rows and default rows SHALL be verified live in the engine: each variation name resolves, and each pinned row reads back at its pinned value through the engine's own theme lookup, against the reader-set liveness discipline (a row name is verified against the engine's reader set, and a probe's returned value for an unverified name is never evidence).
- R-7. Every engine-file this part creates, renames, or edits SHALL carry its `.uid` sidecar payload tracked in the same change — never left untracked, never ignored.
- R-8. Engine-file authoring SHALL route through gdmcp exclusively against the editor session the launcher provides, and builds and tests SHALL run only through `scripts/run-tests.sh` from the repo root.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `fonts/` holds exactly the 7 wrapper `.tres` files + `cherokee_handone.ttf` + `cherokee_handone.ttf.import` + `data/` (holding only `CherokeeHandone-data.tres`); `themes/` holds exactly `game_theme.tres` plus the pre-existing `menu-theme.tres` (untouched by this part) | structural | `find mukunum-akisuwok-mayuk/fonts -maxdepth 2 -type f` and `find mukunum-akisuwok-mayuk/themes -maxdepth 1 -type f` outputs compared against the exact list — the import chain's integrity is SC-5's live theme load, not this inventory |
| SC-2 | The rebuilt theme carries the default rows (R-2), the seven variations at their pinned values (R-3), the `RichTextLabel` rows and `Button` focus row (R-4) | structural | grep of `themes/game_theme.tres` for each pinned row literal (including the R-2 font path) and its `[resource]` variation type lists |
| SC-3 | Every row family present in `game_theme.tres` names a control type that at least one shipped-project surface consumes; the editor-tool and 3.x-only families (`Editor*`, `GraphEdit*`, `GraphNode*`, `GraphEditMinimap`, `ProjectSettingsEditor`, `ToolButton`) are absent, and `FileDialog` is absent by the surface rule (its only in-tree consumers are the template's installer dialog and the gdUnit settings hook — editor-time tooling, verified against the tree) | structural | per-family sweep: for each type family in the rebuilt theme, a consuming-surface grep (the R-1(a) surface scope, excluding `.godot/` and `reports/`) finds at least one reference; the named families grep to zero in the rebuilt theme |
| SC-4 | `project.godot` reads `gui/theme/custom="res://themes/game_theme.tres"` | structural | grep of `project.godot` for the exact row |
| SC-5 | In a live gdmcp editor session, the theme loads; each of the seven variation names is resolvable; each pinned row reads back at its pinned value through `get_theme_*`/theme-row queries consistent with the reader-set liveness discipline | behavioral | executed editor-script probe (per the #46 edit-verification engine route) whose output array lists each query and its read-back value; an empty or failed output is a failed call, not evidence |
| SC-6 | The carried-row preservation holds: the (type, row)→value multiset of `game_theme.tres`, after applying SC-3's consumer rule and excluding R-2..R-4's named rows, equals the same multiset extracted from the current `menu-theme.tres` under the same rule | structural | a script-extracted row-diff (preservation is the stated requirement — the byte-level row diff is the legitimate instrument here) run over both files, whose output shows zero differences; a non-empty diff names a finding |
| SC-7 | The committed gdUnit suite runs green on the chain carrying this part | behavioral | `bash scripts/run-tests.sh` from the repo root; report under `mukunum-akisuwok-mayuk/reports/report_N/` shows zero failing tests |
| SC-8 | The change carries every `.uid` sidecar payload its engine-file work generated or moved (the renamed font's sidecar included) | structural | grep of the change's tracked file list for `.uid` entries beside every created/renamed/edited engine file in the part's scope |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Umbrella #48 (this point) | Parent record; this spec owns the pinned vocabulary's single source (R-2..R-4) | satisfied |
| #46 (delivered) | The delivered outline values (10/12/10), the delivered chrome, and the current theme row set this part preserves under the consumer rule | satisfied |
| The delivered template chrome surfaces | #52's captures hold #46's look stable; the one intended `Button` focus-row delta is the design's | pending at #52 |
| gdmcp mandate (#31, repo AGENTS.md) | Authoring route; `.uid` tracking | satisfied |
| #52 | Owns the deletions this part deliberately leaves (wrappers, old theme, `fonts/data/` wrapper, `assets/fonts/` duplicate) so no chain state dangles | pending |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-2, SC-3, SC-6 |
| R-2 | SC-1, SC-2, SC-5 |
| R-3 | SC-2, SC-5 |
| R-4 | SC-2, SC-5 |
| R-5 | SC-4 |
| R-6 | SC-5 |
| R-7 | SC-8 |
| R-8 | SC-5, SC-7 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Godot 4.7 GUI skinning (fonts contain everything except size/color; type variations; project custom theme; lookup chain) | official docs | docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html | fetched live 2026-12-07 |
| Godot 4.7 FontVariation (spacing properties exist if ever needed; size not a font property) | official docs | docs.godotengine.org/en/stable/classes/class_fontvariation.html | fetched live 2026-12-07 |
| Vendored template MainMenuSetup (custom theme via project settings; theming types Button/Label/PanelContainer/ProgressBar/TabContainer/Tree) | vendored doc | addons/maaacks_game_template/docs/MainMenuSetup.md | read live 2026-12-07 |
| Current trunk font/theme facts: the 11-file typeface inventory (7 + 1 wrappers, 2 `.ttf`, 1 `.import`, the `assets/fonts/` duplicate referenced by zero project files), `project.godot` line 59, the theme's carried families incl. the editor-tool residue list | code | mukunum-akisuwok-mayuk/{fonts,themes,assets/fonts}, project.godot | read live 2026-12-07 |
| #46 delivered spec: the delivered rendered-match outline values (10/12/10) | store spec | .issues/46/spec.md (SC-13's row) | read live 2026-12-07 |
| Current trunk HUD state: the Paused node carries `theme_override_font_sizes/font_size = 128` with no outline rows; TL/Score/Challenge carry the 10/12/10 outline pairs — the delivered look's primary source | code | mukunum-akisuwok-mayuk/ui/hud/PlayerHud.tscn | read live 2026-12-07 |
| Donor font resources (the per-size `size=` carriers, spacing values, outlined variants) | code (read-only sibling) | ../NumbersMaze.godot/fonts/*.tres | read live 2026-12-07 |
| Current trunk title surface: `main_menu.tscn`'s TitleLabel carries `font_size = 128` + the `title-bar-style-box.tres` `styles/normal` row and no color row; the donor's `StartMenu.tscn` GameTitle analog (font + stylebox only) | code | mukunum-akisuwok-mayuk/scenes/menus/main_menu/main_menu.tscn; ../NumbersMaze.godot/ui/menus/StartMenu.tscn | read live 2026-12-07 (fresh-context reviewer-verified, round 8) |
| Current trunk slot button: `nodes/SlotButtonNode.tscn`'s button binds `CherokeeHandone-64.tres` with no size override — the slot-screen defect the problem statement anchors | code | mukunum-akisuwok-mayuk/nodes/SlotButtonNode.tscn | read live 2026-12-07 (reviewer-verified, round 8) |
| Current trunk prompt sites: the Select/Erase labels in `ui/menus/SelectGameSlot.tscn` carry `font_size = 64` + `Color(0.247059, …)` — the Prompt pin's ground | code | mukunum-akisuwok-mayuk/ui/menus/SelectGameSlot.tscn | read live 2026-12-07 (reviewer-verified, round 8) |
| Current trunk RTL site: `ui/menus/HowToPlay.tscn`'s `bbcode` carries the black `default_color` row (no size override); the donor's HowToPlay carries the 64-size `custom_fonts/normal_font` + black — the R-4 RTL row's ground | code | mukunum-akisuwok-mayuk/ui/menus/HowToPlay.tscn; ../NumbersMaze.godot/ui/menus/HowToPlay.tscn | read live 2026-12-07 (reviewer-verified, round 8) |
| The focus-bar stylebox referent: `ui/menus/focus-bar-style-box.tres`, applied today as per-node `Button` focus overrides in `main_menu.tscn` — the R-4 `Button` `styles/focus` row's content source | code | mukunum-akisuwok-mayuk/ui/menus/focus-bar-style-box.tres | read live 2026-12-07 (reviewer-verified, round 8) |


## 8. Cost Frame

Per-SC verification economics:

- SC-1 (file inventories): acting costs two `find` sweeps (seconds); skipping it risks shipping a tree whose font inventory still carries a dangling rename or an untracked sidecar, and #50/#51 then build on a state that does not exist.
- SC-2 (pinned-row greps): acting costs one grep pass (seconds); skipping it lets the variation system land absent or mispinned — every downstream part binds names that do not exist.
- SC-3 (consumer-family sweep): acting costs one per-family grep loop (minutes); skipping it ships the editor-tool residue families #33's roadmap declared not-ported, and the same residue re-tickets later.
- SC-4 (setting row): acting costs one grep (seconds); skipping it leaves the project theme unbound and every template surface falls to the engine default silently.
- SC-5 (live probe): acting costs one launcher session and an editor-script run (minutes); skipping it means shipping theme rows no reader has ever resolved — the exact class the liveness discipline exists to prevent.
- SC-6 (preservation row-diff): acting costs one script-extracted diff (seconds); skipping it leaves the no-silent-change guarantee unverified while every other gate passes — a delivered-look regression ships invisible.
- SC-7 (suite run): acting costs one `run-tests.sh` cycle (minutes); skipping it lets a theme-level regression into the committed suite pass unobserved.
- SC-8 (sidecar inventory): acting costs one tracked-file grep (seconds); skipping it strands engine files untracked, a state the repo's own mandate calls a defect.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A template widget type the corpus uses later (e.g. `ProgressBar`/`TabContainer`/`Tree` widgets) lacks a row in the rebuilt theme | The lookup falls through to the engine default theme; the template's own chrome renders from there | Guarded by SC-6's preservation diff (carried rows stay carried); #52's captures verify the delivered look |
| A preserved functional row contradicts the design rows (e.g. a carried `Label` font-size row) | The design rows win: carried values change only where R-2..R-4 name them; the diff's exclusion set is exactly those named rows | SC-6 names the exclusion rows explicitly; any carried-row change beyond them is a finding |
| The engine probe's output array comes back empty | Failed call, not success — diagnose before any save | #46's edit-verification ruling; SC-5's instrument states it |
| The renamed `.ttf`'s `.import` sidecar carries stale path fields after the move | The headless import regenerates the sidecar; a broken import chain fails the live theme load, not this part's inventory gate | The import-regeneration step in R-2; the live-load guard is SC-5 |
| A carried family's type greps to exactly one reference that is itself the theme file's own row | A self-reference is not a consuming surface; the family is residue and removes | SC-3's grep counts consuming surfaces (scenes/scripts/project rows), never the theme's own rows |

## 10. Completion gate

Every success criterion above passes before this part is complete; partial implementation is not permitted.
