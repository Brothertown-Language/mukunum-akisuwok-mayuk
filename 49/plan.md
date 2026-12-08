# Plan — #49 Part 1: font consolidation and the theme of record

## Goal

Implements issue `mukunum-akisuwok-mayuk#49`'s spec (validated PASS, 9 rounds,
2026-12-08): the typeface consolidates to one imported resource
(`fonts/cherokee_handone.ttf` moved out of `fonts/data/` with its `.import`
sidecar), a rebuilt theme of record is authored at
`res://themes/game_theme.tres` — the current theme's functional row families
preserved under the consumer rule, plus the design's default font/size pair,
the seven type variations, the `RichTextLabel` type rows, and the `Button`
focus stylebox row — and the `gui/theme/custom` project setting re-points to
the new theme. Surfaces touched: `mukunum-akisuwok-mayuk/fonts/`,
`mukunum-akisuwok-mayuk/themes/`, `mukunum-akisuwok-mayuk/project.godot` —
engine-owned files only, authored through `gdmcp` exclusively (R-8). No scene
edits; deletions belong to #52.

## Execution surface

- **Repository**: workspace root is the parent repo (`mukunum-akisuwok-mayuk`,
  `owner: Brothertown-Language`, GitHub, remote `origin` over ssh); all work
  binds to the session's `project_root`. The Godot project tree is the
  subdirectory `mukunum-akisuwok-mayuk/`.
- **Branch**: `feature/49-theme-of-record`, cut from the trunk tip verified at
  implementation start (the `git-workflow-branch` card verifies live; the
  branch exists before the first file modification). One branch, one PR;
  `Closes #49` at PR time; per-item commits are squashed to one per the
  stacked-PR shape at PR prep.
- **Environment facts the items depend on** (verified live 2026-12-08):
  vendored Godot 4.7-stable binary at `.godotengine/Godot_v4.7-stable_linux.x86_64`;
  `gdmcp` v1.0.8 at `.tools/gdmcp/bin/gdmcp` (invoked from the workspace root,
  never system PATH); the editor session via `./launch.sh --editor-only`
  (Xvfb default display, the `godot_mcp` MCP service on loopback :9080) —
  `gdmcp` connects only while that editor session runs; the engine-instance
  lifecycle SOP applies (the editor is stopped at the session's end of engine
  work). Test runs: `bash scripts/run-tests.sh` from the workspace root
  (import-isolated per issue #36 — the harness copies the tree, so the suite
  never races the working tree or the live editor).
- **Issue-store note**: the `.issues` gitlink in the parent tree records the
  store's commit at each parent commit (precedent: PR #47 carries the moved
  gitlink with its work commits). The store commits produced by this cycle's
  plan/evidence updates ride the branch's work commits the same way — a store
  pointer movement is store data, not a parent-project submodule drift, and
  rides the PR's content commit (disposition: include, per the PR card's
  dirty-pointer gate and the #47 precedent).
- **Authoring route**: every engine-file create/rename/edit routes through
  `gdmcp` tool calls against the live editor session (R-8). Every authoring
  batch verifies its returned output — a `success` flag with an empty output
  array is a failed call (the #46 edit-verification ruling in the root
  AGENTS.md); the engine console is checked for compile/runtime errors after
  each batch.

## Items

Daisy-chained — item N's completion is item N+1's RED precondition. Each item
is one concern, independently verifiable, committable, and revertable.

### Item 1 — the font file consolidation

- **Deliverable**: inside the Godot project, `fonts/data/CherokeeHandone.ttf`
  and its `.import` sidecar are moved (via `gdmcp`) to
  `fonts/cherokee_handone.ttf` + `fonts/cherokee_handone.ttf.import`, with the
  sidecar's path fields pointing at the new location; the editor session's
  import pass then regenerates the import cache for the moved resource (the
  resource UID survives — the same imported resource at a new path).
- **RED**: the fonts inventory lists `fonts/data/CherokeeHandone.ttf` (+ its
  `.import`) and holds no `fonts/cherokee_handone.ttf` pair — the path the
  rebuilt theme must bind does not exist, so Items 2–5's font references are
  premature until this runs.
- **GREEN**: the `gdmcp` file-move calls over the `.ttf` and its `.import`
  (receipt with non-empty output per the authoring route), then the editor
  session's reimport observed clean (no import errors in the engine console).
- **Tier marks**: authors no tests — instrument classes: fact checks (the
  find inventory, the sidecar grep) and recorded engine receipts (the gdmcp
  tool outputs) captured to the evidence record.
- **Instrument**: `find mukunum-akisuwok-mayuk/fonts -maxdepth 2 -name
  'CherokeeHandone*'` compared pre/post; a grep of the moved sidecar naming
  `fonts/cherokee_handone.ttf`; the captured tool receipts.

### Item 2 — the rebuilt theme of record

