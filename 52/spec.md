# [SPEC] Part 4 — assembly: the dead-file deletions, the whole-tree gates, the display-parity capture suite, and the parity record

## 1. Intent and Executive Summary

**Problem Statement.** After #49/#50/#51, the point's work is distributed across the point's serialized parts and two classes of residue remain: (a) the dead files — the 8 dead font resources (seven per-size wrapper `.tres` files plus the `fonts/data/CherokeeHandone-data.tres` wrapper) plus the predecessor theme — still exist though no live surface references them, and (b) no corpus-level instrument has demonstrated the point's display contract: the delivered chrome preserved, the design's size ladder rendered at the donor art values through the new system, and the whole tree carrying the per-node-override end state R-2 defines (zero per-node font/outline carrier rows across game-owned `*.tscn` with the design's one sanctioned TitleLabel size carrier standing — #50's R-2 designed exception) and zero dead references.

**Root Cause / Motivation.** The distributed ownership deliberately parked deletions here (no mid-chain dangling-reference window before every consuming surface has migrated) and the developer's process contract ends with the directing agent reviewing assembled results — instruments must exist for that review to be evidence rather than assertion. The developer's display-parity contract ("display parity based on the modern 4.x recommendations", minor pixel deltas accepted) needs one executed record stating per-site parity and the accepted deltas.

**Approach Chosen.** This part executes on the assembled chain: it deletes the dead files (`themes/menu-theme.tres`, the seven per-size wrapper `.tres`, `fonts/data/`'s wrapper `.tres`, the unreferenced `assets/fonts/CherokeeHandone.ttf` duplicate, and `ui/hud/PlayerHud-StyleBoxFlat.tres`), runs the whole-tree structural gates (zero font references, the whole-tree per-node-override gate at its R-2 form in game-owned surfaces — zero per-node font and font-outline carrier rows with the design's one sanctioned TitleLabel size carrier standing, `fonts/` holding exactly the `.ttf` + `.import`), captures the six presentation screens (main menu, slot select, how-to-play, about, options, HUD in game — its gameplay and paused states both captured) at the 1080p design baseline under the launcher (with 4K and 720p presence checks per the SOP display discipline), executes the per-site parity record (donor art values ↔ live engine read-backs ↔ captured pixels ↔ accepted deltas), and runs the full committed suite as the point's closing bar.

**Alternatives Considered & Why Discarded.**
- *Each part deletes the resources it references* — discarded: `-48` is referenced by both #50's and #51's surfaces; split deletion collides or double-deletes; single ownership here is the clean seam.
- *Defer deletion to general hygiene* — discarded: dead files ship in the PR and the mandate says dead code is deleted as part of the change that orphans it; the point is that change.
- *1080p-only captures* — discarded: the SOP display-check discipline verifies 4K/1080p/720p; `canvas_items` scaling behavior is part of the display contract #46's 4K triage already caught once.

**Key Design Decisions.** The gate scope for the whole-tree per-node-override gate and the dead-reference gate is the shipped-surface universe #49's R-1(a) defines — the eleven game-content trees plus `project.godot` plus the template content the flow consumes; the vendored template addon's own internal rows are consumption surface, not this point's files; the sweep's file-scoped exceptions are the two PNG-content directories (`ui/backdrops/*.png`, `ui/9patch/`) — and before R-1's deletions run, R-1's premise (zero references) is established by the same reference sweep over that full universe minus the doomed set itself — the wrapper files', the data wrapper's, and the old theme's own internal rows are what the deletions remove; the sweep's reference-gate object is every other surface binding them, under R-2's checker scoping (the checker's registered scan rows ride #51's sweep object; its own needles excluded). The parity record's accepted-delta rows record what the point's design already accepts (dropped 3.x spacing compensations; renderer raster/metric differences). Evidence artifacts (captures, parity table, gate outputs, suite report) store under this record's store evidence root.

**User Intent / Original Prompt.** Dated 2026-12-07, this session: "break this down into a set of proper specs… and when they are all done you review the results for any issues needing additional specs or correction." / "we need display parity that is based on the modern 4.x recommendations for proper modern Godot." / "minor pixel size differences are in scope" / "none of the naming needs to remain the same across all resources and scripts."

## 2. Not Included

- Any scene/theme authoring beyond the deletions this part owns — #49/#50/#51 own every edit before this part runs.
- New defect repair — gate failures route to the directing agent's review, which files or extends specs (umbrella R-5); this part's own scope is instruments + deletions only.
- Audio and save-machinery surfaces — the umbrella #48's recorded ledger (sequenced future points).

## 3. Requirements

