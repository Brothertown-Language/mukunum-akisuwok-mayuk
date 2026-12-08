# Plan — #51: the HUD migrated onto the variation system

## 1. Goal

Implements the validated record `mukunum-akisuwok-mayuk#51` (part 3 of the presentation point's serialized batch — #50's delivery precedes it on trunk): the in-game HUD moves to `scenes/hud/player_hud.tscn/.gd`, every per-node font/size/outline/ink row leaves the scene in favor of the #49 variation roles (`HudHeader`, `HudScore`, `HudOverlay`, `Body`), the theme binding re-points to `res://themes/game_theme.tres`, the retained non-font styling stands, every repo-wide reference to the old paths sweeps (the checker's surface included — the batch's shared checker update rides this part), and the committed suite runs green on the carrying chain. Artifact surfaces: `mukunum-akisuwok-mayuk/scenes/hud/` (new, gdmcp-authored), the vacated `mukunum-akisuwok-mayuk/ui/hud/PlayerHud.*` (deleted via gdmcp), the consuming references (`main/Main.tscn`, `main/Main.gd`, `test/P4WiredLoopProbe.gd`), `scripts/check_p4_presentation.py` (the checker's batch update), and the engine project's `.uid` sidecar set that the move touches.

## 2. Execution surface

Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session root `/home/muksihs/git/mukunum-akisuwok-mayuk`). Branch: the `git-workflow-branch` card's feature branch off fresh trunk (naming intent: `feature/51-hud-variation-migration`); base tip recorded at creation. Engine-file authoring routes exclusively through the gdmcp CLI (`.tools/gdmcp/bin/gdmcp`, the editor served by `./launch.sh` under Xvfb serving `:9080`) — the #31 mandate; the repo AGENTS.md's authoring rules govern every engine-file edit of this plan (the `.uid` tracking rule; the edit-verification rule — every authoring batch's returned output reviewed against its expected outcome, an empty-output call a failed call; the theme-item liveness rule — variation names verified against `ThemeDB`'s reader set and the rendered pixels before any probe trusts them). Environment facts the items depend on: the vendored engine + gdmcp provisioned (verified this session); `scripts/run-tests.sh` the only test route (the #40/#53 contract); the trunk state verified live 2026-12-08 — `mukunum-akisuwok-mayuk/ui/hud/` holds `PlayerHud.tscn`, `PlayerHud.gd`, `PlayerHud.gd.uid`, `PlayerHud-StyleBoxFlat.tres`; `scenes/` holds `menus/` only; the consuming references verified: `main/Main.tscn`, `main/Main.gd`, `test/P4WiredLoopProbe.gd`; the checker's old-path rows verified: the `MENU_HUD_SURFACES` list's HUD rows + the segment-built resolver in `scan_sc8` + the `ui/menus/...` rows (the pre-#50 menu forms the checker still carries — this part's pass carries the batch's full checker update per the umbrella's serialized R-3).

## 3. Items

**Item 1 — the migration's tree change (SC-1).**
- **Deliverable:** the HUD's scene and script live at `mukunum-akisuwok-mayuk/scenes/hud/player_hud.tscn/.gd` (the script colocated; the `PlayerHud` class declaration retained; the script's `.uid` sidecar moves with it; scene uids ride embedded — no `.tscn.uid` files exist or are produced), the `Control` node's `theme` binding re-points to `res://themes/game_theme.tres` (no `menu-theme` ext id or binding row remains), `ui/hud/`'s `PlayerHud.tscn`/`PlayerHud.gd`/`PlayerHud.gd.uid` are deleted via gdmcp, and the consuming references (the repo-verified set: `main/Main.tscn`, `main/Main.gd`, `test/P4WiredLoopProbe.gd`) re-point in the same change (the tree stays consistent at the item's commit — no dangling references).
- **RED:** `find mukunum-akisuwok-mayuk/scenes/hud` returns nothing (the target tree absent today) — the SC-1 existence gates fail against current state.
- **GREEN:** the gdmcp-authored move + binding re-point + the consuming re-points + the deletions (+ the `.uid` sidecar's git move tracked).
- **Tier marks:** no authored test; instrument class = fact checks (finds + greps) and the headless probe of the project load.
- **Instrument:** SC-1's instrument set (the `find` gates, the two-step ext-id binding resolution, the vacated-source `find`).

**Item 2 — the variation roles carry the look (SC-2).**
- **Deliverable:** the migrated scene carries zero `theme_override_fonts`, `theme_override_font_sizes`, `theme_override_colors`, `theme_override_constants/outline_size` rows and zero wrapper-font references (node rows and `ext_resource` path rows alike — the `CherokeeHandone-` token hits zero); every named node states its role (`theme_type_variation` rows: TL, Challenge → `HudHeader`; Score → `HudScore`; Paused → `HudOverlay`; the five instruction labels → `Body`); the R-4 retained rows stand byte-in-content: the Paused `theme_override_styles/normal` binding `res://ui/menus/title-bar-style-box.tres` (its ext-id resolution unbroken) and the three `VSeparator` `theme_override_styles/separator` rows binding the scene-local `StyleBoxEmpty` sub-resource (the scene-local sub-resource definition unchanged).
- **RED:** the SC-2 grep set over the migrated scene returns rows today (the trunk scene's per-node font rows at the #51 record's cited lines, the wrapper-font `ext_resource` rows at 6, 7, 9, 10) — the zero-row expectation fails against current state.
- **GREEN:** the gdmcp-authored scene edit removes the override/wrapper rows and adds the role declarations; the retained rows stand.
- **Tier marks:** no authored test; instrument class = fact checks (greps + the ext-id resolution).
- **Instrument:** SC-2's instrument set (the zero-token greps, the per-role `theme_type_variation` greps, the retained-Paused-row ext-id resolution, the separator-row retention check).

**Item 3 — the delivered look read back live (SC-3).**
- **Deliverable:** the executed read-back probe: in a live gdmcp engine session (the launcher under Xvfb), each migrated text node's effective size and outline read back at the R-5 delivered values (TL 64/outline 10, Score 96/outline 12, Challenge 64/outline 10, Paused 128/no outline, instructions 48/no outline), read through the engine's lookup at the same node paths (liveness-consistent; the probe's returned values for an unverified item never trusted — the theme-item liveness discipline holds).
- **RED:** the probe asserts the delivered values at the post-migration nodes — pre-items 1–2 the probe's targets do not exist at the pinned paths (the read-back against a live trunk session reads the per-node-override values through the old mechanism) — the SC-3 gate fails until the migration is in force.
- **GREEN:** none (verification item riding items 1–2's change; the probe is the instrument of record).
- **Tier marks:** no authored test; the probe is ephemeral-class session tooling (an editor-script probe, its outputs recorded under the store record's `evidence/` root — never committed as a test file).
- **Instrument:** SC-3's executed editor-script probe (empty output = a failed call, per the record's authoring discipline).

**Item 4 — the reference sweep and the checker's batch update (SC-4).**
- **Deliverable:** zero references to the old HUD path forms remain repo-wide across the R-6 file set (code, scenes, project rows, configs — outside store/history and the engine-managed cache), and `scripts/check_p4_presentation.py` carries the batch's full update: the `MENU_HUD_SURFACES` list's forms read the live trees (the HUD's `scenes/hud/player_hud.*` forms and #50's delivered `scenes/menus/...` forms replacing the stale `ui/hud/...` and `ui/menus/...` rows), the `scan_sc8` segment-built resolver re-points to the new path, and the `router_needed` map's keys read the live trees — the checker's `--sc4/--sc2/--sc8` gates run green post-update (the checker was crash-bound on trunk against the moved trees; this part's pass carries the full fix per the umbrella's serialization).
- **RED:** the SC-4 grep set against current state returns rows: `ui/hud/PlayerHud`-form references in the checker (literal + segment) and the stale `ui/menus/` row set — the zero-rows and updated-coverage expectations fail against current state.
- **GREEN:** the checker edit + any final repo-wide sweep re-point the forms close, then the checker's gate run executes green.
- **Tier marks:** no authored test; instrument class = fact checks (greps) + one executed checker gate run (recorded dispatch evidence).
- **Instrument:** SC-4's instrument set (the repo-wide greps over `*.gd|*.tscn|*.py|project.godot`; the checker's token-form sweep; the executed `python3 scripts/check_p4_presentation.py --sc4 --sc2 --sc8` run).

**Item 5 — the committed suite green (SC-5).**
- **Deliverable:** the committed gdUnit suite runs green on the chain carrying items 1–4.
- **RED:** the at-risk state — the migration changed the HUD's file paths, node roles, and theme binding; the suite's P4WiredLoopProbe route and the project's scene loads are the surfaces a regression would find — the zero-failing-tests assertion decides the part's behavioral state.
- **GREEN:** none (verification item; a failure here routes to a diagnosis within the part, never a relief inside the suite).
- **Tier marks:** no authored test; instrument class = executed suite run (the documented runner, cycle time).
- **Instrument:** SC-5's instrument (`bash scripts/run-tests.sh`; zero failing tests in the fresh copied-back report).

## 4. Dependency order

Item 1 → item 2 → item 3 → item 4 → item 5. Item 1's commit is item 2's RED precondition (the scene must exist at its new path for the roles' greps to read it). Item 3 after item 2: the read-back probe observes the rendered-resolution state the role rows carry (a probe run before the roles land reads the wrong mechanism — the liveness discipline's point). Item 4 after item 1: the checker's update reads the live trees the migration established (the sweep's zero-rows expectation is only decidable on the migrated tree). Item 5 last: the suite's behavioral gate consumes the whole part's change surface. No cycles: no item's RED or GREEN depends on a later item.

## 5. Traceability

| Item | SC |
|---|---|
| Item 1 | SC-1 |
| Item 2 | SC-2 |
| Item 3 | SC-3 |
| Item 4 | SC-4 |
| Item 5 | SC-5 |

Every SC (SC-1..SC-5) is covered by exactly one item; no item lacks a trace.

## 6. Verification summary

No authored persisted tests exist (the part migrates existing surfaces; the committed suite is consumed, never changed — R-6's no-signaling/test-contract-changes clause). Verification: items 1, 2, 4 through fact checks (finds + greps + ext-id resolutions) and item 4's checker gate run; item 3 through the executed live probe (recorded dispatch evidence under the store record's `evidence/` root); item 5 through the executed suite run (cycle time). At PR-check time: the structural instruments (items 1, 2, 4) re-run over the branch state; the engine-session probe of item 3 re-runs at cycle time per the record's SC economics.
