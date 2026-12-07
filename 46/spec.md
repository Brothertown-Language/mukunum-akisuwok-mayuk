# [SPEC] Render-parity amendment landing — every player-visible surface renders as the 3.x app; the menu behavior replicates under the maaack framework

**Problem Statement.** PR #45 merged the review unit with the startup screen and menu still template-styled: the app's main menu rendered on an empty black background with no backdrop art, carrying the template's literal "Subtitle" placeholder and a "v0.0.0" version label, wearing the in-game theme where the 3.x menus wore their own menu theme, and with instant menu swaps where the 3.x application faded between menus. The rendered amendment that answers the developer's app review was authored against the PR's working branch and is verified there, but the merge had already recorded the pre-amendment state — the fix is implemented, gate-green, and verify-PASS on the working chain and not on trunk.

**Root Cause / Motivation.** The port's maaack-takeover flow passed its takeover-scoped criteria, and the developer's same-day app review then surfaced the render layer the takeover's instruments had not observed: the template's own surface shell (its empty background texture slot and the Subtitle/Version auto-labels), the theme carrier difference, and the absent fade behavior. The amendment implemented exactly that layer; the landing of already-verified content onto the post-merge trunk is this record's deliverable.

**Approach Chosen.** The verified amendment content lands as-is: the main-menu override's composition keys (the delivered menu theme carrier `themes/menu-theme.tres`; the washed background art behind the menu content via the template's `BackgroundTextureRect` + its wash child; the source title text "Cherokee Numbers Maze" with the template's runtime auto-fill neutralized; the Subtitle/Version chrome hidden), the menu family's carrier re-point on `ui/menus/BaseMenu.tscn` with the backdrop restored to full-rect anchors, the game-owned `MenuSwapFade` (a root-level CanvasLayer + overlay; the 3.x FadeOutIn behavior re-implemented in the current Tween idiom; serialized swaps; wired across the boot presentation, the menu↔slot-select edges, the sub-menu open/close, and the game→menu edge), and the start menu's music player streaming the ported source menu track.

