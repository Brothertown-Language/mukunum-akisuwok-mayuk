# Plan — #64: the theme-level Button state-stylebox equalization (options rows, slot-select slots)

## 1. Goal

Implements the validated record `mukunum-akisuwok-mayuk#64` (approved for pr 2026-12-09 — the authorization carries plan → implement → verify → PR; the `needs-approval` label clears): it equalizes the `Button` state-stylebox vertical layout metrics in `mukunum-akisuwok-mayuk/themes/game_theme.tres` so a button's rendered line box does not change with its state, eliminating the active/inactive line-height divergence the 2026-12-09 reports (#64 options rows, #67 slot-select slots, routed into this record) name. The fix edits exactly the three bare-margin state rows the spec's diagnosis identifies (`styles/hover`, `styles/pressed`, `styles/disabled`); the delivered `styles/normal` and `styles/focus` rows and the referenced `ui/menus/focus-bar-style-box.tres` persist content-unchanged (R-3). Behavioral verification runs the #52 capture-loop discipline at the 1080p design baseline: per-state rendered captures of both reported surfaces plus corroborating gdmcp runtime reads. All evidence stores under the #64 record's evidence root (`.issues/64/evidence/`).

## 2. Execution surface

Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session root `/home/muksihs/git/mukunum-akisuwok-mayuk`). Branch: one feature branch named for the scope's primary issue (`feature/64-state-stylebox-equalization`, named per the git-workflow-branch card at branch time), cut fresh from the verified trunk tip (`main` — clean working tree at the current origin tip; the card's trunk-freshness step records the live tip SHA at provenance). Engine-file authoring routes exclusively through gdmcp (`.tools/gdmcp/bin/gdmcp`, the launcher `./launch.sh` under Xvfb providing the editor session; the `.uid` discipline and the edit-verification rule — every authoring batch reviewed against its returned output and the engine console — hold). The engine session's audio follows the root AGENTS.md capture mandate: the private campaign sink, the three-legged route verification, and the session's `pw-record` WAV dispositioned with the session's evidence root. The store surfaces (`.issues/64/evidence/`) commit through the store's own tooling. The theme fix's target rows are the sub-resources `StyleBoxEmpty_raex7` (disabled), `StyleBoxEmpty_w723r` (hover), `StyleBoxEmpty_3ddn3` (pressed) — each verified used by exactly one `Button/styles/*` row (grep evidence 2026-12-09), so margin additions to them touch no other theme consumer.

## 3. Items

