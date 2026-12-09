# SPEC — Menu rows render a consistent line height across button states (the #64/#67 state-stylebox divergence)

## 1. Intent and Executive Summary

**Problem Statement.** On the options page the focused ("active") volume row renders a visibly different vertical line height than the unfocused ("inactive") rows; on the slot-select page the active slot renders a different line height than the inactive slots. The rows shift their rendered height as the active state moves — a layout instability on every Settings visit and every slot-selection pass, not a one-off rendering artifact.

**Root Cause / Motivation.** Both pages drive their rows into the same divergent theme state. In the rebuilt theme of record (`themes/game_theme.tres`), the `Button` state-stylebox rows carry unequal vertical content margins: `styles/normal` and `styles/focus` (the delivered focus bar) each carry content margins 24 top / 16 bottom, while `styles/hover`, `styles/pressed`, and `styles/disabled` are bare `StyleBoxEmpty` rows with zero margins. Both reported surfaces then express their active/inactive navigation through the same `disabled` flag sweep — `update_buttons()` in `scenes/menus/options/options_menu.gd` and `scenes/menus/slot_select/slot_select.gd` sweeps every inactive button `disabled = true` and the active one `disabled = false`. Rendered result: the active row draws with the enabled-state vertical metrics while the inactive rows draw with the disabled-state metrics — one mechanism covering both reported surfaces. The engine-mechanism link this diagnosis rests on (the differing state-stylebox rows carry their unequal vertical margins into the rendered line box) is asserted as the diagnosis; SC-1's and SC-2's live reads and captures are the instruments that verify it at the delivered tree. This class is distinct from the accepted migration deltas of the #52 parity record (per-font spacing-derived line-height shifts, and the #49 accepted focus-bar look): those govern static per-node metrics and the focus affordance's appearance; what the developer's 2026-12-09 reports name is a state-dependent rendered-height change, which neither accepted class covers.

**Approach Chosen.** Fix at the theme row level — equalize the vertical layout metrics across the `Button` state-stylebox row set in `themes/game_theme.tres` by bringing the bare-margin state rows into line with the delivered normal/focus metrics, so a button's rendered line box does not change with its state. The fix's edits land exclusively on the currently bare-margin state rows (`hover`, `pressed`, `disabled`); the delivered `styles/normal` and `styles/focus` rows and their referenced stylebox resources persist content-unchanged (R-3) — the focus bar's accepted look stays as drawn, only the layout shift leaves. Per-scene patches are not the chosen path (§ Alternatives).