**Alternatives Considered & Why Discarded.**
- *Amend the closed #43 record in place* — discarded: the record was delivered and closed at revision time; the delivered-record gate routes unnamed requirements to a new record, which this is.
- *Re-derive the landing from scratch* — discarded: the content is implemented and verified (the pre-split loops' receipts bind); re-derivation would discard executed verification of the same criteria.

**Key Design Decisions.**
1. The criteria set carries invariant from the validated amendment (the store's #43 record rounds: spec rounds 5–7, the plan amendment rounds, and the round-4 verify PASS all executed against this content pre-split; the receipts bind there).
2. The landing rides one PR onto the post-merge trunk; the branch's tree is content-identical to the verified state by construction and by diff.
3. The delivered title text is the 3.x render's text ("Cherokee Numbers Maze"); the record states the criterion, and the divergent pre-fix title is the state this change replaces.

**User Intent / Original Prompt.**
- 2026-12-07 (chat): "the startup screen/menu is not the same as the ported original's startup screen/menu" — the app-review observed failure.
- 2026-12-07 (chat): "all scenes need to render the same as the 3.x app; but the new maack framework is to be used; behavior is to be replicated; code is *NOT* to be cargo-culted."
- 2026-12-07 (chat): "use the xvfb approach to triage and remediate."
- 2026-12-07 (chat): "file a new PR to fix the incorrect filing" — the landing authorization after the #45 merge mis-filed the amendment.

## Not Included

- Anything beyond the amendment's own content: no rework of the delivered #43/#44 surface (the merge's recorded content stands; this record's landing adds the amendment delta only).
- The loop history's relocation: the pre-split rounds' receipts stay on the #43 record (the record rule); this record's validation record carries its own post-split rounds.

## Requirements

- **R-1.** Every player-visible surface SHALL render as the 3.x application renders it under identical capture conditions (fresh Xvfb virtual displays on both sides, identical pinned resolution): the start menu, slot-select, Options, How to Play, About, and the pause menu each carry the source surface's visual composition — the source menu backdrop (the washed background art) behind the menu content on every menu surface, the source menus' theme carrier (`themes/menu-theme.tres`), the source title text, and no template-look chrome (the Subtitle placeholder and version label absent from the render). The level surface's render parity is #44's standing criterion; the boot splash rides the ported config. (Trace: the developer's 2026-12-07 directives; the app-review rendered delta.)
- **R-2.** The app's menu-swap edges SHALL replicate the source's fade-out-in behavior as the source presented menu screens (the boot menu presentation, menu↔slot-select, sub-menu open/close, game→menu): a game-owned fade (4.x Tween idiom, not the source code carried) fades the outgoing surface out and the incoming surface in, serialized when swaps overlap. (Trace: "behavior is to be replicated"; the 3.x `show_ui` FadeOutIn.)
- **R-3.** The start-menu surface SHALL carry the source's menu-audio behavior: it plays the source menu-music track (the ported `audio/music-startmenu` asset) while presented. (Trace: "behavior is to be replicated"; the source `_Music` arrangement.)

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The start menu renders as the 3.x start menu under identical Xvfb capture conditions: the mean-abs pixel diff within the recorded bound (the recorded post-fix pair: 12.31/11.05, from the pre-fix ground 173.96/173.65; bound 40) | behavioral | dual Xvfb captures (the fixture frame vs the port capture) through the delivered metric; frames + metrics under `46/evidence/` (the executed captures bind from the #43 record's `43/evidence/render-parity-triage-20261207.md`) |
| SC-2 | Slot-select, Options, How to Play, About, and the pause menu each render as their 3.x counterparts within the recorded bounds (the recorded post-fix pairs: 6.50, 18.72, 12.78, 6.53, 17.98) | behavioral | the same dual-capture instrument per surface; the executed pair table + frames bind from `43/evidence/` |
| SC-3 | The menu-swap edges carry the fade: each edge class (boot presentation, menu→slot-select, sub-menu open/close, game→menu) shows the fade window, serialized on overlap | behavioral | at each driven edge, the overlay's tween/alpha sequence sampled live (the recorded samples: 0.267–0.999 per edge class; the mid-fade presses serialized) |
| SC-4 | The presented start menu plays the ported source menu track (the stream resource + playing state) and the chrome/composition carriers resolve structurally (the backdrop behind the content on the main menu and every framework sub-menu; no Subtitle/Version chrome; the runtime title text "Cherokee Numbers Maze") | behavioral + structural | runtime audio/reads + tscn inspection (the executed reads bind: the stream path + `playing=true`; the carrier reads `res://themes/menu-theme.tres` on all five surface classes; the chrome reads hidden) |
| SC-5 | The committed default-gate suite passes with the probe's fade-spanned return-edge settle (its observable unchanged) | behavioral | `bash scripts/run-tests.sh` from the repo root — exit 0 (the executed receipts: 32/32) |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| The #43 record's executed amendment rounds (the spec/plan validation + the round-4 verify PASS receipts, with the pre-split store `43/evidence/` captures) | The criteria set's grounding and the work's executed verification this record binds | satisfied |
| The trunk state (84c7121, the #45 merge) | The landing's base; the delta applies as the diff from the verified chain | satisfied |
| #31 (the gdmcp mandate), the delivered launcher Xvfb default | The authoring/runtime method already delivered | satisfied |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1, SC-2, SC-4 |
| R-2 | SC-3 |
| R-3 | SC-4, SC-5 |
| (the structural composition legs) | SC-1, SC-2, SC-4 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| The pre-split loops' receipts (the spec rounds 5–7, the plan amendment rounds, the verify round 4 PASS; the executed captures + the post-fix tables) | record + executed evidence | `.issues/43/audit/validation.yaml` + `.issues/43/evidence/render-parity-triage-20261207.md` (+ the frame set) | read 2026-12-07 (the receipts bind per the recomposition's split note) |
| The delivered diff (the amendment's five commits, tree-verified content-identical to the reviewed state) | code | the working chain (`4292a02`; the PR's head) | diff + the reviewer's verification 2026-12-07 |
| The post-merge trunk state | code | `origin/main` @ `84c7121` | fetch + read 2026-12-07 |

## Cost Frame

- **Per behavioral SC:** the Xvfb dual-captures + the runtime reads cost minutes each and are already executed (the receipts bind); re-running costs the same minutes; skipping re-execution costs nothing beyond the bound receipts' currency — the criteria set is the instrument class already validated, re-runnable per its recorded method.
- **SC-5's economics:** the committed suite's gate cost is the standing run.

## Edge Cases

- **Condition:** a swap is initiated while a fade runs. **Expected behavior:** the game-owned helper serializes (one transition completes before the next; no half-faded terminal state). **Resolution:** the recorded serialized mid-fade press.
- **Condition:** captures at mismatched resolutions/displays. **Expected behavior:** only same-resolution fresh-Xvfb captures compute the metric; a mismatch invalidates the capture. **Resolution:** the instruments' pinned-resolution records.

## Completion gate

Every success criterion above passes before this deliverable is complete — an all-or-nothing bar; partial implementation is not permitted. The issue's validation record owns the loop history.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
