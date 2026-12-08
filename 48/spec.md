# [SPEC] Presentation modernization — point umbrella: the font/theme variation system, the maaacks-layout menu-family restructure, and assembly verification

## 1. Intent and Executive Summary

**Problem Statement.** The port's presentation layer still carries the 3.x styling mechanism through 4.x syntax: eleven typeface-describing files — eight wrapper `.tres` resources (seven per-size plus the data wrapper) and two `.ttf` copies (plus one `.import` sidecar) — describe a single typeface, text sizes ride site-scattered per-node overrides (About's pair transposed; the slot buttons' and the RTL body's size rows missing — both rendering the theme default at 96 where the donor renders 64; HowToPlay's Exit at 48 where the donor renders 64), the theme of record carries the converted editor-derivative row residue, and the menu family lives in donor-shaped directories, file names, and script names with per-node styleboxes. The developer mandated modernizing mechanism, not donor pixels.

**Root Cause / Motivation.** P4 (#33) rebuilt the DynamicFont resources as size-less `FontFile` carriers and kept sizes site-scattered; #43 delivered the template-menu takeover; #46 delivered the theme-carrier default sizing, the HUD outline values, and the backdrop chrome — but the per-role size ladder, the one-resource font scheme, the variation system, and the maaacks-structural conformance did not exist and were not required by those records. The developer's 2026-12-07 session mandated the modern 4.x idiom, display parity via that idiom, naming freedom across all resources and scripts, and maaacks-template structural conformance with restructuring in scope.

**Approach Chosen.** The point decomposes into four part specs, linked as sub-issues of this record: #49 (font consolidation + theme-of-record variation system), #50 (menu-family restructure onto the template layout + site migration), #51 (HUD migration), #52 (assembly verification + font-resource deletion + parity record). Implementation order: #49 first, then #50, then #51, then #52 — a serialized chain, not a parallel batch: #50 and #51 share one committed edit surface (the committed checker `scripts/check_p4_presentation.py`, whose registered surface rows both parts' path moves invalidate), which the developer's pre-parallel-work clause covers. #49 creates the theme system; #50/#51 migrate their file trees onto it in the serialized order; #52 owns the deletions and the assembly instruments, which removes every mid-chain dangling-reference window.

**Alternatives Considered & Why Discarded.**
- *Single-parallel-batch against a paper contract (all four parts dispatched simultaneously)* — discarded: the per-part engine probes must read living theme rows to be evidence, so the theme must exist in the chain before the migration parts run their probes.
- *One fat spec implementing all four units itself* — discarded: the developer mandated dedicated implementer sub-agents with clean-room review per atomic unit; a fat spec bundles them into one work unit and defeats the process contract.
- *Reconciling the new requirements into delivered #46 in place* — discarded: the delivered-record naming gate requires the developer naming that record; the developer directed new specs, and new filings are the default path.

**Key Design Decisions.** Theme of record created at `res://themes/game_theme.tres`, registered as the project-wide `GUI > Theme > Custom` theme (the template's own theming recommendation; the setting already pointed at the predecessor file). The variation scale is role-first (`Title`, `SlotButton`, `Prompt`, `Body`, `HudHeader`, `HudScore`, `HudOverlay`) with the RichTextLabel body covered by a type row. HUD outline art values are #46's delivered 4.x-tuned values (10/12/10), not the 3.x resource numbers. Spacing compensations of the 3.x DynamicFont era drop; the developer accepted minor pixel deltas as in scope. Audio architecture and the save-machinery verdict are recorded as sequenced future points, not part of this batch.

**User Intent / Original Prompt.** Dated 2026-12-07, this session, quoted verbatim:
- "the font sizes don't match between the 3.x donor and the 4.x project. look at the start game screen that shows the slots for a very obvious example of this. brainstorm."
- "we do *NOT* want to cargo cult old code. We must switch to modern 4.x code practices. option a reads awful for this goal."
- "we need display parity that is based on the modern 4.x recommendations for proper modern Godot."
- "minor pixel size differences are in scope"
- "the theme naming does not need to stay the same"
- "none of the naming needs to remain the same across all resources and scripts. stop with the culting, it keeps causing you to generate trash."
- "one of the mandates is to have the ported code be structured per maack template recommendations and requirements. restructuring to meet this is in scope."
- "break this down into a set of proper specs that can be implemented in parallel so that each identified atomic unit of work can be dispatch to dedicated sub-agents whose work is then reviewed by clean-room sub-agents and when they are all done you review the results for any issues needing additional specs or correction. create the specs."
- "some specs may need to be implemented before parallel work can be done, that is in scope"

## 2. Not Included

- Audio architecture conformance (the per-menu `SoundFx`/`Music` instances vs. the template's project-wide controllers; the flow script's direct `ProjectMusicController` reach-in) — a functional redesign; sequenced as its own future point.
- The save-machinery verdict (deliberately dead template saving per #43 R-8 vs. functional migration to the template's `GameSaving`) — a functional-policy call; sequenced as its own future point.
- Autoload renames (`dieTracker`, `consts`, `numberAudio`, `PackedScenes`, `SettingsBootstrap`) — gameplay-corpus surface outside the presentation trees this point touches.
- Edits to the vendored `addons/maaacks_game_template/` base content — the plugin is consumed, not modified.
- Appearance relitigation beyond this point's design rows (the #45/#46 delivered look stands outside the rows this point's specs name).

## 3. Requirements

- R-1. This point SHALL decompose into exactly the four linked part specs #49, #50, #51, #52; no part spec duplicates another part's owned file trees.
- R-2. The shared vocabulary SHALL be pinned once, in #49's spec, and every other part SHALL consume it by reference: the theme path `res://themes/game_theme.tres`; the variation names `Title`, `SlotButton`, `Prompt`, `Body`, `HudHeader`, `HudScore`, `HudOverlay`; the `RichTextLabel` type-row surface; the project setting row `gui/theme/custom`.
- R-3. The implementation order SHALL be: #49, then #50, then #51, then #52. #50 and #51 SHALL NOT run in parallel — they share one committed edit surface (`scripts/check_p4_presentation.py`, whose registered surface rows both parts' path moves invalidate; the serialized pass lets #51's sweep carry the checker's full update). No part's work starts before #49's theme system exists in the chain.
- R-4. Each part's implementation SHALL be carried by a dedicated implementer dispatch, and each part's deliverable SHALL be reviewed by a fresh-context clean-room reviewer before the part is treated as complete — per the dispatch-scope and verify disciplines.
- R-5. When all parts are complete, the directing agent SHALL run #52's assembly instrument suite and review its results; defects route to new or corrected specs, never to silent repair outside a spec.
- R-6. Engine-file authoring across all parts SHALL route through the gdmcp-exclusive mandate with `.uid` sidecars tracked in the same change (repo AGENTS.md mandates #31/#46), and all builds/tests SHALL run only through `scripts/run-tests.sh` from the repo root.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | #48's store record lists sub-issues #49, #50, #51, #52, each at its own spec artifact | structural | `./.opencode/tools/local-issues read-sub-issues --number mukunum-akisuwok-mayuk#48` output listing the four numbers |
| SC-2 | The vocabulary's single-sourcing holds: #49's artifact carries the pinned value table; #50/#51 name the role rows they consume (the R-2 vocabulary, values only by reference); #52 consumes the site universes by reference; `game_theme.tres` appears in all four part artifacts (the #52 reference-form `themes/game_theme.tres` suffices — its gate names the file without the res// prefix) | structural | grep over the four part `spec.md` artifacts: `game_theme.tres` present in #49, #50, #51, #52; #49's file contains the pinned value rows; #50 and #51 contain their consumption-side role-name rows; no value-table duplication in #50/#51/#52 |
| SC-3 | Each part's spec states its place in R-3's ordering as a dependency on the part that must precede it | structural | grep of `#50`, `#51`, `#52` dependency sections: #50/#51 name #49; #52 names #50+#51 |
| SC-4 | Every part's validation record ends in a zero-finding fresh-context validation round before developer approval | structural | `.issues/{49..52}/audit/validation.yaml` final entries each carry a zero-finding round (verified present, each record's latest entry: #49 r9, #50 r13, #51 r14, #52 r11) |
| SC-5 | The completed point's display evidence exists as #52's executed assembly suite (captures, gates, parity record, full-suite green) | behavioral | #52's own SC instruments executed on the assembled chain, outputs stored under the #52 store evidence root |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #46 (delivered) | Current-state base: the delivered theme carrier, default sizing, HUD outlines, and chrome this point modernizes without relitigating | satisfied |
| #43 (delivered) | Flow shape base: the template-menu takeover, the retired wrappers, SceneLoader as the loader | satisfied |
| #31 (delivered) | gdmcp-only authoring + `.uid` tracking mandate, binding on every part | satisfied |
| Spec validation standards (deck reference) | The bars each part's validation dispatch runs against | satisfied |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | traceable in every part's own requirement set (each part restates it for its own scope); verified at SC-5 through execution |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Godot 4.7 GUI skinning (type variations, project-setting theme, lookup chain) | official docs | docs.godotengine.org/en/stable/tutorials/ui/gui_skinning.html | fetched live 2026-12-07 |
| Godot 4.7 FontVariation class (spacing properties exist; size is not a font property) | official docs | docs.godotengine.org/en/stable/classes/class_fontvariation.html | fetched live 2026-12-07 |
| Vendored template docs: MainMenuSetup (custom-theme project setting; theming types), LoadingScenes (SceneLoader contract), HowPartsWork | vendored doc | addons/maaacks_game_template/docs/ | read live 2026-12-07 |
| 3.x donor tree (DynamicFont size carriers, per-node `custom_fonts`, spacing values, outlined variants) | code | ../NumbersMaze.godot/{fonts,ui,nodes,themes} | read live 2026-12-07 |
| 4.x trunk current state (per-node font/size/outline rows, theme content, `gui/theme/custom`, autoloads, template menu structure) | code | mukunum-akisuwok-mayuk/{fonts,themes,ui,nodes,scenes,project.godot} | read live 2026-12-07 (working tree at origin/main tip, verified) |
| #33, #43, #44, #46 store records | store specs | .issues/{33,43,44,46}/spec.md | read live 2026-12-07 |

## 8. Cost Frame

Verification here is store-record inspection (SC-1..SC-4, seconds each) and one executed assembly suite (SC-5, the launch-and-capture session plus the full test run). Skipping SC-5's suite leaves the point open; skipping the per-part validation dispatches risks shipping specs whose defects only surface at implementation. The captures cost one launcher session; the alternative — accepting the point without display evidence — was rejected with the point itself.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A part's reviewer surfaces a cross-part defect (a seam the pinned vocabulary got wrong) | The vocabulary owner (#49's spec) is revised and re-validated; the consuming parts' specs follow | Revision per spec card rule 6; no silent cross-edit |
| A part's implementation reveals a defect needing a new unit (e.g., an unscanned reference class) | The directing agent files or extends a spec per #52's gate findings | R-5 |
| A part stalls or a dispatch fails | Recovery through `re-dispatch and continue`; the dispatch bound holds | Failing dispatch is abandoned as hung before recovery |
| The developer splits or re-orders the batches | The umbrella's R-3 ordering is revised before dispatch, never mid-flight | Developer gate at approval |

## 10. Completion gate

All of #49's, #50's, #51's, #52's success criteria pass, and #52's assembly instruments executed green, before this point is treated as complete; partial implementation is not permitted. This point closes only after its parts close.

---

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