**Item 1 — the state-stylebox equalization, verified on the options page (SC-1).**
- **Deliverable:** the gdmcp-routed edit to `mukunum-akisuwok-mayuk/themes/game_theme.tres` brings the three bare `Button` state rows into line with the delivered normal/focus vertical metrics: the `hover`, `pressed`, and `disabled` state styleboxes each carry `content_margin_top = 24.0` and `content_margin_bottom = 16.0` (with `content_margin_left = 24.0`, `content_margin_right = 24.0`, matching the delivered normal row's horizontal margins), leaving them draw-neutral (`StyleBoxEmpty`) so no new visual is introduced — only the layout metrics equalize. The delivered `styles/normal` (SubResource `"4"`), `styles/focus` (ExtResource `1_x88xt` → `ui/menus/focus-bar-style-box.tres`) rows and their referenced resources are untouched. One atomic commit carrying exactly this file (plus any `.tres` resave artifacts the engine route produces and their `.uid` payloads if generated).
- **RED:** the SC-1 instrument fails against the pre-fix tree: the options-page capture set (active state on each of the three volume rows in turn at 1080p) shows the active row's rendered text-line pixel extent unequal to the inactive rows', and the corroborating gdmcp runtime read reports unequal rendered heights across the rows. Executed pre-fix, the captures and read-backs are stored under the evidence root as the defect demonstration.
- **GREEN:** post-fix, the same instrument reruns: the three per-row captures show equal text-line pixel extents between active and inactive rows in all captures — zero tolerance, pixel-measured — and the runtime reads report equal rendered heights at the presented nodes. The engine console carries no compile or runtime error after the edit batch (the edit-verification rule).
- **Tier marks:** no authored test; instrument class = the #52 capture loop (rendered-pixel captures + gdmcp runtime reads), recorded dispatch evidence stored under the evidence root.
- **Instrument:** SC-1's instrument (the 1080p per-state capture set with text-line pixel extents measured per row, active on each of the three rows in turn, plus the corroborating `evaluate_runtime_expression` height reads).

**Item 2 — the slot-select verification on the delivered mixed slot-state matrix (SC-2).**
- **Deliverable:** no file change — the theme fix of item 1 is the mechanism this item verifies on the second reported surface. The slot-select capture set produced at 1080p: the ten slots in their delivered mixed enabled/disabled state, with the active state on an empty slot in one capture and on a data slot in another; per-slot text-line pixel extents measured per capture; the corroborating gdmcp runtime height reads at the presented slot nodes.
- **RED:** the SC-2 instrument fails against the pre-fix tree (captured pre-fix in the same defect-demonstration session as item 1's RED or re-executed): the active slot's rendered text-line extent differs from the inactive slots' in both the empty-active and data-active captures.
- **GREEN:** post-fix, both captures show equal extents between active and inactive slots — including the empty active slot — and the runtime reads report equal rendered heights. Daisy-chain: item 1's fix commit is this item's RED precondition's GREEN side; the item's RED evidence is the pre-fix tree's divergence, its instrument rerun against the post-fix tree.
- **Tier marks:** no authored test; instrument class = the #52 capture loop, recorded dispatch evidence.
- **Instrument:** SC-2's instrument (the two 1080p per-state captures, ten-slot pixel-extent measurement, the corroborating runtime reads).

**Item 3 — the preservation gate on the delivered normal/focus rendering (SC-3).**
- **Deliverable:** no file change — the structural preservation check executed over the post-fix tree: (a) the `Button/styles/normal` and `Button/styles/focus` rows in `themes/game_theme.tres` compared row-for-row against their delivered state (`git show 5d57014:...`), (b) `ui/menus/focus-bar-style-box.tres` as a whole compared content-identical to its delivered `5d57014` state. The diffs' outputs stored under the evidence root as the preservation gate log. If any engine-regenerated resave altered either referent, that is a content delta — the fix re-lands so the referents ride content-unchanged (R-3), never patched at verification time.
- **RED:** the check fails against any tree where the fix (or a resave) touched the delivered rows or the referenced resource — the diffs read non-zero deltas on the referents.
- **GREEN:** the two diffs read zero content delta on each referent against the pinned delivered commit, on the post-fix tree.
- **Tier marks:** no authored test; instrument class = fact checks (git content diffs), stored gate log.
- **Instrument:** SC-3's instrument (the two per-file preservation diffs against trunk `5d57014`, zero delta each).

## 4. Dependency order

Item 1 precedes items 2 and 3: its fix commit is the post-fix tree both verification items read; item 1's RED evidence is captured pre-fix (the defect demonstration), so the capture session must run before the fix lands within the same campaign. Item 2 and item 3 are independent of each other and both verify item 1's delivered state: item 2 exercises SC-2's second reported surface, item 3 asserts SC-3's preservation invariant. The PR gate runs last: the committed gdUnit suite (item: the full suite runs green this session per the git-workflow-pr card's item (b)) plus the fresh-context verify dispatch ride at cycle time, on the branch's final state.

## 5. Traceability

| Item | SC(s) |
|---|---|
| Item 1 | SC-1 (mechanism + options verification), R-3's untouched-row premise |
| Item 2 | SC-2 |
| Item 3 | SC-3 |
| gdUnit suite + verify dispatch (cycle-time gate, no own SC) | the PR checklist's structural/verification bar |

Every SC covered; no orphan item (items 2 and 3 are verification items with no file change — their deliverable is the executed evidence).

## 6. Verification summary

No authored tests anywhere in the plan — the instruments are the spec's own: recorded dispatch evidence (the #52 capture loop's captures + runtime reads: items 1 and 2) and fact checks (the preservation diffs: item 3). Heavy tiers: none authored; the capture instruments run at cycle time on demand through the launcher route (Xvfb, 1080p baseline, 4K/720p presence discipline holds for any launcher session per the SOP), never as a default suite run. Cycle-time runs: the committed gdUnit suite via `bash scripts/run-tests.sh` (green required for PR creation), the preservation gate, the fresh-context verify dispatch. Evidence disposition: all captures, reads, gate logs, and the session audio WAV store under `.issues/64/evidence/`.

## 7. Status boundary

No STATUS fields or completion markers in this plan — implementation state lives in the pipeline; measured loop history lives in the #64 record's validation record.