- **Deliverable**: `themes/game_theme.tres` authored via `gdmcp` as a `Theme`
  resource carrying: (a) the R-2 default pair — `default_font` bound to
  `res://fonts/cherokee_handone.ttf` (`FontFile`) and `default_font_size = 96`;
  (b) the seven R-3 type variations at their pinned values (no others);
  (c) the R-4 `RichTextLabel` type row set and the `Button` `styles/focus` row
  (the current `focus-bar-style-box.tres` content); (d) every remaining
  `menu-theme.tres` row family whose control type passes the consumer rule —
  carried at its current values (preservation is the change; only R-2..R-4's
  named rows apply their pinned values), with the stylebox sub-resources and
  icons those families reference brought whole.
- **RED**: `themes/game_theme.tres` does not exist in the tree; the tree's
  theme of record `menu-theme.tres` carries no type variation, and none of
  the seven R-3 names resolves as a type row anywhere in the tree's theme
  content (vendored template example themes exist and are irrelevant — the
  variation system the spec delivers does not exist at the project's of-record
  level); the project setting still names `themes/menu-theme.tres`.
- **GREEN**: the `gdmcp` resource-authoring call producing the complete
  `Theme`; verification is the instrument set below, remediated in place if
  any named pinned value or consumer-rule row is off.
- **Tier marks**: authors no tests — instrument classes: fact checks (the
  SC-2 grep set, the SC-3 consumer sweep), and the SC-6 script-extracted
  row-diff (Item 3, which owns it).
- **Instrument**: the SC-2 grep set — each pinned row literal and each
  variation's `[resource]` type list greps in
  `mukunum-akisuwok-mayuk/themes/game_theme.tres`; the SC-3 per-family
  consumer sweep — for every carried family, a consuming-surface grep (the
  R-1(a) surface scope, excluding `.godot/` and `reports/`, and never counting
  the theme's own rows) finds at least one reference, and the named residue
  families (`Editor*`, `GraphEdit*`, `GraphNode*`, `GraphEditMinimap`,
  `ProjectSettingsEditor`, `ToolButton`, `FileDialog`) grep to zero in the
  new theme.

### Item 3 — the preservation row-diff

- **Deliverable**: executed row-diff evidence — a session-side script extracts
  the (type, row)→value multiset of `game_theme.tres` and of
  `menu-theme.tres` under the consumer rule, excluding exactly R-2..R-4's
  named rows, and its output shows zero differences.
- **RED**: run against the post-Item-2 state — the first diff run names every
  delta; a zero-difference output is impossible before Item 2 exists.
- **GREEN**: any named delta is reconciled by fixing `game_theme.tres` in
  place via `gdmcp` (the carried value restored, or a named design row
  corrected), and the diff re-runs to zero.
- **Tier marks**: authors no tests — the diff script is an `ephemeral`
  session-side instrument (kept out of test files and the repo tree); its
  executed outputs are recorded to the evidence record.
- **Instrument**: the python3 row-diff script run over both theme files; the
  full captured output (not a summary) rides `.issues/49/evidence/`.

### Item 4 — the project-setting re-point

- **Deliverable**: `mukunum-akisuwok-mayuk/project.godot`'s
  `gui/theme/custom` row reads `res://themes/game_theme.tres`, written via
  `gdmcp` project-settings tooling against the editor session.
- **RED**: the project's `gui/theme/custom` row still names
  `themes/menu-theme.tres` — the of-record theme the change replaces
  (verified live 2026-12-08).
- **GREEN**: the settings write lands; the exact-row grep verifies it.
- **Tier marks**: authors no tests — fact-check instrument.
- **Instrument**: `grep -n 'gui/theme/custom' mukunum-akisuwok-mayuk/project.godot`
  — the exact row literal must match.

### Item 5 — the live-engine probe

- **Deliverable**: the SC-5 executed editor-script probe run against the live
  `gdmcp` editor session: the theme of record loads; each of the seven
  variation names resolves; each pinned row reads back at its pinned value
  through the engine's own theme lookup, under the reader-set liveness
  discipline (a row name is verified against the engine's reader set before
  any probe trusts it — `ThemeDB.get_default_theme()` presence and the
  rendered-pixel discipline the root AGENTS.md mandates); the import chain's
  integrity rides the live load (SC-1's live prong home per spec validation
  round 6).
- **RED**: against the pre-Item-2 tree, the probe cannot resolve
  `res://themes/game_theme.tres` (the path is absent) and no variation
  resolves — every probe assertion fails by absence.
- **GREEN**: the probe's output array lists each query and its read-back
  value, matching the pinned values; an empty or failed output array is a
  failed call (diagnose, never save-through); the engine console carries no
  new compile/runtime errors.
- **Tier marks**: authors no tests — recorded dispatch evidence: the executed
  probe receipt (gdmcp editor-script output plus the console check) rides the
  evidence record.
- **Instrument**: the `gdmcp` editor-script executed call (per the #46
  engine route); the captured receipt in `.issues/49/evidence/`.

### Item 6 — the suite gate and the final tracked-file sweep

- **Deliverable**: the cycle's closing gates on the complete state:
  `bash scripts/run-tests.sh` from the workspace root exits 0 (report under
  `mukunum-akisuwok-mayuk/reports/report_N/`, zero failing tests); the
  branch's tracked-file list carries every `.uid` sidecar payload the work
  generated or moved (SC-8 — beside every created/renamed/edited engine file
  in this part's scope, the moved font's sidecar work included); the SC-1
  final inventories match the spec's exact lists.
- **RED**: the suite run against the changed tree — nothing in the cycle has
  yet demonstrated the change keeps the suite green, so the instrument's
  asserted passing state is falsifiable: any theme-level regression the
  change produces appears as failing tests (the run's own record from the
  baseline state is green, establishing the regression bar the change stands
  against); the pre-commit sweep reads the branch's tracked list and names
  any untracked-or-missing sidecar beside the work's files — the moved
  `.ttf`'s `.import` sidecar included (in this codebase `.tres` uids ride
  inline in the resource files and the `.ttf` uid rides its `.import` sidecar;
  any generated `.uid` payload is tracked, never ignored).
