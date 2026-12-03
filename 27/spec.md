# [SPEC] Godot 3.x→4.7+ conversion — P2: level spine — TileSet rebuild + TileMapLayer migration

## 1. Intent and Executive Summary

**Problem Statement.** The conversion's level spine still rides the deprecated `TileMap` node and the 3.x tile-vocabulary: the converted corpus (delivered by #11's P1 cycle, PR #26) carries a `TileMap`-typed map node in `levels/Tiles1.tscn`, a `TileMap` instance (with a dead node-level `collision_mask = 0` row) in `levels/LevelMap.tscn`, nine `TileMap`-token code references across six `.gd` files — the map-node references (`levels/LevelMap.gd:12`, `main/World.gd:14`, `misc/TestScene.gd:12`), the `body is` checks (`nodes/DieNode.gd:114`, `enemies/EnemySparklingFireball.gd:59`), and `scripts/maze/PathFinder.gd:47`'s typed map parameter — together with the scene rows, nine `set_cell(0, Vector2i(…), id)` call sites parked as recorded provisionals (P1's parse-unblock form, whose tile-id parameter is not the real 4.x mapping), two live half-cell-offset sites whose `map_to_local` center semantics make them wrong (the portal painting at `LevelMap.gd:171–173` and the pathing waypoints at `PathFinder.gd:51`), and `map.cell_size` member reads (`LevelMap.gd` 138, 172–173, 179–180) that parse only under the GDScript analyzer's unknown-member tolerance and **fail at runtime** (`Invalid access to property or key 'cell_size'` — verified against the vendored 4.7 engine, whose `TileMap` and `TileMapLayer` carry no cell_size member: the reads are live-fatal sites in the level's setup/paint flow). The P1 residue scan's TileMap class records the 13 `TileMap`-token occurrences (its one combined node-level collision-layer/mask class row records the dead mask row at Tiles1.tscn:920); the `set_cell` provisionals, the offset sites, and the cell_size reads are recorded in the code and in P1's discovery and reconciliation records. The maze cannot be painted, collided, or portal-placed as a correct 4.x level until the level spine migrates onto `TileMapLayer` and a current TileSet.