**Alternatives Considered & Why Discarded.**
- Per-scene layout compensation (padding equalization inside `options_menu.tscn` and `slot_select.tscn`) — rejected: fragments one defect across two scenes, leaves the theme's remaining `Button` consumers (e.g. main-menu chrome) riding the same divergent rows, and re-implements per node what the theme row vocabulary exists to carry.
- Pinning explicit per-node minimum sizes on each Button — rejected: hard-codes per-node pixel values in scene files, bypassing the rebuilt theme's shape (#49: sizes and chrome live in theme rows, not in font wrapper or per-scene compensation).
- Restoring 3.x-style spacing-compensation rows on the font wrappers — rejected: 3.x compensation rows were dropped at the port by design (the parity record's accepted spacing rows), and they compensate font metrics, not the state-driven layout shift this defect is.

**Key Design Decisions.** Theme-row-level fix over per-scene or per-node patches — the mechanism is shared by both reported surfaces and every other `Button` consumer on the theme; state-neutral layout with the delivered look unchanged — the accepted #49/#52 focus affordance visual is not in scope to change; verification through the repo's established capture loop (#52 parity-record discipline: rendered-pixel demonstration plus corroborating live reads) at the 1080p design baseline.

**User Intent / Original Prompt.**
- "bug reports. they need to be filed for triage." (2026-12-09, filing directive)
- "the line height on the settings page is inconsistent between active line and inactive lines" (2026-12-09, filed as #64)
- "the line height on the select game slot page is inconsistent between active slots and inactive slots" (2026-12-09, filed as #67)
- Conversion provenance: this spec governs the work-entry conversion of the 2026-12-09 dev-review session's filed reports mukunum-akisuwok-mayuk#64 (options rows) and mukunum-akisuwok-mayuk#67 (slot-select slots); #67 routes into this record at triage on the one-root-cause verdict above, its sighting and grounds living on that closed record.

## 2. Not Included

- The main-menu and other non-reported `Button` surfaces: the theme-level fix covers them by construction, but this spec's scope is the two reported surfaces — their chrome consistency is a consequence, not a separately verified requirement here.
- The accepted #49/#52 migration deltas (per-font spacing-derived line-height shifts; the focus bar's look): out of scope to re-litigate or change.
- The un-converted audio-class sibling reports of the same session (#63, #65, #66): different defect class, own records.
- Any change to the navigation behavior itself (the `disabled` sweep stays the pages' active-state expression; only its layout consequence is addressed).

## 3. Requirements

- R-1: The options page's volume rows SHALL render a consistent vertical line height across the active and inactive rows — moving the active state between rows does not shift any row's rendered line box (its rendered vertical extent and line spacing).
- R-2: The slot-select page's slots SHALL render a consistent vertical line height across the active slot and the inactive slots, including the disabled empty slots — moving the active state between slots does not shift any slot's rendered line box.
- R-3: The delivered rendering of the theme's `Button` normal and focus states — the #49/#52 accepted look — SHALL persist through the change: the `styles/normal` and `styles/focus` rows in `themes/game_theme.tres` and their referenced stylebox resources ride in content-preserved as delivered on trunk `5d57014`.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | On the options page, the rendered line box (vertical extent of the row's rendered text line) of each volume row is equal between the active and inactive rows, with the active state on each of the three rows in turn | behavioral | The #52 capture loop at 1080p: an Xvfb launcher session rendering the options page with the active state on each row in turn (`img-1080p-options.png`-class captures); measuring the three rows' text-line pixel extents in each capture; equal extents between active and inactive rows in all captures — zero tolerance, pixel-measured; corroborated by the gdmcp runtime-tree read (`evaluate_runtime_expression`) of each row's rendered height at the presented nodes, values equal across rows |
| SC-2 | On the slot-select page, the rendered line box of each slot is equal between the active slot and the inactive slots (all ten slots in their delivered mixed enabled/disabled state), including when the active slot is an empty slot | behavioral | Same loop: the slot-select capture at 1080p with the active state on an empty slot and on a data slot in turn; measuring the ten slots' text-line pixel extents per capture — equal extents active vs inactive in both captures; corroborated by the gdmcp runtime read of the rendered heights at the presented nodes |
| SC-3 | The `Button/styles/normal` and `Button/styles/focus` rows in `themes/game_theme.tres` compare content-identical to their delivered state on trunk `5d57014`, AND the referenced focus-bar stylebox resource `ui/menus/focus-bar-style-box.tres` is content-identical to its delivered `5d57014` state — the change edits no delivered normal/focus row content and no delivered referenced-resource content | structural | Content-preservation diffs, per file (the stated requirement is identity: preservation): `git show 5d57014:mukunum-akisuwok-mayuk/themes/game_theme.tres` vs the edited file for the named rows and their referenced sub-resources, AND `git show 5d57014:mukunum-akisuwok-mayuk/ui/menus/focus-bar-style-box.tres` vs the edited file as a whole — zero content delta on each referent (an engine-regenerated resave that alters the delivered content counts as a content delta and fails the check) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `themes/game_theme.tres` (the #49 rebuilt theme of record, on trunk at `5d57014`) | The deliverable edits this file's `Button` state rows | satisfied |
| The gdmcp + launcher engine route (`./launch.sh` under Xvfb; capture mandate per the root AGENTS.md SOP) | The SC instruments run through it (captures and runtime reads) | satisfied — the route is committed and exercised by #46/#52 |
| The #52 capture-loop precedent (`img-1080p-*.png` + parity-record discipline) | The instrument's shape | satisfied — delivered 2026-12-09, PR #62 |

## 6. Traceability

| Requirement | SCs |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |

Every SC traces to a requirement; no orphans.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `Button` state-stylebox rows: margin-bearing `normal`/`focus` vs bare `StyleBoxEmpty` `hover`/`pressed`/`disabled` | code | `mukunum-akisuwok-mayuk/themes/game_theme.tres` | read live 2026-12-09 (this session's grep + full-file read) |
| The `disabled`-sweep navigation on both pages | code | `mukunum-akisuwok-mayuk/scenes/menus/options/options_menu.gd` (`update_buttons`), `mukunum-akisuwok-mayuk/scenes/menus/slot_select/slot_select.gd` (`update_buttons`) | read live 2026-12-09 (both scripts, full read) |
| The surface structures (Buttons and their containers) | code | `mukunum-akisuwok-mayuk/scenes/menus/options/options_menu.tscn`, `mukunum-akisuwok-mayuk/scenes/menus/slot_select/slot_select.tscn`, `game_slot_button.tscn` (`SlotButton` variation, `disabled = true` default) | read live 2026-12-09 |
| The accepted-delta context (what this defect is NOT) | store record | `.issues/52/evidence/parity-record.md` (rows 3–12, the chrome delta row), `.issues/49/spec.md` (R-3/R-4, the Button focus row's origin) | read live 2026-12-09 |
| The developer statements the requirements extract from | remote issues | `https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/64`, `.../issues/67` | read live 2026-12-09 (local store records) |

## 8. Cost Frame

- SC-1: acting — one capture session at 1080p (three per-row captures) plus the two measurement steps on the committed route; minutes. Skipping — the Settings page's rows re-jitter on every visit; the defect class stays undetected on any future row addition.
- SC-2: acting — one capture session (two per-state captures) plus the measurement step; minutes on the same route. Skipping — the page every game start passes through keeps the active/inactive divergence, and the slot-state matrix (empty vs data, active vs inactive) stays unverified.
- SC-3: acting — two per-file git diffs of the preserved referents (the theme's rows and the referenced focus-bar stylebox file) against the pinned delivered commit; seconds. Skipping — the delivered look could regress silently: an equalization that touches the delivered normal/focus rows — or the `focus-bar-style-box.tres` resource the focus row binds, the file the focus look actually lives in — changes the focus affordance's rendering everywhere the theme binds, violating the spec's stated invariant with no instrument noticing.

## 9. Edge Cases

| Condition | Expected behavior |
|---|---|
| Mouse hover over a row (the `hover` state's bare StyleBoxEmpty joins the divergent row set) | The hovered row's line box does not change relative to the unhovered rows — the theme-level fix covers the `hover` row the same way as `disabled` (no separate criterion: the SC captures exercise the reported states; hover rides the same equalized rows) |
| State transition in flight (a row moving active → inactive on navigation) | The losing and gaining rows render at equal heights on both sides of the transition — no layout jump during navigation (read from the per-row capture pairs of SC-1/SC-2) |
| Active state on an empty slot (first-run load path: every slot disabled until `update_buttons()` enables the selection) | The empty active slot's line box equals the inactive empty and data slots' (SC-2's empty-active capture exercises it) |
| All ten slots disabled (the stored `.tscn` default: `game_slot_button.tscn` sets `disabled = true` per instance) | No delivered-flow frame ever renders this state — `load_slots_into_buttons()` sets only the texts, and `update_buttons()` in `_ready()` leaves exactly one slot enabled before the engine renders the first frame, so the window closes pre-render; the stored default rides the same fixed state rows when it loads, and no separate instrument exercises it |

## 10. Completion gate

Success criteria SC-1, SC-2, and SC-3 all pass before the deliverable is complete — the behavioral outcomes on the executed instruments at the delivered tree, and the delivered normal/focus rendering preserved. Partial implementation is not permitted: a fix that equalizes the options page but not the slot page (or vice versa) leaves the spec unmet, and so does a fix that meets the behavioral criteria while departing from the delivered look (SC-3's preservation fails).