- **GREEN**: the suite run exits 0 with the captured report; the sweep shows
  zero untracked-or-missing `.uid` entries beside the work's engine files;
  the two find inventories compare exact. The cycle's commits then stage the
  complete state per the `git-workflow-commit` card.
- **Tier marks**: authors no tests — the instrument is the existing committed
  gdUnit suite (R-8's stated test route; unchanged tier) plus fact checks.
- **Instrument**: `bash scripts/run-tests.sh` (exit code + report file);
  `git diff --name-only <base>..HEAD` swept for `.uid` entries and for the
  sidecar duty; the SC-1 find inventory compares. **Pre-existing-failure
  carve-out (recorded re-evaluation pass, 2026-12-08):** the trunk baseline
  runs red in `test/P5MenuAudioProbe.gd` (2 cases) — a pre-existing defect
  outside this part's scope, root-caused and dispositioned to fix issue
  `mukunum-akisuwok-mayuk#53` (the harness forces Godot's Dummy audio
  driver; the probes' bus-peak instrument cannot pass under it — executed
  A/B evidence on the ticket; the review-capture WAV rides its evidence
  folder). The gate's bar: every suite green except the two dispositioned
  probe cases, zero failures in the change's areas (fonts/themes/project
  setting), and no NEW failure versus the baseline record; the two cases
  re-verify when #53's fix lands. A failure outside the dispositioned set
  is a finding to fix before the PR.

## Dependency order

Execution runs 1 → 2 → 3 → 4 → 5 → 6; no cycles:

1. **before 2**: the theme's `res://` font binding names the post-rename path;
   a theme authored before the rename would bind a path that does not exist.
2. **before 3 and 4**: the row-diff reads the theme's carried rows (the theme
   must exist); the re-point makes the new theme the of-record — a setting
   change before the theme exists would leave the engine's theme load dangled.
3. **before 5**: the preservation guarantee is asserted on the file state
   before the probe's behavioral read-backs; a preservation delta found by
   Item 3 is fixed before the probe — the probe's read-backs would otherwise
   verify values over a state that is not yet the delivered one.
4. **before 5**: the probe verifies the theme of record through the project
   setting (the probe's load path is the of-record one).
5. **before 6**: the suite and the sweeps close the cycle over the final
   state — the tracked-file list the sweeps read is the state the cycle
   commits.

Items 3 and 4 are mutually independent; each still precedes 5.

## Traceability

| Item | SC(s) | Requirements routed |
|---|---|---|
| 1 | SC-1 (fonts prong), SC-8 | R-2 (rename), R-7, R-8 |
| 2 | SC-1 (themes prong), SC-2, SC-3 | R-1, R-2 (default rows), R-3, R-4, R-8 |
| 3 | SC-6 | R-1(b) (preservation) |
| 4 | SC-4 | R-5 |
| 5 | SC-5 | R-6, R-8 (engine route) |
| 6 | SC-7, SC-8 | R-8 (test route), R-7 (final sweep) |

Every SC (SC-1..SC-8) is covered by at least one item; every item traces to at
least one SC. No orphan in either direction.

## Verification summary

- **Fact-check instruments** (run at cycle time; receipts recorded to
  `.issues/49/evidence/`): Items 1, 2, 3, 4, 6 — find inventories, grep sets,
  the python3 row-diff, the tracked-file sweep.
- **Recorded dispatch evidence**: Item 5's executed editor probe (the gdmcp
  editor-script receipt plus the engine-console check, under the
  edit-verification ruling) — captured with its full output array.
- **Authored tests**: none. No test files are created by this plan; the
  committed gdUnit suite is R-8's stated test route (unchanged tier) and
  provides SC-7. The row-diff script stays an `ephemeral` session-side
  instrument, never a committed test artifact; scratch observations never
  enter test files.
- **PR-check time**: the pre-create checklist's evidence re-establishment —
  if a rebase moves the branch's base before the create, the suite run (Item
  6's instrument) re-executes; the file-fact instruments re-run against the
  re-based state under the PR card's duty.
- **Heavy tiers**: none authored; nothing is added to any default run.