**Root Cause / Motivation.** The modernization mandate (the migration roadmap's design half) stages the deprecated-surface migration by phase; P2 is the phase the roadmap names "level spine — TileSet rebuild + TileMapLayer migration," and it is the NEXT point per the phase graph now that P1 is delivered (#11 closed, PR #26). The witnessed deprecation encounter is ticketed as [BITROT] #23, whose promotion path closes via this spec'd migration. P2's work is the P3 gameplay phase's input: the collision-body identity answer and the tile vocabulary must exist before any `body is` check or gameplay code is written.

**Approach Chosen.** Per the roadmap's P2 lines and the corpus as P1 delivered it: re-point the map node onto `TileMapLayer` (the single-layer maps the corpus paints are exactly TileMapLayer's shape — the layer argument drops from `set_cell` and the scenes gain `TileMapLayer` instances), migrate the code's map-API surface onto current members (`set_cell` without the layer argument, the cell-size consumers onto the TileSet's `tile_size` — the TileMapLayer carries no `cell_size`), derive the corpus's tile-id vocabulary onto the delivered 4.x TileSet's recorded shape (24 atlas sources, one texture, 128×128, per-tile physics polygons, flip-variant alternatives — the TileSet form P1's re-save already produced and the delivered `physics_layer_0` data), delete the half-cell portal offsets (the 4.x `map_to_local` center semantics make them wrong — trap row 1), bake the 3.x `collision_mask = 0` instance-override's intent into the TileSet's physics layer (trap row 7 — the intent is currently carried nowhere: the 4.x node-level row is dead), and run the in-engine collision-body identity probe the research card records as a docs gap — what node the collision signals report for `TileMapLayer` cells — before P3 writes any `body is` check (trap row 2). A gdUnit driver paints a deterministic generated maze level headlessly through the migrated spine as the exit's behavioral evidence.

**Alternatives Considered & Why Discarded.**
- *Keep `TileMap` (deprecated but present in 4.7) and re-point only the set_cell shapes* — discarded: it violates the modernization mandate's core line ("no deprecated 4.x surface enters the ported corpus" — the `TileMap` headliner is the whole reason [BITROT] #23 exists) and leaves the corpus inheriting the module-move risk the mandate exists to remove.
- *Hand-edit the TileSet's 24 atlas sources ad hoc instead of a deterministic builder/derivation pass* — discarded: the TileSet's per-tile physics data already landed 4.x-shaped under P1's re-save; the remaining work is the code-side vocabulary and the scene re-pointing, and an ad-hoc edit pass loses the deterministic re-derivation the parity claim needs.
- *Migrate the map node and defer the portal/cell-size code edits to P3* — discarded: the roadmap's P2 exit requires the spine to actually paint and portal-place headlessly; cell-size reads and portal placement are the level spine's own surface, and leaving them broken parks P3's input behind a half-migrated spine.
- *Write P3's `body is` replacement checks in this phase without probing* — discarded: the roadmap's P2 line orders the probe answer "recorded before P3 writes any body is check" — the check's wording (TileMap vs TileMapLayer identification) is a P3 design read off P2's recorded probe answer, not a P2 invention.

**Key Design Decisions.**
1. **The delivered TileSet is the rebuild's substrate.** P1's scene-format re-save already produced the 4.x TileSet form (one `TileSet` sub-resource with `tile_size = Vector2i(128, 128)`, `physics_layer_0/collision_layer = 1`, 24 `TileSetAtlasSource` sub-resources on the shared `tiles-3.png` texture, per-tile `physics_layer_0/polygon_*` data, and flip/transpose variants as alternative tiles). P2 derives the code vocabulary from that recorded form and migrates the scene instances — the "rebuild" is the corpus's re-pointing onto the delivered 4.x TileSet plus the physics relocation, not a from-scratch regeneration of data the compat layer already carried. Trade-off: one less data-emission pass, bought for the builder work concentrating on what actually changed — the node, the vocabulary, and the physics intent.
2. **The collision-body identity probe is an experiment instrument, recorded before gameplay consumes it.** A gdUnit probe loads a migrated level scene, registers collision, and records which node type the signal reports (the docs gap the research card carries: 4.x TileMap keeps reporting itself; the TileMapLayer identity is undetermined). The answer is recorded as this ticket's evidence; the corpus's two `body is TileMap` sites re-point per the answer, and P3's checks read the same record. Trade-off: a probe build cost bought for the only evidence the docs gap permits.
3. **The tile-id derivation is deterministic and recorded.** The corpus's tile vocabulary (the maze painter's ids and the border ids in `LevelMap.gd`'s painting flow) maps onto the delivered TileSet's sources/atlas-coords/alternatives; the mapping table is recorded as evidence and the parity proof is the driver's painted-cell comparison against the 3.x painting semantics. Trade-off: a mapping-table artifact bought for a verifiable — not assumed — tile vocabulary.
4. **The mask-0 intent relocates to the TileSet physics layer.** The 3.x instance override `collision_mask = 0` on the level's TileMap is dead in 4.x (no node-level member exists); its intent — the tile bodies scan nothing (the level map detects collisions only against bodies that scan it) — becomes `physics_layer_0/collision_mask = 0` on the delivered TileSet, and the migrated scenes carry no node-level collision rows. Trade-off: none — this is the trap row 7 fix shape verbatim.
5. **The derived-view re-derivation rides this cycle's implementation.** As with the P1 cycle (the #11 precedent), the record's derived-view surfaces — the migration roadmap's progress markers (P1 → `delivered`, P2 → `selected` under this ticket), the phase graph's P2 ticket cell, root `ROADMAP.md`'s extracted rows, and the checker's green run — re-derive with this ticket's implementation, folding the P1-closure drift (the store's closed #11 against the doc's `selected` marker) into the same extraction pass. Trade-off: the derived views carry one bounded divergence window (this filing through the implementation PR) — bought for a single extraction pass that lands the closure drift and the filing's own rows together, with SC-8's prose-state scan pinning the window's end state.
6. **[BITROT] #23 stays its own record's property.** The migration executes here; #23's closure follows its promotion path (the spec'd parts close per their record — the P5 parity gates carry the corpus-wide close-out). P2 files no closure on #23. Trade-off: the deprecation ticket stays visibly open after its designed content migrates — bought for the record-true closure state (the corpus-wide close-out rides P5's parity evidence, not this phase's).

**User Intent / Original Prompt.** (verbatim, dated)
- "setup spec for next item in roadmap" (2026-12-03 — the P2 selection and this spec stage's order, the phase graph's next point after P1)
- "so maybe we do 'migration roadmaps', then select each point on the roadmap to create the issues for, implement the issues, then select the next point on the roadmap for follow up specs. this way the specs are always spec'ed against the live codebase as we go along." (2026-12-02 — the rolling workflow contract)
- "it should be a step in the plan to migrate from deprecated features to the newer ones like TileMapLayer" (2026-12-02 — the mandate's origin)
- "the migration needs to be handled in spec'ed phases so that the agent isn't trying to do everything all in one session" (2026-12-02)

## 2. Not Included

- Gameplay conversion: dice behaviors, player movement, enemies/pathing, challenges/DieTracker — roadmap P3 (its `body is` checks read this phase's probe record).
- Presentation/template wiring (HUD/menus/fonts/music/save) — roadmap P4.
- The harness port of the scratch pattern onto gdUnit drives gameplay; P2's driver is a level-spine driver only — roadmap P5.
- The parity regression and the trap-table corridor sweep — roadmap P5 (P2's own trap rows carry their in-phase verification).
- [BITROT] #23's closure action — its record's promotion path governs; the migration this spec executes is its designed content, not its close-out.
- Mohegan language-content replacement (founding record #1's gates) — unchanged from the port's standing exclusions.
- Export presets and itch publishing — unchanged exclusions.
- Any modification of the source repo `NumbersMaze.godot` — read-only dependency.

## 3. Requirements

- **R-1.** The corpus's map nodes SHALL migrate onto `TileMapLayer`: `levels/Tiles1.tscn`'s `TileMap` node and `levels/LevelMap.tscn`'s map instance become `TileMapLayer` instances over the delivered TileSet, and post-migration the corpus carries zero `type="TileMap"` node rows and zero `TileMap`-class code references (the modernization mandate's headliner; [BITROT] #23's designed content).
- **R-2.** The nine provisional `set_cell(0, Vector2i(…), id)` sites (`levels/LevelMap.gd`'s painting and border flow) SHALL re-point onto the `TileMapLayer` signature (no layer argument) with a recorded tile-id mapping derived from the delivered TileSet's sources/atlas-coords/alternatives against the painter's id inventory — the mapping table recorded as this ticket's evidence, with the painted-maze parity verified against the 3.x painting semantics.
- **R-3.** The code's map-API surface SHALL migrate onto current members: `map.cell_size` reads (`LevelMap.gd` 138, 172–173, 179–180) resolve through the TileSet's `tile_size`; the PathFinder's cell-size input (`LevelMap.gd:138`) and the backdrop sizing ride the same source; `scripts/maze/PathFinder.gd:47`'s typed map-parameter surface (`get_world_path`) migrates with the same API set; the corpus's map-API code carries no deprecated-`TileMap`-exclusive members.
- **R-4.** Portal and pathing placement SHALL use the 4.x `map_to_local` center semantics at both live offset sites: the half-cell offset lines (`LevelMap.gd:172–173`) and the stale top-left-corner comment are deleted, and `PathFinder.gd:51`'s `way_point += (cell_size/2)` is deleted (the waypoints already center under `map_to_local`); portals and waypoints land at cell centers.
- **R-5.** The collision-body identity probe SHALL run in-engine and record its answer (what node collision signals report for `TileMapLayer` cells) as this ticket's evidence before P3 writes any `body is` check; the corpus's two `body is TileMap` sites (`nodes/DieNode.gd:114`, `enemies/EnemySparklingFireball.gd:59`) and the map-node references (`main/World.gd:14`, `misc/TestScene.gd:12`) re-point per the recorded answer and its node reference.
- **R-6.** The collision relocation SHALL bake the 3.x `collision_mask = 0` instance-override's intent into the delivered TileSet's physics layer (`physics_layer_0/collision_mask = 0`, the recorded intent basis), and the migrated scenes SHALL carry no node-level collision rows.
- **R-7.** The P3 seams SHALL be recorded: the probe answer and the tile-id mapping table (the vocabulary a gameplay phase consumes) exist as this ticket's evidence with the P3-facing reads named.
- **R-8.** At the close of this ticket's implementation cycle, the record's derived-view surfaces SHALL match the store: the migration roadmap's progress markers (`P1 delivered`/#11 — the P1-closure drift repaired in this pass; `P2 selected`/this ticket), the phase graph's P2 ticket cell, root `ROADMAP.md`'s extracted rows (the #11 delivered row, the staging line narrowed to P3–P5, this ticket's pending row) **and its derived state claims** (the narrative's `P1 selected` phrase re-derives as `P1 delivered` with the closed state), with the derivation checker green.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The corpus is TileMap-free: zero `type="TileMap"` node rows, zero `TileMap`-class code references, zero node-level collision rows in the migrated scene files, and no deprecated-exclusive member reads (`cell_size` et al.) on the migrated map variables | structural | scripted scan (`scripts/check_p1_spine.py`'s migration-scan mode — the committed instrument runner extends for this ticket) over the corpus's map-bearing files: each class zero, against the P1 residue scan's baseline inventory |
| SC-2 | The tile-id mapping is recorded and holds: the map table (evidence) maps the painter's inventory and the border ids onto the delivered TileSet's sources/atlas-coords/alternatives, and every re-pointed `set_cell` site sits on the `TileMapLayer` signature | structural | scripted check of the mapping table (row coverage for every id the painting flow uses) + a scan that every `set_cell` call site matches the recorded layer-free signature |
| SC-3 | The migrated spine paints a generated maze headlessly: the driver builds a deterministic MazeGenerator level through the migrated `TileMapLayer`, and the painted cell inventory matches the 3.x painting semantics (the same maze pattern produces the same painted cells under the recorded mapping) | behavioral | the gdUnit driver test (`smoke`) runs headlessly through `scripts/run-tests.sh`: the painted `TileMapLayer`'s used-cell set asserted against the recorded expectation, suite exit 0 |
| SC-4 | Walls collide with a rigid body: the driver drops a RigidBody2D into the painted maze and asserts contact against the layer's wall cells under the migrated TileSet physics | behavioral | the driver's collision scenario asserts the contact; suite exit 0 |
| SC-5 | Portals land at cell centers: the driver asserts a portal's world position equals `map_to_local(cell)` (the center), with both offset lines absent from the migrated painting and pathing flows | behavioral | the driver's portal assertion; suite exit 0; a structural scan confirms both offset sites deleted (the `LevelMap.gd` portal pair and the `PathFinder.gd` waypoint line) |
| SC-6 | The collision-body identity probe ran in-engine and its answer is recorded (the docs-gap answer: what node the collision signals report for TileMapLayer cells); the `body is` sites and `main/World.gd`'s reference sit on the recorded answer | structural | the probe's recorded evidence file (the answer node type + the scenario) + a scripted check that the corpus's body-check sites carry the recorded form |
| SC-7 | The mask-0 intent is relocated: the delivered TileSet's physics layer carries `physics_layer_0/collision_mask = 0`, and the migrated map instances carry no `collision_mask`/`collision_layer` row on the node | structural | scripted parse of the TileSet file and the migrated scene files |
| SC-8 | The derived views match the store: the migration roadmap's markers (`P1 delivered`/#11 — the closure drift repaired; `P2 selected`/this ticket), the P2 ticket cell, root `ROADMAP.md` rows (the #11 delivered row, the staging line at P3–P5, this ticket's pending row) and its derived state claims (the narrative's `P1 selected` phrase), checker green | structural | the marker/table parse against `.issues/*/issue.yaml` + `python3 scripts/check_migration_doc.py` exits 0 across all modes + a scripted prose-state scan of root `ROADMAP.md` (derived state claims match the store — e.g. no `P1 selected` phrase against the closed #11) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Migration roadmap (delivered, #24) | the P2 lines, trap rows 1/2/7, the ownership map, the mandate | satisfied (closed, PR #25 merged) |
| #11 (P1 — ingest + conversion spine, closed) | the delivered corpus this phase migrates: the converted/re-saved scenes, the recorded provisionals, the residue scan (this phase's checklist), the delivered TileSet form | satisfied (closed, PR #26 merged 2026-12-03; the delivered state read live 2026-12-03) |
| `.issues/research-cards/godot-3to4-migration-20261202.yaml` | the TileMapLayer/TileSet API facts, the body-identity gap (the probe), the center-semantics row, the 4.5 physics-chunking note | satisfied (store-synced 2026-12-02; re-read live 2026-12-03) |
| #23 ([BITROT] TileMap deprecation, open) | the witnessed encounter the migration resolves; its closure follows its promotion path | satisfied as evidence (open; P2 files no closure) |
| #3 (gdUnit harness, delivered) | the driver surface (the probe + the painting driver ride `scripts/run-tests.sh`) | satisfied (closed, PR #22) |
| #4 (project baseline, delivered) | the landing project + template layer | satisfied (closed, PR #20) |
| #18 (game-folder naming default, open) | the standing name | satisfied (name standing) |
| Source repo `NumbersMaze.godot` (read-only sibling) | the 3.x painting semantics (the parity reference: the painting flow's 3.x form) | satisfied (read live 2026-12-03) |
| #12 (root ROADMAP derivation rule, delivered) | SC-8's extraction rule | satisfied (closed) |
| Corpus inventory greps + engine behavior probes | the six-file TileMap-token inventory (incl. the two unnamed carriers), the second offset site (`PathFinder.gd:48–51`), the runtime-fatal `cell_size` behavior (no such member on either 4.x class; the analyzer's unknown-member tolerance at parse; `Invalid access to property or key 'cell_size'` at runtime), the stale `P1 selected` narrative state | `mukunum-akisuwok-mayuk/` code, `ROADMAP.md:5`, the vendored binary's API surface | read/probed live 2026-12-03 (recorded in the validation record round 1) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-3, SC-4 |
| R-2 | SC-2, SC-3 |
| R-3 | SC-1, SC-3 |
| R-4 | SC-5 |
| R-5 | SC-6 |
| R-6 | SC-4, SC-7 |
| R-7 | SC-6, SC-2 |
| R-8 | SC-8 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Migration roadmap | the P2 scope/seams/exit lines; trap rows 1/2/7; the mandate; the progress-marker contract | `docs/migration/roadmap.md` | read live 2026-12-03 |
| Migration research card | TileMapLayer/TileSet API sets (set_cell drops the layer arg; TileData polygon sets; physics-layer collision layer/mask; collision_enabled), the body-identity gap, the map_to_local center row, the 4.5 physics-chunking note | `.issues/research-cards/godot-3to4-migration-20261202.yaml` | store-synced 2026-12-02; read live 2026-12-03 |
| Delivered TileSet (post-P1 re-save) | the 4.x form: `tile_size=Vector2i(128,128)`, `physics_layer_0/collision_layer=1`, 24 `TileSetAtlasSource` sources on `tiles-3.png`, per-tile `physics_layer_0/polygon_*` carries, flip/transpose variants as alternatives | `mukunum-akisuwok-mayuk/levels/Tiles1.tscn` | read live 2026-12-03 (923 lines, format=3) |
| Delivered map scene | the `TileMap` instance over Tiles1 + the dead node-level `collision_mask = 0` row (the relocation surface) | `mukunum-akisuwok-mayuk/levels/LevelMap.tscn:16–18` | read live 2026-12-03 |
| LevelMap code (post-P1) | the 9 provisional `set_cell(0, Vector2i(…), id)` sites; the portal-offset lines 171–173 with the stale comment; `map.cell_size` reads at 138/172–173/179–180; `map:TileMap` at :12; `map_to_local(portal)` at :171 | `mukunum-akisuwok-mayuk/levels/LevelMap.gd` | read live 2026-12-03 |
| Body-check sites + map references | `nodes/DieNode.gd:114` (`body is TileMap`), `enemies/EnemySparklingFireball.gd:59` (`if not body is TileMap`), `main/World.gd:14` (`@onready var tm:TileMap = $LevelMap/TileMap`) | the delivered corpus | grepped live 2026-12-03 |
| P1 residue scan | this phase's checklist baseline: TileMap usage 13 findings; the collision-layer/mask row (Tiles1.tscn:920); the extents/angle/impulse rows reserved for P3 | `.issues/11/evidence/residue-scan.md` | store-recorded 2026-12-03; read live 2026-12-03 |
| P1 discovery + reconciliation records | the TileMap/TileSet loadability answer (the 3.x data loads; the converter touches nothing in the TileSet classes); the set_cell provisional's recorded terms | `.issues/11/evidence/discovery-record.md`, `reconciliation-record.md` | store-recorded 2026-12-03; read live 2026-12-03 |
| #11 (P1, closed) | the delivered ground this phase migrates; the closed-delivered state | `.issues/11/` · PR #26 (merged 2026-12-03) | checked via the platform API 2026-12-03 |
| #23 ([BITROT] TileMap deprecation) | the encounter record; its promotion path | `.issues/23/issue.yaml` | read live 2026-12-03 |
| gdUnit4 addon (vendored) | the driver/probe API surface (GdUnitTestSuite, SceneRunner-style boots) | `mukunum-akisuwok-mayuk/addons/gdUnit4/` | consumed source, present at the vendor version (v6.2.0 per #3) |
| Store ticket states | the closure facts SC-8's extraction re-derives (#24 closed; #11 closed; this ticket open on filing) | `.issues/*/issue.yaml` | read live 2026-12-03 |
| The corpus's TileMap-token inventory | the six-file code-reference inventory + the second half-cell-offset site (PathFinder.gd:51) + the narrative state claim (root ROADMAP.md:5's `P1 selected`) | corpus `.gd` greps + `ROADMAP.md` | grepped/checked live 2026-12-03 (the validation round-1 review independently verified) |
| The engine's cell_size behavior | `TileMap`/`TileMapLayer` carry no cell_size member (the runtime-fatal access shape on migrated-typed reads; the analyzer's unknown-member tolerance explains the parse-only state) | the vendored 4.7-stable binary's extension API + a GDScript runtime probe | probed live 2026-12-03 (recorded in the validation record round 1) |
| #12 (root ROADMAP derivation rule) | the extraction rule SC-8's rows derive under | `.issues/12/spec.md` | read live 2026-12-03 |

## 8. Cost Frame

- SC-1: one scripted scan — minutes; skipping it ships a corpus that "migrated" in narrative only, with the deprecated class still wired in — the exact rot [BITROT] #23 witnessed.
- SC-2: the mapping table + a site scan — minutes; skipping the recorded mapping leaves the tile vocabulary implicit — P3 and P5 then re-derive it from scratch, the re-derivation the roadmap's workflow contract exists to prevent.
- SC-3/SC-4/SC-5: one headless driver run with three asserts — minutes; skipping them leaves the level spine "migrated" but never demonstrated: no painted maze, no wall contact, no centered portal — the P2 exit's whole behavioral claim unevidenced.
- SC-6: one in-engine probe run + the evidence record — minutes; skipping it hands P3 an unverified `body is` wording against a docs gap the research card explicitly flags, the failure shape the trap table's row 2 names.
- SC-7: one scripted parse — seconds; skipping it leaves the mask-0 intent uncarried (a silent parity change: the tile bodies' scan behavior differs from 3.x without a record or a fix).
- SC-8: one checker run + the extraction pass — minutes; skipping it leaves the P1-closure drift plus this filing's own selection unrecorded — the doc's derived view contradicting the store it derives from.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The painter's id inventory maps onto sources whose alternatives carry the flip variants (a 3.x id = a variant combination, not a bare source) | the recorded mapping resolves each id to its (source, atlas-coords, alternative) triple; the driver's painted-cell parity proves it — no id silently maps to a wrong variant | R-2 + SC-2 |
| The collision-body identity probe returns the unexpected answer (the reported node is neither TileMap nor TileMapLayer-expected forms) | the answer is recorded as measured — whatever the engine reports — and the corpus's checks re-point per the record; no assumed wording | R-5 + SC-6 |
| TileMapLayer's physics reports cells through chunked static bodies (the 4.5 physics-chunking note) | the probe's scenario exercises the chunked path (a wall-cell contact on a body_entered/body reporting surface), and the recorded answer names what the signal carries — the chunking note is respected, not assumed away | R-5 + SC-6 |
| The mask-0 relocation changes what the walls detect vs 3.x | the intent is parity: 3.x's instance override made the tile bodies scan nothing; `physics_layer_0/collision_mask = 0` reproduces that exactly — any other read of the intent surfaces in the SC-4 driver run before it can pass | R-6 + SC-4, SC-7 |
| `set_cell` sites outside `LevelMap.gd` exist (the inventory was P1's grep class) | the migration-scan mode sweeps all corpus `.gd` files for map-API call shapes; any site the recorded inventory missed surfaces as a scan finding and re-enters the reconciliation — never silently left | R-1 + SC-1, R-2 + SC-2 |
| A map scene other than LevelMap exists (the levels family) | the scan sweeps `levels/` (and the corpus) for `TileMap` node rows; every map-carrying scene migrates under R-1 — the scenes list is the scan's baseline, not an assumption | R-1 + SC-1 |
| The TileSet's alternative-tile ids collide with painter ids | the mapping table's derivation is exhaustive over both vocabularies (the painter's ids × the TileSet's sources/alternatives); an ambiguity surfaces at recording time, resolved by the parity driver's assertion — never by a silent pick | R-2 + SC-2 |
| The checker's P1 row diverges pre-implementation (the recorded drift) | SC-8's extraction pass re-derives the P1 marker to `delivered` in the same commit as P2's `selected` row — the closure drift and the filing's own rows land together, checker green | R-8 + SC-8 |

## 10. Completion gate

Every success criterion (SC-1 … SC-8) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
