# AGENTS.md — the Godot game project (`mukunum-akisuwok-mayuk/`)

Agent guidance for the game project directory. Composes with the root
[AGENTS.md](../AGENTS.md); the root file's Godot sections (engine tooling,
gdmcp authoring mandate) govern here.

## What this is

The Godot 4.8+ game project — the port of the NumbersMaze's 3.x project onto
this repo's 4.8 baseline (port history and phase state:
[../docs/migration/roadmap.md](../docs/migration/roadmap.md)).
`project.godot`: `config_version=5`, features `("4.8")`, main scene
`scenes/menus/main_menu/main_menu.tscn`, autoload `MCPRuntimeProbe`
(the MCP runtime probe the harness expects).

## Authoring rules (absolute)

- **Engine files are gdmcp-only.** Creating or modifying `.gd`, `.tscn`,
  `.tres`, `.import`, and this project's other engine-owned files runs
  exclusively through `gdmcp` (`.tools/gdmcp/bin/gdmcp`) against the editor
  session the root AGENTS.md's mandate describes — never through any other
  route, never ad-hoc binary invocation.
- **`.uid` sidecars track.** Work that triggers uid generation or change
  commits the `.uid` payload in the same change — never untracked.
- **Engine-regenerated files track whenever they change.** The regenerating
  class — files that should be tracked but rewrite as engine sessions run —
  is enumerated: font glyph-cache rows regenerating inside `.tres` font
  resources, theme and scene sub-resource id renames on `.tres`/`.tscn`
  resaves, and tracked `.import` sidecar changes, as the generalization of
  the `.uid` sidecar mandate above. An engine session that observes any
  tracked file in a regenerated state dispositions it in that session —
  committed with its owning work, or reverted deliberately with the ground
  recorded (never parked, never deferred) — per the root
  [AGENTS.md](../AGENTS.md) working-tree tracking SOP.
- **Build/test through the root framework only.** The headless gdUnit4
  runner (`bash scripts/run-tests.sh` from the repo ROOT) is the test
  instrument; its reports land under `reports/report_N/`. Ad-hoc engine
  invocation in place of the documented runner is prohibited — a verified
  failure of the sanctioned runner routes to a report, never to a different
  toolchain.

## Flow shape (post-#43)

The template `main_menu` is the app's single menu system: its action set
(Play Game / Options / How to Play / About / Quit) drives the game-owned
subclass `scenes/menus/main_menu/main_menu_game_flow.gd`; the slot select,
Options, How-to-Play and About ride the framework (slot select via
`SceneLoader`, the rest as framework sub-menus); `Main.tscn`'s no-slot
fallback and the HUD's quit edge route back to the template menu; the menu
family lives at `scenes/menus/<role>/` with colocated scripts, riding the
`game_theme` variation vocabulary; the legacy menu wrappers (`StartMenu`,
deleted with its references, and the legacy Options flow) are retired from
every active flow path. Godot sessions default to Xvfb via the root
launcher.

## Layout orientation

| Path | What it is |
|---|---|
| `scenes/`, `scripts/`, `nodes/`, `player/`, `enemies/`, `levels/`, `ui/` | the converted game content, per-subsystem |
| `assets/`, `audio/`, `fonts/`, `graphics/`, `gamepad/`, `text/`, `themes/` | content resources the conversion carries |
| `addons/` | plugin content (`godot_mcp`, `gdUnit4`) delivered with the port |
| `test/` | gdUnit4 test content — the suite `scripts/run-tests.sh` runs |
| `reports/` | harness-managed run outputs (`report_N/` history; transient by the runner's lifecycle — see the root AGENTS.md runner row) |
| `tools/` | project-local tooling the port carried |

Before writing any engine API: consult
[../docs/engine-reference/](../docs/engine-reference/) (entrypoint README
first). Engine facts outside the reference get verified against the official
docs live — never written from memory.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
