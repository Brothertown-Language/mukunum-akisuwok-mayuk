# [SPEC] Part 1 — font consolidation and the theme of record: one font resource, the type-variation system, the rebuilt theme

## 1. Intent and Executive Summary

**Problem Statement.** The single typeface (CherokeeHandone) is described by 14 font-resource files on the 4.x trunk — 9 generated `FontFile` wrapper `.tres` resources and the `fonts/data/` wrapper/indirection — because 3.x `DynamicFont` resources each baked one size, and the port preserved the per-size-file shape while dropping what 4.x fonts cannot carry (size). Sizes therefore have neither a home in the font resources (where they rode in 3.x) nor a systematic home in the theme (which carries only the default pair); the theme file itself still carries the converted 3.x `Editor*`-prefixed row families the converted donor theme's editor-derivative content left behind. Nothing about this shape is a 4.x idiom: in 4.x the font contains every rendering setting except size, and size, color, and outline live in theme items.

**Root Cause / Motivation.** P4 (#33) treated the 3.x DynamicFont `.tres` resources as non-portable and rebuilt them as same-glyph `FontFile` wrappers, without a size-reinstallation pass (the sizes became site-scattered per-node overrides, applied inconsistently); #46 delivered the default sizing carrier (`default_font`/`default_font_size`) but not a role-level system. The developer's 2026-12-07 mandate: modern 4.x practice — one font resource, styling in the theme, naming free, display parity through that idiom with minor pixel deltas accepted.

**Approach Chosen.** A rebuilt theme of record at `res://themes/game_theme.tres` — the existing file's functional widget rows preserved (minus every `Editor`-prefixed family), plus the design's row set: default font/size pair, the seven role type variations, the `RichTextLabel` type rows, and the `Button` focus style row — created from the single imported `.ttf` resource via `FontFile` (no wrapper chain). The project setting `gui/theme/custom` re-points to the new file. The existing `themes/menu-theme.tres` and the wrapper font resources stay in place untouched at this part: all bindings that still reference them live in scenes owned by parts #50/#51, and the deletion of every dead file is #52's instrument, so no intermediate chain state dangles.

**Alternatives Considered & Why Discarded.**
- *Keep `menu-theme.tres` as the theme of record and edit it in place* — discarded on naming grounds the developer freed: the file's name describes only menus while the rebuilt theme serves the HUD and the project-wide fallback; the rename is part of the modern shape, and the re-point cost is exactly the S1-owned setting row.
- *Per-node size overrides matching the donor (the discarded "Option A")* — discarded by developer directive: it re-entrenches the 3.x mechanism per node and repeats per future site.
- *`LabelSettings` resources per HUD label* — discarded: a second styling system split from the theme, no `Button` coverage, and the corpus's styling consistency dies.
- *Re-carrying the 3.x `extra_spacing_*` spacing compensations via `FontVariation`* — discarded: they compensate the 3.x DynamicFont renderer that no longer exists; the developer accepted the resulting minor pixel deltas as in scope (capability exists on `FontVariation` if a future design ever needs it — documented, not used).

**Key Design Decisions.** Role-first variation names over pixel-spelled names (roles survive content churn); HUD outline values pinned to #46's delivered rendered-match values (`HudHeader` 10, `HudScore` 12, and `HudOverlay` carrying size only, matching its delivered rendered state) rather than the 3.x resource outline numbers; `Button`'s focus style row in the theme (the game's focus affordance becomes uniform across the app's single menu system — a small delivered-look delta across template chrome, accepted and captured by #52); `RichTextLabel` covered by a type row rather than a variation (one site in the corpus).

**User Intent / Original Prompt.** Dated 2026-12-07, this session: "we do *NOT* want to cargo cult old code. We must switch to modern 4.x code practices." / "we need display parity that is based on the modern 4.x recommendations for proper modern Godot." / "minor pixel size differences are in scope" / "the theme naming does not need to stay the same" / "none of the naming needs to remain the same across all resources and scripts. stop with the culting, it keeps causing you to generate trash." — with the problem statement from "the font sizes don't match between the 3.x donor and the 4.x project. look at the start game screen that shows the slots for a very obvious example of this."

## 2. Not Included

- Deletion of `themes/menu-theme.tres` and of any font wrapper resource — #52 owns every deletion, after #50/#51's scenes stop referencing them.
- Any scene edit — #50/#51 own every scene; this part edits only `fonts/`, `themes/`, and the one `project.godot` row.
- The HUD outline history's 3.x numbers rebinding anywhere — #46's delivered rendered-match values are the art of record.
- Audio, save machinery, autoloads — the umbrella's ledger.

## 3. Requirements

- R-1. The theme of record SHALL be created at `res://themes/game_theme.tres` as a rebuilt `Theme` resource: it SHALL carry the functional widget-type rows of the current `themes/menu-theme.tres` with every `Editor`-prefix type/row family removed, and SHALL otherwise change no carried row's value.
- R-2. The rebuilt theme SHALL carry `default_font` = the single imported `res://fonts/data/cherokee_handone.ttf` (`FontFile`) and `default_font_size = 96`.
- R-3. The rebuilt theme SHALL carry these type variations, with these values and no others: `Title` (base `Label`): `font_size 128`, `font_color Color(0,0,0,1)`, `styles/normal` = the current title-bar stylebox content; `SlotButton` (base `Button`): `font_size 64`; `Prompt` (base `Label`): `font_size 64`, `font_color Color(0.247059, 0.247059, 0.247059, 1)`; `Body` (base `Label`): `font_size 48`, `font_color Color(0,0,0,1)`; `HudHeader` (base `Label`): `font_size 64`, `outline_size 10`, `font_outline_color Color(0,0,0,1)`; `HudScore` (base `Label`): `font_size 96`, `outline_size 12`, `font_outline_color Color(0,0,0,1)`; `HudOverlay` (base `Label`): `font_size 128` (no outline rows — its delivered rendered state).
- R-4. The rebuilt theme SHALL carry a `RichTextLabel` type row set: `normal_font` = the single font, `normal_font_size = 64`, `default_color = Color(0,0,0,1)`; and a `Button` type row `styles/focus` = the current focus-bar stylebox content.
- R-5. The project setting `gui/theme/custom` SHALL be re-pointed to `res://themes/game_theme.tres`.
- R-6. The theme's variation rows and default rows SHALL be verified live in the engine: each variation name resolves, and each pinned row reads back at its pinned value through the engine's own theme lookup, against the reader-set liveness discipline (a row name is verified against the engine's reader set, and a probe's returned value for an unverified name is never evidence).
- R-7. Engine-file authoring SHALL route through gdmcp exclusively; `.uid` sidecars generated or changed by this work SHALL be tracked in the same change; builds and tests SHALL run only through `scripts/run-tests.sh` from the repo root.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `themes/` holds exactly `game_theme.tres` plus the pre-existing `menu-theme.tres` (untouched by this part) | structural | `find mukunum-akisuwok-mayuk/themes -maxdepth 1 -type f` output names exactly those two files |
| SC-2 | The rebuilt theme carries the default rows (R-2), the seven variations at their pinned values (R-3), the `RichTextLabel` rows and `Button` focus row (R-4), and zero `Editor`-prefix row families | structural | grep of `themes/game_theme.tres` for the pinned row literals and its `[resource]` variation type lists; grep for `^Editor` returning no rows |
| SC-3 | `project.godot` reads `gui/theme/custom="res://themes/game_theme.tres"` | structural | grep of `project.godot` for the exact row |
| SC-4 | In a live gdmcp editor session, the theme loads; each of the seven variation names is resolvable; each pinned row reads back at its pinned value through `get_theme_*`/theme-row queries consistent with the reader-set liveness discipline | behavioral | executed editor-script probe (per the #46 edit-verification engine route) whose output array lists each query and its read-back value; an empty or failed output is a failed call, not evidence |
| SC-5 | The committed gdUnit suite runs green on the chain carrying this part | behavioral | `bash scripts/run-tests.sh` from the repo root; report under `mukunum-akisuwok-mayuk/reports/report_N/` shows zero failing tests |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Umbrella #48 (this point) | Parent record; the pinned vocabulary's single source lives in this spec's R-2..R-4 | satisfied |
| #46 (delivered) | The delivered outline values (10/12/10), the delivered chrome, and the current theme row set this part preserves minus editor residue | satisfied |
| The delivered template chrome surfaces | #52's captures hold #46's look stable; the one intended `Button` focus-row delta is the design's | pending at #52 |
| gdmcp mandate (#31, repo AGENTS.md) | Authoring route | satisfied |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1, SC-2 |
| R-2 | SC-2, SC-4 |
| R-3 | SC-2, SC-4 |
| R-4 | SC-2, SC-4 |
| R-5 | SC-3 |
| R-6 | SC-4 |
| R-7 | SC-5 (and each part's implementation-phase discipline) |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Godot 4.7 GUI skinning (fonts contain everything except size/color; type variations; project custom theme; lookup chain) | official docs | docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html | fetched live 2026-12-07 |
| Godot 4.7 FontVariation (spacing properties exist if ever needed; size not a font property) | official docs | docs.godotengine.org/en/stable/classes/class_fontvariation.html | fetched live 2026-12-07 |
| Vendored template MainMenuSetup (custom theme via project settings; theming types Button/Label/PanelContainer/ProgressBar/TabContainer/Tree) | vendored doc | addons/maaacks_game_template/docs/MainMenuSetup.md | read live 2026-12-07 |
| Current trunk: `themes/menu-theme.tres` (functional rows + `Editor*` residue), `project.godot` line 59 | code | mukunum-akisuwok-mayuk/themes/menu-theme.tres | read live 2026-12-07 |
| #46 delivered spec: outline values 10/12/10 as delivered rendered-match art data; `HudOverlay` carries no outline rows on trunk | store spec | .issues/46/spec.md | read live 2026-12-07 |
| Donor font resources (the per-size `size=` carriers, spacing values, outlined variants) | code (read-only sibling) | ../NumbersMaze.godot/fonts/*.tres | read live 2026-12-07 |

## 8. Cost Frame

The instruments are file greps (seconds), one gdmcp editor-session probe (minutes under the launcher), and one suite run. Skipping the live probe means shipping theme rows no reader has ever resolved — the exact class the liveness discipline exists to prevent. Skipping the editor-residue removal leaves the theme carrying rows no game surface consumes, the residue #33's roadmap row already declared not-ported.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A template widget type the corpus uses later (e.g. `ProgressBar`/`TabContainer`/`Tree` widgets) lacks a row in the rebuilt theme | The lookup falls through to the engine default theme; the template's own chrome renders from there | Guarded by SC-2's carried-row inventory; #52's captures verify the delivered look |
| A preserved functional row contradicts the design rows (e.g. a carried `Label` font-size row) | The design rows win: carried values change only where this spec's R-2..R-4 name them | SC-2's pinned-row grep pins the deltas; carried-row change beyond those is a finding |
| The theme file rename breaks a scene binding at this part's chain state | No part edits bindings here by construction (scenes untouched; the old file remains) | #50/#51 re-point bindings; #52 deletes the old file |
| The engine probe's output array comes back empty | Failed call, not success — diagnose before any save | #46's edit-verification ruling; SC-4's instrument states it |

## 10. Completion gate

Every success criterion above passes before this part is complete; partial implementation is not permitted.

---

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