- R-1. (Engine-file work routes through gdmcp with the repo's `.uid` discipline; the acceptance pack is the umbrella #48's final-review consumer, not this part's deliverable.) The dead files SHALL be deleted after #50/#51's gates confirm their surfaces reference none: `themes/menu-theme.tres`, `fonts/CherokeeHandone-{48,64,96,128}.tres` and `fonts/CherokeeHandone-{64,96,128}-outlined.tres` (7 files), and `fonts/data/`'s wrapper `.tres`, and the unreferenced `assets/fonts/CherokeeHandone.ttf` duplicate and `ui/hud/PlayerHud-StyleBoxFlat.tres` — leaving `fonts/` as exactly `cherokee_handone.ttf` (+ its `.import` sidecar, tracked). The `fonts/data/` indirection SHALL end: #49's rename leaves the single direct import at `fonts/cherokee_handone.ttf`, and this part's deletions remove the wrapper set that used to indirection it.
- R-2. Whole-tree gates SHALL hold: zero `CherokeeHandone-` wrapper references and zero `menu-theme.tres` references across all game-owned surfaces — `*.gd|*.tscn|*.tres|*.py` + `project.godot`. The checker surface's scoping (`scripts/check_p4_presentation.py`, the sibling parts' precedent under umbrella #48's R-3): the gate's object is the checker's registered scan-surface rows (whose batch-invalidated path forms are #51's checker sweep's object), not the checker's own assert-zero needle literals (its `"menu-theme.tres"` search strings and docstring mention) — those stay valid as guard content after the deletions; zero `.py` outside the checker carries the tokens (verified); zero `theme_override_fonts`, `theme_override_colors/font_outline_color`, and `theme_override_constants/outline_size` rows across game-owned `*.tscn` (the HUD's removed outline classes; the menus' per-node ink and fill rows are the #50-retained class and stand), plus the `theme_override_font_sizes` carrier class gating exactly-one across game-owned `*.tscn` — the template entry's TitleLabel `font_size = 128` instance override at `scenes/menus/main_menu/main_menu.tscn`, #50's R-2 designed exception (the consumed template base scene sets its own `theme_override_font_sizes/font_size = 48` carrier on that node; a base override outranks every theme-served size, so the instance row is the design's sanctioned mechanism — every other game-owned `*.tscn` carries none); `themes/` holding exactly `game_theme.tres`.
- R-3. The six presentation surfaces SHALL be captured as rendered pixels under the launcher at the 1080p design baseline — main menu, slot select, how-to-play, about, options, and the HUD in its game context (the HUD leg captures both its gameplay state and its paused state as two files: the Paused overlay renders only while the game is paused — `main/Main.gd`'s pause handler is the sole unhider (`playerHud.pauseMenu.visible = true` only inside `_on_World_pause_level`; `scenes/hud/player_hud.gd` only ever hides the overlay) — and the parity record's Paused row rides that paused-state capture) — with 4K and 720p presence checks at the SOP discipline; each capture is a file stored under this record's evidence root.
- R-4. A parity record SHALL be executed and stored: one row per migrated text node (the site universes pinned by #50's and #51's R-2 node enumerations, consuming #49's pinned values by reference), each row carrying the donor art value, the live engine read-back (liveness-consistent probe), the capture's demonstration, and the accepted rows — per-node delta rows (spacing-derived line-height shifts, renderer metric/raster differences) plus the design's one chrome-level accepted delta (#49's `Button` focus-row uniformity: the delivered-look delta across template chrome, accepted in #49's record and demonstrated by the entry's capture) — the record stating explicitly which deltas the design accepts and why.
- R-5. The full committed gdUnit suite SHALL run green as the closing bar.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `fonts/` holds exactly the `.ttf` and `.import`; `fonts/data/` no longer exists; the 7 wrapper resources, `menu-theme.tres`, the unreferenced `assets/fonts/CherokeeHandone.ttf` duplicate, and `ui/hud/PlayerHud-StyleBoxFlat.tres` are absent | structural | `find mukunum-akisuwok-mayuk/fonts -type f` + `test` checks for the deleted paths |
| SC-2 | Whole-tree gates green: zero wrapper/`menu-theme` references over the R-2 file set (the checker scoping per R-2); zero `theme_override_fonts`/`font_outline_color`/`outline_size` rows and exactly-one `theme_override_font_sizes` row over game-owned `.tscn` — the designed #50 R-2 TitleLabel carrier, asserted at its sole site (`scenes/menus/main_menu/main_menu.tscn`); the #50-retained ink/fill class stands; single theme file | structural | the R-2 grep sweep's outputs — its file set per R-2, checker scoping per R-2, the exactly-one leg naming the designed row's site and asserting no secondary carrier row — stored as gate logs under this record's evidence root |
| SC-3 | The six surfaces' captures exist at 1080p — the HUD's gameplay and paused states both file-captured — with 4K and 720p presence checks, captured via the launcher under gdmcp's engine session | behavioral | the capture files present under the evidence root with the launcher session log; each capture showing the surface at its expected composition |
| SC-4 | The parity record exists, executed: one row per migrated text node per R-4's pinned universes, each carrying donor value ↔ read-back ↔ capture, with the accepted-delta rows stated | behavioral | the parity record file under the evidence root, its row count and rows compared against #50's and #51's R-2 node enumerations; each row's read-back produced by the liveness-consistent probe output |
| SC-5 | The full committed suite runs green on the assembled chain | behavioral | `bash scripts/run-tests.sh` report under `mukunum-akisuwok-mayuk/reports/report_N/` with zero failing tests |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #49 | The theme of record whose file set this part makes final (`menu-theme.tres` deletion) | pending (part of the point) |
| #50 + #51 | Their zero-reference gates precede this part's deletions; their migrated surfaces are this part's capture subjects | pending |
| #48 | Umbrella; the directing agent's final review consumes this part's acceptance pack | satisfied |
| #43/#46 (delivered) | The flow and look contracts the captures verify hold | satisfied |
| #44 (delivered) | Its capture-methodology precedent (side-by-side rendered evidence) | satisfied |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Current trunk wrapper-file set (`fonts/` seven wrapper `.tres` + `fonts/data/`'s wrapper; theme file) | code | mukunum-akisuwok-mayuk/fonts, themes | read live 2026-12-07 |
| The checker's assert-zero needle content (repo-root `scripts/check_p4_presentation.py`: the `"menu-theme.tres"` search strings + docstring mention at lines 6/53/54 — guard content retained after the deletions; the only token-carrying `.py` among the root checkers) — the R-2 scoping's ground | code | scripts/check_p4_presentation.py | read live 2026-12-08 |
| SOP display-check discipline (4K default launch, three SOP sizes) | repo doc | AGENTS.md root (engine tooling); docs/godotengine-directory.md | read live 2026-12-07 |
| #46 delivered record (the accepted-look base its captures hold stable) | store spec | .issues/46/spec.md | read live 2026-12-07 |
| Donor art values (per-site sizes / outlines / colors) | code (read-only sibling) | ../NumbersMaze.godot/{ui,nodes,fonts} | read live 2026-12-07 (2026-12-07/08 session) |

## 8. Cost Frame

Per-SC verification economics:

- SC-1 (deletion inventory): acting costs file `find`s and `test` checks (seconds); skipping it ships a dead file the gates elsewhere assume gone — the point's file-set contract silently broken.
- SC-2 (whole-tree gates): acting costs the R-2 grep sweep incl. the checker-scoping leg (minutes); skipping it ships dead references and surviving per-node overrides — the mandate's two core outcomes unverified while every local gate passes.
- SC-3 (capture suite): acting costs one launcher session incl. the paused-state capture (tens of minutes — the batch's most expensive single step); skipping it leaves the displays contract-undemonstrated, the delivered look never rendered as pixels once in this corpus.
- SC-4 (parity record): acting costs the probe outputs plus the record's storage (minutes per node universe, folded into the same engine session); skipping it leaves the parity claim unrecorded — the developer's display-parity contract has no executed statement.
- SC-5 (suite run): acting costs one `run-tests.sh` cycle (minutes); skipping it lets a migration regression into the committed suite pass unobserved.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A capture shows a chrome delta outside the accepted-delta rows (e.g. a template widget changed where a preserved row was dropped) | The pack flags it; the directing agent triages to a spec (umbrella R-5) — no silent acceptance, no silent repair | R-5 + the acceptance pack's explicit delta rows |
| A deleted path still resolves at run time (a stale `.godot/` cache row) | The gates grep tree sources; the import cache regenerates headlessly; a residual cache row is cache state, not a source reference | the import-pass lifecycle #36 owns; cache is transient |
| The capture session's display differs between sizes and reveals a scaling divergence | The SOP discipline's purpose: a finding at review, not a gate failure to negotiate | The dev-review precedent (#46's 4K triage) |
| The parity record's read-back and the capture disagree (probe says 64, pixels say otherwise) | The pixels rule — a probe's returned value is never render evidence; the mismatch is a finding | The liveness ruling's rendered-pixels clause |

## 10. Completion gate

Every success criterion above passes before this part — and with it the point — is complete; partial implementation is not permitted.

---

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
