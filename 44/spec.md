# [SPEC] Level floor render parity — the Backdrop's cross-generation stretch-mode mapping (3.x TILE → 4.x TILE)

**Problem Statement.** The port's in-game level floor renders one 128×128 floor tile at the level origin with the remainder transparent (the clear-color black shows through), while the 3.x source renders the floor texture tiled across the full 15×8 map area. Live side-by-side captures at the same level state (level 1, fresh slot, same session composition) diverge massively: mean-abs-gray ≈ 151 with ≈ 78% of pixels differing >32 between the two renderers' frames.

**Root Cause / Motivation.** The 3.x→4.x conversion carried the Backdrop's `stretch_mode = 2` verbatim, but the enum index changed generation: 3.x `TextureRect.StretchMode` index 2 = `TILE` (the intended tiled floor), while 4.7's index 2 = `KEEP` (texture drawn once at its native size, top-left). Live-probed on the vendored 4.7 engine this session (`SCALE=0, TILE=1, KEEP=2`). The compiles-but-renders-differently class this conversion's trap table exists for — the converted value is type-legal, loads, and renders, with a different visual meaning. Discovered 2026-12-07 by the appearance/scaling parity verification (developer directive: "verify the scaling and appearance are the same for the graphics between the two implementations", then "file additional specs and remediate as needed").

**Approach Chosen.** Remap the value to the 4.x semantics that restore the 3.x visual contract: `LevelMap.tscn`'s Backdrop `stretch_mode = 1` (`STRETCH_TILE` — the 4.x tile-all form). One scene property; no other surface.

**Alternatives Considered & Why Discarded.**
- *Leave the floor as converted and note it as accepted visual drift* — discarded: it contradicts the conversion's own parity bar ("Gameplay parity with the 3.x source everywhere except where a documented conversion changes it") and the developer's appearance-parity verification; the floor is every level's dominant visual surface.
- *Re-implement the floor as a draw/tiled Sprite in code* — discarded: a bigger surface for the same mapping — the converted scene's property, corrected to the 4.x semantic, is the minimal change.

**Key Design Decisions.** 1. **The fix rides the converted scene property, corrected to the 4.x enum** (no new code, no node restructure — the divergence is a value-mapping defect). 2. **The parity instrument is a rendered-frames comparison against the 3.x render**, captured by the vendored 3.6.2 analysis fixture (gitignored, `.tools/godot-3x/`, provisioned this session per the developer's directive) at the parallel level state.

**User Intent / Original Prompt.**
- 2026-12-07 (chat): "verify the scaling and appearance are the same for the graphics between the two implementations" — the parity verification that discovered the defect.
- 2026-12-07 (chat): "can't you provision and run 3.x there?" — the directive to provision and run the 3.x engine as the comparison's source side.
- 2026-12-07 (chat): "file additional specs and remediate as needed" — the filing and remediation directive for the found defects.

## Not Included

- Broader pixel-perfect renderer-delta chasing beyond the floor-render divergence (anti-aliasing/JPEG/letterbox deltas ride the instrument's recorded tolerances — the renderer generations differ legitimately): no criterion drives them.
- The 4.7-session letterbox metric (the window's 1854×1043 content region under bare Xvfb): session environment, not a project setting; the instrument normalizes sizes before comparing.
- The template-menu / slot-select surface looks (divergent by #43's design — the developer's takeover directive): the source-side menu visuals were explicitly superseded by R-10's delivered-theme contract in #43.
- Changes to the 3.x source sibling (read-only inputs; its rendered frames are fixture evidence).

## Requirements

- **R-1.** `LevelMap.tscn`'s Backdrop SHALL carry `stretch_mode = 1` (the 4.7 `STRETCH_TILE` form), restoring the 3.x `TILE` visual contract for the level floor. (Trace: the root-cause probe — 3.x index 2 = TILE vs 4.7 index 2 = KEEP, `TextureRect.STRETCH_*` probed live 2026-12-07.)
- **R-2.** The port's rendered level, at a fresh empty-slot level-1 session, SHALL pixel-match the 3.x render at the same level state within the recorded coarse-structure tolerance (the 32×18 normalized grid mean-abs difference ≤ 40, with the full-scale mean-abs difference recorded alongside; both frames captured per parallel compositions and normalized to the design space). (Trace: the developer's parity check, "as needed" remediation; the divergence's own measured values — ≈151/≈150 grid pre-fix — set the bound.)

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The port's level-1 render matches the 3.x render at the same level state within the recorded tolerance (grid mean-abs ≤ 40; full-scale value recorded) | behavioral | the parallel-state captures (3.x via the vendored 3.6.2 fixture at `res://`-path load; the port via `get_runtime_screenshot` on a fresh empty-slot level-1 session) normalized to 1920×1080 and diffed in the recorded normalized grid; outputs recorded under the ticket's evidence root |
| SC-2 | `levels/LevelMap.tscn`'s Backdrop carries `stretch_mode = 1` | structural | grep of the scene file, exit 0 with the asserted line |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #27 (P2, delivered) | The rebuilt TileSet + TileMapLayer carry the maze cells; the floor defect is the Backdrop layer the tile work never instrumented pixel-wise | satisfied |
| #43 (open) | Its appearance-parity verification discovered this defect; this spec supplements its SC set's coverage (menus) with the level-render surface | satisfied |
| Vendored 3.6.2 fixture (`.tools/godot-3x/`) | The 3.x render source for SC-1's instrument; gitignored, provisioned 2026-12-07 per the developer's directive; zero-write use verified against the sibling | satisfied |
| #31 (gdmcp mandate) | The `.tscn` edit runs through the `gdmcp` scene tools against the live editor | satisfied |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-2 |
| R-2 | SC-1 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| 3.x Backdrop render contract (`stretch_mode=2` = TILE) | code | `/home/muksihs/git/NumbersMaze.godot/levels/LevelMap.tscn` (Backdrop node) | read 2026-12-07 |
| 4.7 enum truth (`SCALE=0, TILE=1, KEEP=2`) | engine probe | vendored 4.7 editor (`ClassDB` read via the editor script surface) | executed 2026-12-07 |
| The floor-render divergence (measured values) | executed evidence | `.issues/44/evidence/render-parity.md` (this ticket's instrument run: pre-fix vs post-fix diff metrics, both frames recorded) | executed 2026-12-07 |
| Floor assets (identical bytes both trees) | asset hash | `graphics/floor-tiles/*` (`md5sum` pairs) | executed 2026-12-07 |

## Cost Frame

- **SC-1:** the parallel captures + diff cost minutes (the 3.x fixture boots headless-class on Xvfb; the port side rides the live editor's MCP); skipping it costs shipping a level-render surface whose dominant pixels differ from the source — the exact class this defect is.
- **SC-2:** one grep; skipping it costs the structurally-correct form being unverifiable beyond one render.

## Edge Cases

- **Condition**: levels beyond 1 use different floor textures (`floor` + `level % 5`). **Expected behavior**: the tiled contract holds for every floor texture — the same `stretch_mode` covers them (one property). **Resolution**: SC-1's level-1 state carries the mapping; the property is per-scene shared.

## Completion gate

Every success criterion passes before this deliverable is complete — an all-or-nothing bar; partial implementation is not permitted.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
