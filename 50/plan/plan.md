<!-- SPDX-FileCopyrightText: 2026 Michael Conrad -->
<!-- SPDX-License-Identifier: MIT -->
<!-- Provenance: AI-authored, plan for issue mukunum-akisuwok-mayuk#50; derives from .issues/50/spec.md (validation round 13, PASS) -->

# Plan — mukunum-akisuwok-mayuk#50: menu-family restructure onto the template layout; menu surfaces migrate onto the variation system

## 1. Goal

This plan implements issue mukunum-akisuwok-mayuk#50's spec: the game-owned
menu family moves from `ui/menus/` (and its two stragglers in `nodes/` and
`ui/backdrops/`) into the template-conforming `scenes/menus/<role>/` layout
with colocated snake_case files; every migrated text node drops its per-node
font/size rows onto the #49 theme variation vocabulary, with the transposed
and defaulted sizes resolving to the donor art values; the entry's and
Options' per-node stylebox rows leave; the shell sheds its 3.x-eroded code
(`class_name BaseMenu` → `GameMenuShell`, dead lookup/branch/method removed);
the retired `StartMenu` files are deleted with zero references left repo-wide
(the committed checker's rows hold per R-6's serialized-handoff exception);
all moved-path references, the project doc's flow-script row, and the
committed probe follow. It implements R-1..R-7 and closes SC-1..SC-8; the
spec's Not-Included set (#51 HUD, #52 fonts, autoloads, PNG art content,
template addon, the two style-box `.tres` resources) is out of this plan.

## 2. Execution surface

- Repo `Brothertown-Language/mukunum-akisuwok-mayuk` (root). Project tree:
  `mukunum-akisuwok-mayuk/`. Branch: created at implementation start from the
  live trunk tip (`main`, verified fresh per the `git-workflow-branch` step)
  per that card; provenance recorded live at that step.
- **Authoring route (mandatory):** every engine file (`.gd`, `.tscn`, `.tres`,
  `.uid`, `.import` under `mukunum-akisuwok-mayuk/`) is authored through the
  `gdmcp` CLI (`.tools/gdmcp/bin/gdmcp`, invoked from the repo root), engine
  launched via `./launch.sh` when live sessions are needed (Xvfb display
  SOP); every authoring batch's returned output is reviewed against the
  expected output (an expected-output call returning empty is a failed call)
  and the engine console checked for compile/runtime errors. The only
  non-engine surface the items edit through the normal edit tools is the
  project doc row (item 7 — `mukunum-akisuwok-mayuk/AGENTS.md`; markdown,
  not an engine file); every `.gd` file under the project tree — including
  `nodes/PackedScenes.gd`, `test/P4WiredLoopProbe.gd`, and the P5 probe
  files — routes through gdmcp. The repo-root checker is a holding state
  (item 5), not an edit surface: no item edits it.
