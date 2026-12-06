# Finding (2026-12-06) — corridor-port discovery: DieTracker name-based accounting breaks under Godot 4.x add_child rename

## Re-evaluation pass (implement rule 4)

- **Discovery, during #40 item 1's corridor traversal suite (RED/GREEN):** dice spawned
  through the real `addDie` flow at corridor scale (level 16) enter `Consts.GROUP_DICE`
  but are invisible to every `DieTracker` accounting method (`in_play`, `in_play_count`,
  `has_in_play`, `in_play_set`).
- **Root cause (docs-verified):** `Node.add_child`'s duplicate-name auto-rename.
  The Godot 3.x engine renamed a name-colliding child to `@<Name>@<n>` (scene-root-name
  based — hence `DieTracker.gd:108`'s filter `die.name == "DieNode" or die.name.begins_with("@DieNode@")`,
  inherited verbatim from the read-only 3.x source `NumbersMaze.godot/scripts/dice/DieTracker.gd:108`).
  Godot 4.x (docs verified live 2026-12-06, class_node.html add_child: without
  `force_readable_name` a dummy `@` name is assigned; with it a colliding sibling gets a
  type/number suffix — the shape `@RigidBody2D@N`) renames by node **type**, never back to
  `@DieNode@`. Every die after the first therefore carries `@RigidBody2D@N` names and fails
  the filter.
- **Live evidence (report_69/run output, 2026-12-06):** three dice spawned through the real
  flow — `name=@RigidBody2D@161 value=1 group=true`, `@RigidBody2D@162 value=20`,
  `@RigidBody2D@163 value=4` — while `dieTracker.in_play()` stayed `5` (the single
  first-named `DieNode` boot die); `has_in_play(20)` false with a value-20 die in the group.
  This is the compiles-but-behaves-differently trap class the migration roadmap's sweep
  phase targets — the corpus carries gameplay-affecting divergence at scale: die-budget
  pacing (`isDieTime`), the in-play cap, duplicate-face avoidance (`has_in_play`), and the
  challenge-total accounting (`in_play()` in `getChallengeTotal`) all under-count.
- **Why P1–P4's instruments passed:** their scenarios drive the loop at level 1 with the
  single first-named die visible to the filter; the asserts lean on score/challenge signals,
  not multi-die accounting. The corridor port is the first corpus-wide instrument at this
  scale — the defect surfaced exactly where the port exists to find it.

## Disposition (the pass's verdict)

- **Spec/plan amendment applied:** none — the governing spec's own §9 edge rule classifies
  a sweep/instrument failure against the shipped corpus: the finding **routes to the
  developer as the remediation decision** (an amendment against the delivering ticket #30,
  or a defect record), and the spec §2 exclusion (no corpus behavior changes in P5 beyond
  the scratch retirement and suite additions) stands. Restricting the suite's accounting
  asserts to the one filter-visible die would weaken the SC-1 anchors to pass them over the
  discovered break — prohibited by SC fidelity.
- **Item state:** item 1's RED is confirmed and diagnosed; the suite
  `test/CorridorTraversalTest.gd` stands uncommitted in the working tree (scenario 1
  green — seeded generation/portal-walk/determinism; scenarios 2–3 held on the discovered
  defect plus one suite-design detail — the fireball→portal-die contact needs a
  wall-free approach vector at level-16 portal adjacency). No GREEN begins until the
  developer's remediation decision.
- **Needed from the developer:** choose the remediation route for the tracker accounting
  break (fix route, owning ticket: this cycle's amendment vs a defect record against #30).
