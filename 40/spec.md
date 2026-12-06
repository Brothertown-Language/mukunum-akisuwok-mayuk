# [SPEC] Godot 3.x→4.7+ conversion — P5: harness completion + parity regression

## 1. Intent and Executive Summary

**Problem Statement.** The conversion ladder's closing evidence does not exist yet as assembled-game parity. The P1–P4 cycles are delivered (PRs #26/#29/#32/#35) and every point's own instruments went green in its cycle, but the four P5-scope surfaces stand unproven corpus-wide: (1) the source scratch-harness traversal pattern (`misc/TestScene.gd/.tscn` — read live: seeded `map.level=16` generation, `randomPortal` walk, dice spawned at portals with `rng.seed=map.level`, `dieTracker.in_play()`/`chain_completed()` observations) has no expression on the committed gdUnit surface — `test/` carries the loop-stage asserts (#30's anchors) but no scenario drives the pattern's traversal shape; (2) the migration roadmap's trap table (8 rows, the compiles-but-behaves-differently class) holds per-phase instruments but no recorded corpus-wide regression pass — no trap-table sweep report exists (the only `consolidated-sweep.txt` in the store is #11's P1 asset-census record, not the trap sweep); (3) the roadmap's target state names "a real menu→game→back launch" as the template-path probe, and today's wired-path evidence (`test/P4WiredLoopProbe.gd`, read live) reaches the play session with `SceneLoader.debug_enabled = true` and by instantiating `Main.tscn` into the test tree directly — the assembled-flow walkthrough (menu → start → in-game → back to menu) has no committed scenario; (4) no full committed-instrument run is recorded as the shipped corpus's closure bar, and two recorded-wiring facts need the closure pass to hold: the migration-scan's P2 evidence classes only pass at `--ticket 27` (verified live 2026-12-05 — default `--ticket 11` pointage fails `collision-evidence`/`mapping-evidence` because the P2 evidence files live under #27), and the derived views diverge from the store today (`docs/migration/roadmap.md` shows `P4 selected` against the closed #33 — the SC-2 checker's live FAIL; root `ROADMAP.md` shows #15 `open (needs-approval)` against the closed store record and carries #30/#33 pending-table rows already delivered).

**Root Cause / Motivation.** The migration roadmap (design of record, #24) stages P5 — "harness completion + parity regression" — as the conversion's final point: its seams line says it consumes all prior points' exit evidence, and its exit-evidence line names the trap-table sweep report, the SC-2/SC-3-class instruments green on the assembled game, and the [BITROT] #23 disposition. P3's spec parks the scratch-harness port and the parity gates here (its loop-driver asserts are "P5's regression anchors"); P2's spec parks the parity regression and corridor sweep; P4's spec parks the trap-corridor sweep and launch-parity gates. P4 delivered 2026-12-04 (PR #35 merged; #33 closed), so P5 is the phase graph's next point — this filing selects it under the rolling workflow contract ("select a roadmap point → spec that point against the live codebase as it then stands"). #23 closed early (2026-12-03, on its own record's grounds: the requirement delivered at P1/P2 and instrument-verified on trunk), so its corpus constraint rides this phase as a re-verification, not a closure action.

**Approach Chosen.** Per the roadmap's P5 lines and the corpus as P1–P4 delivered it: the scratch-harness pattern ports onto the committed gdUnit surface (a suite drives the pattern's behaviors — seeded generation, portal dice, traversal — and asserts the P3 loop-state claims at the traversal's states, the corridor-scale companion to GameLoopTest's committed stage coverage); the trap-table sweep runs every row's committed instrument against the shipped corpus and records the per-row sweep report under this ticket's store evidence root; the assembled-game launch probe (menu → start → in-game → back to menu) lands as a suite scenario under `scripts/run-tests.sh`; the committed instrument set (scan/checker classes at their recorded wiring) re-runs green as the conversion's closure bar; the TileMap-class re-zero re-verifies the #23 constraint; and the derived views re-derive at cycle close (P4 → delivered/PR #35; P5 → delivered; the stale root rows repaired), checker green across all modes.

**Alternatives Considered & Why Discarded.**
- *Declaring the conversion closed on P1–P4's per-phase green* — discarded: the roadmap names P5 the closure point with its own exit-evidence bar (the sweep report + the assembled-game probe); per-phase green never re-derives as corpus-wide parity, and the live SC-2 checker FAIL (P4 marker vs the closed #33) shows the record's closing pass is due.
- *Keeping the scratch scene as the traversal instrument* — discarded: an instrument must be agent-runnable; the committed harness (`scripts/run-tests.sh`, #3's contract) is the instrument surface, a manual editor-run scene evidences nothing an agent can execute, and the roadmap's P5 scope names the port as undone work.
- *Driving the launch probe outside the gdUnit suite (a bespoke headless launch script)* — discarded: the committed runner is the sanctioned instrument path; the scene-swap constraint inside the test tree is a harness composition detail the P4 probe already demonstrates handling (loader debug composition, suite-safe teardown), not a reason for a parallel runner surface.
- *Rewriting the per-phase scan classes for the sweep* — discarded: the classes exist and are wired (P1/P2/P3 modes, checkers for P4); the sweep executes them and records verdicts — a rewrite would risk the recorded baseline semantics the delivered tickets' evidence carries.

**Key Design Decisions.**
1. **The traversal port asserts the P3 anchors as the traversal's states.** The suite drives the scratch pattern's behaviors (seeded `generate()`, portal walk, dice at portals, in-play/chain observations) and re-asserts the #30-recorded anchor classes (tracker accounting, chain completion, challenge advance, the save/load states) at the traversal's observation points — the corridor-scale expression riding GameLoopTest's committed stage coverage, not a re-implementation of its scenarios. Trade-off: one more scenario family — bought for the roadmap's "port the scratch-harness pattern" line landing as committed evidence.
2. **The scratch scene retires in the port change.** `misc/TestScene.gd/.tscn` (+ their `.uid` sidecars; `TestMarker.tscn` follows if sole-consumer — verified live: no referents outside the pair beyond the gdUnit class-name substring coincidence) are removed in the same change that lands the port, per dead-code removal in the change that orphans them. Trade-off: the manual visual runner goes — the committed suite is the instrument; the read-only sibling `NumbersMaze.godot` keeps the original pattern.
3. **The launch probe is a suite scenario; its harness composition is plan-level.** The asserted surface is the flow's completion states — the template entry's wired play path, the session start, in-game loop states, the return-to-menu edge — headless under the vendored binary through `scripts/run-tests.sh`. Trade-off: scene-swap handling detail deferred to the plan — bought for the spec/plan boundary the pipeline keeps.
4. **The sweep is instrument-executed and report-recorded.** Each trap row runs its committed instrument class (the suites' relevant scenarios + the scan/checker classes at their recorded wiring); the report records under this ticket's store evidence root (the P1 instrument-evidence convention), one row per trap row with its instrument named. Trade-off: one sweep entry — bought for a verifiable closure bar the roadmap's exit evidence names.
5. **The #23 record takes no action.** Its record closed 2026-12-03 on its own grounds (requirement delivered at P1/P2, instrument-verified on trunk); the roadmap's "[BITROT] #23 closable" exit-evidence line predates that resolution. The sweep's TileMap-class re-zero is the constraint's dated evidence on the shipped corpus — reopening a delivered ticket is the developer's authority alone. Trade-off: the roadmap line reads historical — bought for the record-true ticket state.
6. **The derived-view re-derivation rides this cycle's delivery PR** (the #30/#33 precedent): `docs/migration/roadmap.md` markers (`P4 delivered`/PR #35, 2026-12-04; `P5 delivered`/this ticket) and root `ROADMAP.md`'s rows re-extract from the store — repairing the live divergences (the P4 marker's `selected` vs the closed #33; #15's open/needs-approval row vs the closed record; the #30/#33 pending-table wording; the staging line and the Not-yet-spec'd P5 line against the completed ladder). Trade-off: none — the store-first contract's mechanic.

**User Intent / Original Prompt.** (verbatim, dated)
- "file spec for next step in the migration roadmap" (2026-12-05 — this spec stage's order; P5 is the next point per the rolling workflow contract)
- "so maybe we do 'migration roadmaps', then select each point on the roadmap to create the issues for, implement the issues, then select the next point on the roadmap for follow up specs. this way the specs are always spec'ed against the live codebase as we go along." (2026-12-02 — the rolling workflow contract)
- "the migration needs to be handled in spec'ed phases so that the agent isn't trying to do everything all in one session" (2026-12-02)
- "it should be a step in the plan to migrate from deprecated features to the newer ones like TileMapLayer" (2026-12-02 — the modernization mandate's origin)

## 2. Not Included

- Corpus behavior changes beyond the scratch-scene retirement and the test-suite additions — P5 is the verification/closure phase; the conversion's content is P1–P4's delivered state (the store-first derived-view edits land with the delivery PR, the established mechanic).
- A closure or reopen action on the #23 record (or any other delivered ticket) — the sweep is evidence, not ticket state; reopen authority is the developer's.
- Mohegan language-content replacement (founding record #1's content gates) — unchanged standing exclusion.
- Export presets and itch publishing — unchanged exclusions.
- Any modification of the source repo `NumbersMaze.godot` — read-only dependency.
- Release/version-tagging beyond the cycle's own delivery PR (the v0.1.0-dev line is the release flow's property).

## 3. Requirements

- **R-1.** The source scratch-harness traversal pattern SHALL be ported onto the committed gdUnit surface: a suite scenario drives the pattern's behaviors — the seeded generated level, the portal walk, dice spawned at portals, the in-play/chain observation points — and asserts the P3 loop-state claims (the #30-recorded anchors) at the traversal's states; the retired scratch scene (`misc/TestScene.*`) leaves zero referents corpus-wide.
- **R-2.** The trap-table regression sweep SHALL run every roadmap trap row (rows 1–8) against the shipped corpus through its committed instrument class, and the per-row verdicts (row, instrument, verdict) SHALL be recorded as the sweep report under this ticket's store evidence root.
- **R-3.** The assembled-game launch probe SHALL execute the template path — menu → start → in-game → back to menu — headless under the vendored binary through `scripts/run-tests.sh`, asserting the flow's completion states on the wired surfaces P4 delivered.
- **R-4.** The committed conversion instrument set SHALL exit 0 against the shipped corpus as the conversion's closure bar: `scripts/check_p1_spine.py --settings/--input-map/--formats/--autoloads/--converter-evidence`, its migration-scan re-zeros at the recorded evidence wiring (`--ticket 27` — the P2 evidence files live under #27), and `scripts/check_p4_presentation.py --sc2/--sc4/--sc8`.
- **R-5.** The corpus SHALL carry zero TileMap-class usage (scene rows and code references) on the shipped tree — the #23 record's constraint re-verified in the sweep (the record stays closed; no ticket action).
- **R-6.** At cycle close the derived views SHALL re-derive against the store: `docs/migration/roadmap.md`'s progress table (`P4 delivered`/PR #35, 2026-12-04; `P5 delivered`/this ticket) and phase-graph cell, and root `ROADMAP.md`'s rows and staging/narrative claims (#33 closed/delivered with PR #35; #15 closed per the store; the #30/#33 pending-table wording resolved; the ladder-complete state), with the derivation checker green across all modes.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The gdUnit traversal suite executes the scratch pattern's behaviors (seeded generate → portal walk → dice at portals → in-play/chain observations) and asserts the P3 loop-state claims at the traversal's states; the corpus carries zero `TestScene`/`TestMarker` referents outside the sibling source repo | behavioral + structural | the gdUnit suite through `scripts/run-tests.sh`, exit 0; a referent grep, exit 0 |
| SC-2 | The trap-table sweep report is recorded under this ticket's store evidence root covering rows 1–8, each row carrying its instrument and verdict, and the sweep run exits 0 | structural | the sweep run + the recorded report (one verdict row per trap row), exit 0 |
| SC-3 | The assembled-game launch probe completes menu → start → in-game → back to menu headless under the vendored binary | behavioral | the gdUnit launch-probe suite via `scripts/run-tests.sh`, exit 0 |
| SC-4 | The committed instrument set exits 0 on the shipped corpus: the five `check_p1_spine.py` modes, the migration-scan re-zeros at `--ticket 27`, and the three `check_p4_presentation.py` modes | structural | each instrument run's exit code, 0 |
| SC-5 | Zero TileMap-class usage corpus-wide (scene rows + code references) on the shipped tree | structural | the migration-scan classes (`--ticket 27` wiring: `tilemap-scene-rows`, `map-code-refs`) exit 0 |
| SC-6 | The derived views match the store: the roadmap markers (`P4 delivered`/PR #35; `P5 delivered`/this ticket), root `ROADMAP.md`'s repaired rows and narrative claims, checker green | structural | `python3 scripts/check_migration_doc.py --sc1 --sc2 --sc3 --prose`, exit 0, + a scripted prose-state scan, exit 0 |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Migration roadmap (delivered, #24) | the P5 lines, the trap table, the target state, the rolling workflow contract | satisfied (closed, PR #25; read live 2026-12-05) |
| #3 (gdUnit harness, delivered) | the committed runner (`scripts/run-tests.sh`) every scenario rides | satisfied (closed, PR #22; runner read live 2026-12-05) |
| #11/#27/#30/#33 (P1–P4, closed) | the delivered corpus, the P3 loop-state anchors, the P4 wired-path probe, the committed instrument set and its wiring | satisfied (closed; PRs #26/#29/#32/#35 merged; suites/scans read live 2026-12-05) |
| #23 ([BITROT], closed 2026-12-03) | the corpus constraint this phase re-verifies; no ticket action | satisfied (record closed; constraint read live 2026-12-05) |
| #8/#9/#31 (engine tooling; gdmcp authoring mandate) | the authoring route for the new/edited engine files (suites, retired-scene removal) and the `.uid` tracking rule | satisfied (on trunk; mandate read live 2026-12-05) |
| #15 (engine reference, delivered) | the curated 4.7+ API facts the suite scenarios consult | satisfied (closed, PR #39 merged 2026-12-05) |
| #11's instrument-evidence convention | the store evidence root the sweep report records under | satisfied (record read live 2026-12-05) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-6 |

Every requirement traces to at least one SC; every SC traces to at least one requirement — no orphans in either direction.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Migration roadmap P5 lines + trap table + target state | project doc | `docs/migration/roadmap.md` §P5, §Trap table, §Target state | read live 2026-12-05 |
| The scratch-harness pattern (port input) | game code | `mukunum-akisuwok-mayuk/misc/TestScene.gd` (40 lines: `map.level=16`, `generate()`, `randomPortal`, seeded portal dice, `dieTracker.in_play()`/`chain_completed()`) | read live 2026-12-05 |
| The committed loop-stage anchors | delivered game code | `mukunum-akisuwok-mayuk/test/GameLoopTest.gd` (8 scenarios: spawn/pickup/spin-lock/steering/chain/contact-payload/advance+save/teardown) | read live 2026-12-05 |
| The wired-path probe's composition limits | delivered test code | `mukunum-akisuwok-mayuk/test/P4WiredLoopProbe.gd` (`debug_enabled = true` at :138; direct `Main.tscn` instantiation) | read live 2026-12-05 |
| The suite inventory | delivered test code | `test/`: AutoloadRegistrationProbe, CollisionBodyProbeTest, DieFaceTest, GameLoopTest, LevelSpineTest, P4WiredLoopProbe, ProjectLoadTest | read live 2026-12-05 |
| The committed instrument set + wiring | repo scripts | `scripts/check_p1_spine.py` (modes at :837–861; DEFAULT_TICKET=11 at :57), `scripts/check_p4_presentation.py` (`--sc2/--sc4/--sc8` at :97–99), `scripts/run-tests.sh` | read live 2026-12-05; executed live 2026-12-05 (P1 modes + P4 modes exit 0; default-pointed migration-scan fails `collision-evidence`/`mapping-evidence`; `--ticket 27` exits 0) |
| The live checker divergence | repo checker | `python3 scripts/check_migration_doc.py --sc2` — FAIL: `P4: marker 'selected' contradicts store state of #33 (closed)` | executed live 2026-12-05 |
| #30's spec (the anchors' record) | store record | `.issues/30/spec.md` (§1 decisions 5/7; §4 SC-8..SC-10; §2 exclusion naming P5) | read live 2026-12-05 |
| #23's record + closure grounds | store record | `.issues/23/spec.md` (promotion path; "closed 2026-12-03, close_reason: completed") | read live 2026-12-05 |
| Store ticket states | store records | `.issues/*/issue.yaml` (#15, #30, #33 closed; #5/#14 open) | read live 2026-12-05 |
| Delivery PR state | remote tracker | PRs #26/#29/#32/#35 (P1–P4) merged; PR #39 (#15) merged 2026-12-05 | read live 2026-12-05 (`gh pr list`) |
| The sweep's non-equivalent namesake | P1 evidence | `.issues/11/evidence/consolidated-sweep.txt` (the P1 asset-census consolidated sweep, 2026-12-03) | read live 2026-12-05 |

## 8. Cost Frame

- **SC-1/SC-3** (behavioral suites): acting — one suite family each through the committed runner (seconds-scale per scenario, the P2–P4 pattern); skipping — the roadmap's core-loop and launch-probe target-state lines go unevidenced and P4's debug-composition probe stays the only wired-path evidence.
- **SC-2** (sweep report): acting — one sweep run + report record; skipping — the "every trap row verified against the shipped corpus" exit-evidence line never exists, and the trap table stays a per-phase claim with no corpus-wide date.
- **SC-4** (instrument set): acting — one scan/checker pass (~seconds); skipping — the closure bar is asserted, never run, and the `--ticket 27` wiring nuance stays undiscovered until a future red.
- **SC-5** (TileMap re-zero): acting — rides the sweep's scan classes; skipping — the #23 constraint's closing evidence on the shipped corpus never lands.
- **SC-6** (derived views): acting — one checker pass; skipping — the record keeps its live divergences (the P4 marker vs the closed #33) exactly on the transition this cycle exists to close.

## 9. Edge Cases

- **Condition**: a sweep row's instrument fails on the shipped corpus (a regression against a delivered phase's claims). **Expected behavior**: the failure blocks this ticket's completion gate (the conversion does not close); the finding routes to the developer as the remediation decision (an amendment against the delivering ticket or a defect record). **Resolution**: the gate is re-run to green after the remediation lands — the sweep report's dated rows are the before/after.
- **Condition**: the launch probe's scene swap cannot run live inside the test tree (the loader's `change_scene` path vs the gdUnit tree). **Expected behavior**: the probe drives the wired transition surfaces with the suite-safe composition (the P4 precedent: loader debug mode, wired handler boundaries) and asserts the flow's completion states — session start, in-game states, the re-entered menu flow. **Resolution**: composition is plan-level; the asserted states are the criterion.
- **Condition**: the traversal's seeded generation draws a maze whose layout differs from the scratch driver's classic run. **Expected behavior**: the suite seeds `map.level` like the scratch pattern (`rng.seed=map.level`), so the asserts ride deterministic accounting (in-play counts, chain completion, challenge matching), not layout coordinates. **Resolution**: stated here so no assert silently depends on a specific maze.
- **Condition**: `user://` slot files carry content from prior cycles. **Expected behavior**: save-state asserts read current content post-write (the #33 probe's precedent), not a pristine state. **Resolution**: recorded so the suites assert post-condition content.
- **Condition**: the retirement grep finds a referent outside the `misc/` pair (a scene path, a preload, a `.uid` edge). **Expected behavior**: the retirement removes the scene files plus their sole-consumer referents in the same change — no dangling edge survives. **Resolution**: the referent grep in SC-1's instrument asserts zero.

## 10. Completion gate

All six success criteria pass before the deliverable is complete; partial implementation is not permitted. The behavioral suites through `scripts/run-tests.sh`, the sweep report, and the structural scan/checker instruments constitute the cycle's evidence; the parity gates closing on SC-4's green set is the conversion ladder's end, and SC-6's re-derivation is the record's closing entry.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