- **Theme of record (delivered):** `themes/game_theme.tres` (#49, PR #54) —
  variations: `Body` (Label, 48), `Prompt` (Label, 64, gray ink),
  `SlotButton` (Button, 64), `Title` (Label, 128, `normal` = title-bar
  stylebox), base `RichTextLabel` rows (`normal_font` cherokee +
  `normal_font_size` 64), base `Button/styles/focus` = focus-bar stylebox.
  The predecessor `themes/menu-theme.tres` stays on disk (no item here
  deletes it); the re-points change bindings only.
- **Consumed registry (grounded):** `nodes/PackedScenes.gd` preloads five
  `ui/menus/` paths (StartMenu, SelectGameSlot, HowToPlay, OptionsMenu,
  AboutMenu); no consumer references any of the five consts (verified — all
  five are dead rows), but the preloads are compile-time: after the move they
  must not dangle. The four moved-path consts re-point (item 1's carriage);
  the StartMenu const is removed (item 5, below). `project.godot`'s
  `run/main_scene` already targets `scenes/menus/main_menu/main_menu.tscn`
  (no edit anywhere in this plan).
- **Test route (only):** `bash scripts/run-tests.sh` (headless gdUnit4). No
  new test files are authored by this plan; `test/P4WiredLoopProbe.gd` is an
  existing suite member whose menu-path list the retirement item updates.
- Working-tree note: two uncommitted regenerative-churn files exist on the
  trunk checkout (`themes/game_theme.tres`,
  `fonts/CherokeeHandone-64-outlined.tres` — engine font-cache rows and
  Image sub-id renames left by a prior session). They touch no gate surface
  of this part; no item stages, reverts, or edits them — the items' commits
  stage only their own intended files (`git-workflow-commit` atomics). The
  `.issues` pointer advance is store maintenance, likewise outside these
  items' staging.

## 3. Items — one item per success criterion

Items are daisy-chained: item N's committed state is item N+1's RED
precondition. Each item is one concern, independently verifiable, committable,
and revertable.

### Item 1 — the structural move (SC-1)

- **Deliverable:** the R-1 target tree created at `scenes/menus/` with
  exactly the pinned files — `scenes/menus/slot_select/{slot_select.tscn,
  slot_select.gd, game_slot_button.tscn, game_slot_button.gd}`,
  `scenes/menus/how_to_play/{how_to_play.tscn, how_to_play.gd}`,
  `scenes/menus/about/{about_menu.tscn, about_menu.gd}`,
  `scenes/menus/options/{options_menu.tscn, options_menu.gd}`,
  `scenes/menus/menu_shell/{menu_shell.tscn, menu_shell.gd, backdrop.tscn}`,
  `scenes/menus/menu_swap_fade.{tscn, gd}`, and
  `scenes/menus/main_menu/{main_menu.tscn, main_menu_game_flow.gd}` —
  PascalCase `class_name` declarations carried unchanged (the shell's rename
  is item 6), script `.gd.uid` sidecars riding each moved script, texture
  `.import` sidecars untouched (none moves); the sources deleted —
  `ui/menus/` scene/script pairs, `nodes/SlotButtonNode.*` (with sidecar),
  `ui/backdrops/backdrop.tscn` — leaving `ui/menus/` with StartMenu plus the
  retained style-box `.tres` files and `logs/`; the backdrop scene's single
  PNG `ext_resource` row traveling intact. The move carries (in the same
  change, so the tree stays loadable) every compile-time or run-time
  reference whose target moved, explicitly including the family scenes'
  interior rows: each moved scene's own script-binding row re-pointed at its
  colocated moved script (`menu_shell.tscn`, `slot_select.tscn`,
  `how_to_play.tscn`, `about_menu.tscn`, `options_menu.tscn`,
  `menu_swap_fade.tscn`, and `game_slot_button.tscn` — sourced from
  `nodes/SlotButtonNode.tscn`, whose internal script row re-points to
  `game_slot_button.gd`); every instance row in the moved scenes (the four
  sub-scenes plus `StartMenu.tscn` — the shell scene's source is deleted at
  this item, so `StartMenu.tscn`'s row re-points to the moved
  `res://scenes/menus/menu_shell/menu_shell.tscn` and the file survives to
  its own deletion at item 5) naming `res://ui/menus/BaseMenu.tscn`; the
  shell scene's backdrop instance row (`ui/backdrops/backdrop.tscn` → the
  moved `scenes/menus/menu_shell/backdrop.tscn`); and the slot scene's
  packed-scene row (`res://nodes/SlotButtonNode.tscn` → the moved
  `game_slot_button.tscn`); plus the entry scene's script binding and three
  packed-scene `ext_resource` rows (how-to-play/options/credits). Off-scene
  carriage: the flow script's `SceneLoader.load_scene` SelectGameSlot string,
  the `menu_swap_fade` self-load string, and `nodes/PackedScenes.gd`'s four
  moved-path preload consts (its StartMenu const preloads an existing path
  until item 5 and stays); the theme rows untouched (the re-point is item 2);
  `MAIN_MENU_SCENE` already targets the entry path (no edit).
- **RED:** `find mukunum-akisuwok-mayuk/scenes/menus -type f` returns only
  `main_menu.tscn`; `ui/menus/` holds the whole family; the two source
  finds (`nodes/SlotButtonNode*`, `ui/backdrops/backdrop.tscn`) return
  non-empty sets; the entry's `ext_resource` rows name `ui/menus/` paths;
  `PackedScenes.gd`'s preload strings name `ui/menus/` paths.
- **GREEN:** the moves + source deletions + reference carriage above.
- **Tier marks:** no authored test — instrument class: fact checks.
- **Instrument:** SC-1's finds (target-tree inventory against the R-1 list;
  source-vacated finds returning empty, StartMenu excluded — it vacates in
  item 5) plus grep of the entry's `ext_resource` rows, the flow script's
  loader string, and `PackedScenes.gd`'s preload strings for the migrated
  paths, plus the interior-row leg: grep of every moved scene's
  `ext_resource` rows for the moved-path token class —
  `ui/menus/…(tscn|gd)` scene/script paths and `nodes/SlotButtonNode` —
  returning no rows (the stale-reference leg of SC-4 verified at the item
  that owns the move; the retained `ui/menus/*.tres` style-box ext rows and
  the backdrop PNG row correctly fall outside that class).

