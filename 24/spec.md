# [SPEC] Godot 3.x→4.7+ conversion — migration roadmap document (P0)

## 1. Intent and Executive Summary

**Problem Statement.** The Cherokee Numbers Maze conversion (Godot 3.x→4.7+, staged by #11) is confirmed (2026-12-02 discussion) as a phased, multi-spec workflow driven top-down: a migration roadmap → select a point → spec it against the live codebase → implement → re-select the next point — with specs written at selection time so each describes the tree as it then stands. Nothing durable yet owns that design: the phase graph, the deprecated-to-current modernization mandate, the maaacks template ownership map, the compiles-but-behaves-differently API trap table, and the evergreen maintenance rules exist only in session discussion and a research card. Without a design-of-record on disk, every later phase spec re-derives its context and the design drifts.

**Root Cause / Motivation.** The developer's discussion drove the conversion's shape and then ordered it carried to PR; per this repo's documentation discipline (#12 precedent — the root ROADMAP.md itself was a delivered documentation ticket), documentation is a spec'ed deliverable. The roadmap's first point is therefore this document.

**Approach Chosen.** Deliver `docs/migration/roadmap.md` as the conversion's design-of-record (target state, rolling workflow contract, P0–P5 phase graph with scope/seams/exit evidence, modernization mandate, template ownership map, trap table, evergreen update contract, progress markers), and add the derived rows to root `ROADMAP.md` in the same change under its existing store-first contract.

**Alternatives Considered & Why Discarded.**
- *Umbrella ticket in the issue store (the #5/#14/#15 recomposition shape) as the roadmap* — discarded: the recomposition umbrella form wants the roadmap to be a frozen spec with success criteria; a living design doc's churn (scope lines revised as phases land, points added/removed) fights spec self-containment, and it would duplicate the global-graph role the doc owns.
- *Folding the conversion design into root ROADMAP.md* — discarded: ROADMAP.md's contract is the store-derived staged-work ladder (status view); folding technical design into it doubles its job and couples status-derived updates to design churn.
- *A folder of per-phase roadmap files authored up front* — discarded as speculative fragmentation: one spine file now; per-phase detail files grow under `docs/migration/` only when a phase's design warrants file-scale depth.
- *Pre-filing all phase specs (P1–P5) now* — discarded per the developer's stated model: specs are created at point selection so each spec's documentation sources cite the tree that exists then (the official converter's true residue and the TileMapLayer collision-identity answer are unknowable until earlier phases run).

**Key Design Decisions.**
1. Two-half document structure: the *design half* (phase graph, seams, mandates, trap table, target state) is authored at the doc and is the conversion's single design source; the *progress half* (point selected/delivered markers) derives from the issue store — "change the store first, this document follows" — mirroring root ROADMAP.md's contract. Trade-off: one more derived surface to keep current, bought for a single consistent design source that specs can cite.
2. The phase cut P0–P5 stands as confirmed 2026-12-02: P0 this doc; P1 ingest + conversion spine; P2 level spine (TileSet rebuild + TileMapLayer migration); P3 physics + gameplay core loop; P4 presentation + template wiring; P5 harness completion + parity regression. #11 revises into P1's ticket at selection (the developer's split-order precedent from #4: the original becomes the first needed spec in the sequence); P2–P5 file when selected.
3. The modernization mandate binds every phase: no deprecated 4.x surface enters the ported corpus (headliner TileMap→TileMapLayer; the witnessed encounter is ticketed as [BITROT] #23). Trade-off: stricter port discipline bought for a corpus that does not inherit the next removal wave.
4. The template-adaptation mandate with an ownership map (maaacks template): entry point/autoload layer/scene flow/menus/music/settings/theme ownership split between template and game, with P2/P3 deliberately template-neutral, P1 carrying the autoload-registration probe, P4 the wiring, P5 exercising the template path (menu→game→back) alongside the headless driver path. Trade-off: explicit ownership boundaries bought for zero template-vs-game drift.
5. Session sizing is structural, not disciplinary: one point → one spec → one approval → one implementation cycle (the developer's stated driver).

**User Intent / Original Prompt.** (verbatim, dated 2026-12-02)
- "review #11. problem, the tilemap and other related API are very different for 4.x vs 3.x; do a deep dive for brainstorming a conversion roadmap"
- "it should be a step in the plan to migrate from deprecated features to the newer ones like TileMapLayer"
- "this reads like a multi-spec work flow in need of a migration roadmap designed from a top-down approach; possibly multiple migration roadmap files in a folder?"
- "the migration needs to be handled in spec'ed phases so that the agent isn't trying to do everything all in one session"
- "so maybe we do \"migration roadmaps\", then select each point on the roadmap to create the issues for, implement the issues, then select the next point on the roadmap for follow up specs. this way the specs are always spec'ed against the live codebase as we go along."
- "this looks good for the starting point, I assume the roadmap file will be updated as an evergreen document as each item is updated and that it may need items removed or added?"
- "the roadmap takes into account the need to adapt to the starter game template by maack?"
- "procced to create spec then to implement for PR."

## 2. Not Included

- Implementing any conversion phase (P1–P5 deliverables) — each files its own ticket at its point selection; this doc designs, it does not implement.
- Revising #11 into P1's ticket — happens at P1 selection, not in this deliverable.
- The conversion's code/asset work itself — the document is the only deliverable.
- Restructuring root ROADMAP.md — its contract stands; only the derived row/staging addition rides this change.
- Game-folder naming default (#18) — referenced as a roadmap dependency row; that record owns the contract.

## 3. Requirements

- **R-1.** The repository SHALL carry `docs/migration/roadmap.md` as the conversion's design-of-record containing: the conversion target state; the rolling workflow contract (roadmap → select point → spec against live code → pipeline gates → implement → re-select); the P0–P5 phase graph where each point carries a scope line, its dependency seams, and its exit evidence; the modernization mandate; the template-adaptation ownership map; the trap table (compiles-but-behaves-differently conversion items with their 3.x→4.x facts and fix shapes); and the evergreen update contract.
- **R-2.** The roadmap document SHALL be evergreen by design: revised in place at every loop transition (point selected, point delivered, findings reshape downstream scope, points added/removed/split/merged), with that update contract stated in the document itself.
- **R-3.** The roadmap document's progress markers SHALL derive from the issue store (store first; doc follows) and SHALL match the store's ticket states at the last derivation.
- **R-4.** Root `ROADMAP.md` SHALL gain the conversion's derived rows from the store in the same change (the P0 ticket row in its Pending table with its dependency-table grounds, plus the conversion staging line), and no other restructuring.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `docs/migration/roadmap.md` exists and carries the mandated design sections: target state; rolling workflow contract; P0–P5 graph with per-point scope/seams/exit-evidence; modernization mandate; template ownership map; trap table with at least 8 compiles-but-differs rows (center-semantics, collision-body identity, shape-size semantics, angle direction, impulse argument order, character-mode removal, collision layer relocation, project-settings value/key traps); evergreen update contract | structural | scripted content assertions against the file (path + section/row-class presence checks); zero failing assertions |
| SC-2 | The doc's progress markers match `.issues/*/issue.yaml` ticket states at delivery (P0 marked selected under this ticket; no doc marker claims a state the store contradicts) | structural | scripted derivation diff: parse doc progress markers, compare against store `issue.yaml` states; zero divergences reported |
| SC-3 | Root `ROADMAP.md` carries the P0 ticket row (#24, work line, grounds) and the conversion staging line, consistent with the store after this change | structural | scripted grep on ROADMAP.md for `#24` + the conversion row; store cross-check of number/title via `local-issues read` |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #12 (root ROADMAP.md, closed) | the derived-view contract the P0 row addition rides; documentation-deliverable precedent | satisfied (closed, delivered) |
| #11 (port spec) | the conversion this roadmap governs; its design content is P0's substance; its revision into P1 happens at that point's selection | satisfied as design input (design confirmed 2026-12-02; ticket itself unchanged until P1 selection) |
| `.issues/research-cards/godot-3to4-migration-20261202.yaml` | the API-facts and trap-table evidence base (live-verified 2026-12-02, 4.7 docs line) | satisfied (store-synced) |
| #23 ([BITROT] TileMap deprecation) | the witnessed deprecation the modernization mandate resolves; cited in the doc's mandate row | satisfied as evidence (open ticket; closes when the migration is spec'd as parts per its promotion path) |
| #18 (game-folder naming default) | roadmap dependency row: P1's landing locations inherit its contract | pending (open; not a P0 prerequisite — the doc cites it) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-1, SC-2 |
| R-3 | SC-2 |
| R-4 | SC-3 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Godot 4.7 docs stable line | API facts | https://docs.godotengine.org/en/stable/ | fetched 2026-12-02 (research sub-agent; stable renders 4.7, engine 4.7.2-stable) |
| Upgrading from Godot 3 to Godot 4 | migration guide | https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.html | fetched 2026-12-02 |
| class TileMap / class TileMapLayer | deprecation banner + set_cell/map_to_local facts | https://docs.godotengine.org/en/stable/classes/class_tilemap.html · …/class_tilemaplayer.html | fetched 2026-12-02 |
| Migration research card | facts dossier | `.issues/research-cards/godot-3to4-migration-20261202.yaml` | written + store-synced 2026-12-02 |
| [BITROT] #23 | deprecation encounter record | `.issues/23/` · https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/23 | filed 2026-12-02 (sub-agent, search-before-POST sweep) |
| Sibling source corpus | 3.x conversion surface | `~/git/NumbersMaze.godot` (read-only input; never edited) | inventoried 2026-12-02 (script sweeps: TileMap usage, 1.x API greps, scene/resource census) |
| Landing baseline | template wiring facts | `mukunum-akisuwok-mayuk/project.godot` | read live 2026-12-02 (config_version=5, features 4.7, maaacks/gdUnit4/godot_mcp plugins) |
| Root ROADMAP.md | derived-view contract | `ROADMAP.md` | read live 2026-12-02 |
| #12 (roadmap doc spec) | documentation-deliverable precedent | `.issues/12/spec.md` | read live 2026-12-02 |

## 8. Cost Frame

- SC-1: scripted section assertions — minutes; skipping leaves the design-of-record unverifiable, so later phase specs inherit context nobody can show is present.
- SC-2: derivation diff — minutes; skipping ships a roadmap whose progress claims the store contradicts — the exact rot the document exists to prevent.
- SC-3: grep + store cross-check — minutes; skipping breaks root ROADMAP.md's own derivation contract in the same change that files the ticket.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A phase lands and its findings invalidate a downstream phase's scope line | the doc's design half is revised in place in the same flow; the affected ticket's spec follows its own revision discipline | R-2 update contract |
| A point proves too fat for one session (or trivially small) | it is split into two points (or merged into a parent point) on the graph; the design half records the change before tickets follow | R-2 |
| The store and the doc disagree (e.g. ticket state changed without the doc row following) | the store wins; the doc's progress half re-derives on discovery with the repair riding the next flow that touches the doc | R-3 |
| A new conversion surface is discovered mid-flight (new trap row, new template touchpoint) | it becomes a design-half addition at the next revision; a new roadmap point is added only under the developer's selection | R-1, R-2 |
| A per-phase design needs file-scale depth | a detail file grows under `docs/migration/`; the spine doc links it and never duplicates its content | R-1 |

## 10. Completion gate

Every success criterion (SC-1 … SC-3) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