### Item 2 — theme re-point (SC-5)

- **Deliverable:** the moved scenes binding the predecessor theme —
  `menu_shell.tscn` and `main_menu.tscn` — re-point their `theme` rows to
  `res://themes/game_theme.tres` (the re-point leg of R-4). No row leaves
  the nodes: the stylebox/focus/font rows ride their later items, and the
  look is continuous because the per-node rows still override until their
  removal items land.
- **RED:** grep of `menu_shell.tscn` and the entry scene for `menu-theme`
  finds the binding rows; grep for `game_theme` finds no rows in either.
- **GREEN:** the two re-points above.
- **Tier marks:** no authored test — instrument class: fact checks.
- **Instrument:** grep of `scenes/menus/menu_shell/menu_shell.tscn` for
  `menu-theme` (no rows) and `game_theme` (rows present); grep of
  `scenes/menus/main_menu/main_menu.tscn` same (SC-5's re-point clauses).

### Item 3 — variation rows: placement, carrier removal, size read-backs (SC-2 + SC-3)

- **Deliverable:** every migrated text node states its style role via the
  #49 vocabulary and carries zero `theme_override_fonts` /
  `theme_override_font_sizes` rows, with the single designed exception named
  by the spec's R-2: the entry's `TitleLabel` also carries
  `theme_override_font_sizes/font_size = 128` (the consumed template's own
  base scene sets 48 on that node — addons/ base content is unmodifiable —
  and a base override outranks theme-served sizes, so without the row R-3's
  donor 128 fails): slot buttons (`SlotButton`), the
  Select/Erase hints plus their donor `custom_fonts` siblings (the Exit/
  Scroll labels, the instruction labels) onto `Prompt` with their delivered
  per-node ink (`theme_override_colors`) rows riding unchanged, menu titles
  — the entry's `TitleLabel` and the Options `Settings` label whose 128
  rides the `Title` pin (`Title`), and the family scenes' title labels —
  the About credit text (`Body`); each site's orphaned font `ext_resource`
  row leaves its scene with its binding; the menu-family
  `RichTextLabel`'s per-node `theme_override_fonts/normal_font` row leaves
  its scene (no size override exists or returns; the theme's `RichTextLabel`
  type rows serve the donor 64); the retained styling class stands — ink
  rows, the RTL's empty `normal`/`focus` boxes, the three ProgressBar
  `styles/fill` rows binding the retained title-bar ext id, the
  ProgressBars' background stylebox rows and their invisible-ink rows.
- **RED:** grep over `scenes/menus/` for `theme_override_fonts\|
  theme_override_font_sizes\|CherokeeHandone-` returns the per-node font
  and size rows (including the entry's `TitleLabel` rows and the RTL's
  `normal_font` row); variation-role greps at the migrated R-2 nodes return
  none of the `Prompt`/`Body`/`SlotButton`/`Title` assignment rows.
- **GREEN:** the row placements + carrier-row removals above, authored via
  gdmcp.
- **Tier marks:** no authored test — the static instrument is a fact check;
  the probe leg is recorded dispatch evidence (below).
- **Instrument:** SC-2's full clause set — the carrier-class grep returning
  exactly the entry's designed TitleLabel row (`theme_override_font_sizes/
  font_size = 128`) and no others; the two-step ext-id resolution over the
  options scene returning
  the three `styles/fill` rows (the zero-`theme_override_styles/normal`
  condition completes at item 4, its Settings normal row riding until
  there); the variation-row greps at the named nodes; the retained-class
  greps (ink, empty boxes, background styleboxes) holding; plus the probe —
  an executed gdmcp editor-script read-back on the launched engine listing
  live sizes: the ten slot buttons (64), the entry title (128), the
  prompt-class sites (64), About's pairing (48/64/64), HowToPlay Exit/Scroll
  (64), and the RTL body (64) — output recorded to the issue's evidence
  folder; empty output is a failed call.

### Item 4 — stylebox-row removals (SC-5)

- **Deliverable:** the named stylebox bindings leave — the entry
  `TitleLabel`'s `theme_override_styles/normal` row (the `Title` variation
  placed at item 3 owns that look and the theme's `Title/styles/normal` row
  carries the stylebox content) and its per-node `theme_override_styles/
  focus` focus-bar rows on the menu buttons (the base `Button/styles/focus`
  row serves the affordance) with the now-orphaned `focus-bar-style-box`
  ext row leaving the entry scene (the `.tres` file itself stays on disk);
  the `OptionsMenu` `Settings` title label's `theme_override_styles/normal`
  row leaves; the Settings label's font/size rows are already gone (item
  3's carrier class); the entry's and other migrated nodes' ink rows and
  empty-`StyleBox` rows stay per R-4, the TitleLabel's designed override
  size row riding (the spec's R-2 exception — not a removal object here).
- **RED:** the two-step ext-id resolution over the entry scene finds
  `theme_override_styles/normal` bindings of the title-bar ext id; grep of
  the entry finds `focus-bar-style-box` rows (its binding rows and the ext
  row); grep of the Settings-label block in the options scene finds its
  `theme_override_styles/normal` row.
- **GREEN:** the removals above.
- **Tier marks:** no authored test — instrument class: fact checks.
- **Instrument:** SC-5's full clause set — the entry's greps (no rows for
  the font/size/focus classes; no `theme_override_styles/normal` bindings of
  the title-bar ext id via the two-step form), the options scene's greps,
  the three export rows' migrated paths (carried by item 1 — verified as
  prior-carriage state here, not new work), and item 2's re-point state
  re-read; the entry's font-class grep reads its designed TitleLabel row as
  the exception's exactly-one expected row.

### Item 5 — StartMenu retirement (SC-4, with R-5's `is StartMenu` clause)

- **Deliverable:** `ui/menus/StartMenu.tscn` + `.gd` (with sidecars)
  deleted; the shell's `is StartMenu` branch deleted in the same change
  (coupling reason: the branch names the deleted class — separating them
  strands a class reference in the still-present shell script between
  items, an unparseable window); every StartMenu reference swept and updated
  or removed — the full test-suite surface: `test/P4WiredLoopProbe.gd`'s
  menu-path list, whose five `ui/menus/` rows resolve as a class — the
  retired `res://ui/menus/StartMenu.tscn` row replaced per edge case 1 (the
  route asserting the current flow) and the four family rows
  (SelectGameSlot/OptionsMenu/HowToPlay/AboutMenu) re-pointed to the
  migrated paths — together with the probe's run-time `load()` sites
  outside that list (`res://ui/menus/OptionsMenu.tscn`
  at its slider-persistence rows, `res://ui/menus/SelectGameSlot.tscn` at
  its save-slot row), and `test/P5LaunchProbeTest.gd`'s
  `res://ui/menus/SelectGameSlot.tscn` row, and `test/P5MenuAudioProbe.gd`'s
  `res://ui/menus/BaseMenu.tscn` row — all re-pointed to the migrated paths
  (`BaseMenu.tscn` → the moved `menu_shell.tscn`; `load()` rows fail at run
  time only, so they may wait for this sweep and no compile breakage sits
  between item 1 and here); `nodes/PackedScenes.gd`'s `StartMenu`
  preload const REMOVED (the spec's own resolution: a reference to a deleted
  file cannot be updated, and the const has zero consumers), the flow
  script's contract comments' `StartMenu` token wording (R-6's comment
  sweep; the script's behavior contract stands), and any other surface the
  sweep finds. The checker surface is the designed exception:
  `scripts/check_p4_presentation.py`'s registered menu-path/`StartMenu`/HUD
  rows hold their pre-part state by design (umbrella #48's R-3 serialized
  handoff; the successor part's checker sweep updates them) and this item's
  instrument asserts no other `.py` carries the tokens.
- **RED:** `find mukunum-akisuwok-mayuk/ui/menus -name 'StartMenu*'` returns
  both files + sidecars; a repo-wide grep (code/scene/project rows) for
  `StartMenu` finds the probe rows, the `PackedScenes.gd` preload, the flow
  script's comment tokens, the shell script's `is StartMenu` branch, and the
  checker script's registered rows (the exception state, read intact).
- **GREEN:** the deletion + branch removal + reference sweep above.
- **Tier marks:** no authored test — the updated probe file is an existing
  suite member riding `scripts/run-tests.sh` (item 8's run); instrument
  class: fact checks.
- **Instrument:** SC-4's sweep with the part-close exceptions stated —
  `StartMenu` grep returning no rows over `*.gd|*.tscn|project.godot` in
  the project tree; the probe's updated path list naming the current flow;
  zero `ui/menus/` scene-path rows across the `test/` surface (the P4/P5
  load rows re-pointed); the `is StartMenu` clause gone from the shell
  script; and the `.py` sweep showing only the checker's registered rows.

### Item 6 — shell modernization (SC-7)

- **Deliverable:** the moved shell script's `class_name BaseMenu` renamed
  `GameMenuShell`; every `BaseMenu` class reference updated (the family
  scripts' `extends BaseMenu` rows; the scene's script binding already
  carries the moved path); the shell scene's root node-name row
  (`[node name="BaseMenu" ...]`) reworded to a `BaseMenu`-free name — its
  safety ground: the four sub-menu instances carry their own node names and
  no script or external row references the root by that name; the 3.x-eroded
  code deleted — the
  `_find_presenting_main_menu` method and its call site, the shell's
  zero-caller `_nav_to_start_menu` method; `main/Main.gd`'s live method of
  the same name stays (outside this gate's object per the spec).
- **RED:** grep over the migrated surfaces for `class_name GameMenuShell`
  returns no rows; grep for `BaseMenu\|_find_presenting_main_menu\|
  _nav_to_start_menu\|is StartMenu` over `scenes/menus/` + `ui/menus/`
  returns the class declaration rows, the shell scene's root node-name row
  (`name="BaseMenu"`), and the method rows.
- **GREEN:** the rename + node-name reword + dead-code deletions + extends
  updates above, authored via
  gdmcp with compile-error review per the mandate.
- **Tier marks:** no authored test — instrument class: fact checks.
- **Instrument:** SC-7's full clause set — `class_name GameMenuShell`
  (exactly one row), the dead-code greps (no rows over the migrated
  surfaces), and the `ui/menus/` emptiness find (empty set — item 5's
  deletion carried the last script/scene files out).

### Item 7 — retained state + doc state (SC-8)

- **Deliverable:** the same-change doc mandate's object —
  `mukunum-akisuwok-mayuk/AGENTS.md`'s flow-shape section updated to the
  post-move state (the flow-script path row
  `scenes/menus/main_menu/main_menu_game_flow.gd`, the `StartMenu`
  retirement wording matching the swept reality, no pre-move `ui/menus/`
  script path). The retained-content assertions (both style-box `.tres`
  files at their paths; the OptionsMenu ProgressBars' `styles/fill` rows
  referencing the file) are verified here as carried state — items 1, 3,
  and 4 never touched the file or those fill rows; a failure here is a
  scope breach to fix in the owning item.
- **RED:** grep of `mukunum-akisuwok-mayuk/AGENTS.md` for
  `ui/menus/main_menu_game_flow` returns the pre-move row; no new-path row
  exists.
- **GREEN:** the doc row update.
- **Tier marks:** no authored test — instrument class: fact checks.
- **Instrument:** SC-8's full clause set (file existence on the two
  `.tres`; the fill-row reference greps; the doc-state greps both
  directions).

### Item 8 — flow probe + full suite, and the part-close verification pass (SC-6)

- **Deliverable:** the menu flow demonstrated live on the chain — the
  launched engine session driving the framework's presentation path: main
  menu opens, slot select opens through `SceneLoader`, a sub-menu opens and
  closes back — and `bash scripts/run-tests.sh` green including the updated
  probe suite. Part close: every SC instrument (SC-1..SC-8) re-runs over the
  final tree state per the spec's completion gate — SC-4's doc-surface leg
  and SC-8's retained-content legs close there, and SC-2's zero-normal
  condition plus SC-3's full node listing re-read in the part-close
  verification.
- **RED:** at this item's start the flow runs against the pre-final state —
  the engine probe would surface any broken packed-scene retarget, stray
  font-row, or dangling reference the earlier items missed; the failing
  state is any non-completing transition or red suite.
- **GREEN:** fixes found by probe/suite failings land on the file the
  failing surface names, via gdmcp, as part of this part's tree; the item
  owns the run and the re-run-on-fixed state.
- **Tier marks:** no authored test — instrument class: recorded dispatch
  evidence (launch probe) + the suite run; no test enters a file.
- **Instrument:** SC-6 — executed launch probe output listing the completed
  transitions; `scripts/run-tests.sh` green; plus the part-close re-run of
  all SC instruments recorded to the issue's evidence folder.

## 4. Dependency order

| # | Item | Reason it precedes its dependents |
|---|---|---|
| 1 | The structural move (SC-1) | Creates the target tree every later item edits; its reference carriage (including `PackedScenes.gd`'s compile-time preloads) leaves the tree loadable, so every later RED operates on the migrated paths. |
| 2 | Theme re-point (SC-5) | The re-point must exist before item 3, because the variation rows item 3 places resolve only in `game_theme` — and the item-3 probe's liveness requires it. |
| 3 | Variation rows (SC-2 + SC-3) | Places the variation rows and removes the carrier class. Must precede item 4: per-site look continuity — a node's `normal`/`focus` rows may leave only when the variation already serves its role (removing the title's normal row before `Title` lands would render 96 with no stylebox). |
| 4 | Stylebox-row removals (SC-5) | Last leg of the theming: the stylebox bindings leave only after the variation rows serve them (item 3); the two-step stylebox resolution reads its final form here. |
| 5 | StartMenu retirement (SC-4 + R-5 clause) | The class-coupled deletion (`is StartMenu` branch) must ride the file deletion; the branch references code in the not-yet-renamed shell script, which is why it precedes the rename. |
| 6 | Shell modernization (SC-7) | The rename + dead-method deletions land on the moved, already-branch-free script; the `ui/menus/` emptiness (item 5's deletion) is already true for its instrument. |
| 7 | Retained + doc state (SC-8) | The doc row states the final moved-path reality (settled after items 1–6); the retained-content assertions close on the settled tree. |
| 8 | Flow probe + suite + part close (SC-6) | Final gate — runs last; every earlier item's state is present, so probe/suite failings name no missing predecessor state. |

No cycles: each item's RED reads a state its predecessors created (stated in
each RED); nothing reads a state a later item creates.

## 5. Traceability

| Item | SC(s) |
|---|---|
| 1 | SC-1 (the SC-4 moved-path greps for the scene/script family ride its carriage; SC-5's export clause carried) |
| 2 | SC-5 (the re-point clauses) |
| 3 | SC-2 (+ SC-3's full probe) |
| 4 | SC-5 (the remaining clauses; SC-2's zero-normal condition completes here) |
| 5 | SC-4 (+ SC-7's `is StartMenu` clause) |
| 6 | SC-7 |
| 7 | SC-8 |
| 8 | SC-6 (and the part-close re-run of SC-1..SC-8) |

Every SC is covered by at least one item; every item traces to at least one
SC.

## 6. Verification summary

- **Fact checks** (grep/find at the moment of the item): items 1, 2, 4, 5,
  6, 7 (and the static legs of item 3).
- **Recorded dispatch evidence** (executed engine output recorded to the
  issue's evidence folder): item 3's size probe, item 8's launch probe +
  suite run; every gdmcp authoring batch's output reviewed per the
  authoring mandate.
- **Authored tests:** none. `test/P4WiredLoopProbe.gd` and the gdUnit suite
  are existing committed surfaces; no tier assignment is needed for new
  tests, and no scratch observation enters a test file (probe outputs are
  recorded dispatch evidence).
- **Cycle-time runs:** the eight items run in order on the feature branch;
  `scripts/run-tests.sh` runs at item 8 (the part's single in-branch suite
  run), after the probe-update item 5 has landed.
- **PR-check time:** PR review re-states the part-close pass (all eight SC
  instruments over the merged-to-be tree) per the `git-workflow-pr` card.

## 7. Status boundary

No STATUS fields, completion markers, or progress indicators live in this
body; pipeline state lives with the pipeline, and measured loop history
appends to `.issues/50/audit/validation.yaml` per the canonical rule.
