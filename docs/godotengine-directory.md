# Vendored Godot environment — `.godotengine/` (editor binary) and `.tools/gdmcp/` (CLI)

Provisioned by [`scripts/provision-godot.sh`](../scripts/provision-godot.sh) — idempotent: run it any time; with a same-version, healthy artifact present it changes nothing; with one absent or mismatched it restores it. Both artifact directories are gitignored — fresh clones provision with one command.

## Vendored editor binary

| File | Size (approx) | Description |
|------|---------------|-------------|
| `.godotengine/Godot_v4.8-stable_linux.x86_64` | ~140 MB | Linux editor binary executable |

Download source (pinned): `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip` — verified live 2026-12-11 (the #71 upgrade's executed run downloaded the asset, sha256 `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893` recompute-verified from the full download, 2026-12-10, per the research card).

### Version pinning

The project is pinned to **Godot 4.8-stable**, a tri-point rule — any one surface drifting is visible against the other two:

1. Binary filename encodes the version: `Godot_v4.8-stable_*`
2. The engine project's `project.godot` declares target features: `config/features = ["4.8"]`
3. This doc (update this file when the pin moves)

The provisioning script refuses anything that does not report 4.8-stable (`--version` must start `4.8.stable`).

### Updating the binary

1. Download the new binary from [godotengine.org/download](https://godotengine.org/download)
2. Update the pinned version in `scripts/provision-godot.sh` (`GODOT_VER`, filename, URL) and this doc's tables
3. Update any scripts that reference the binary path if the filename changes
4. Compatibility retest — run the launcher (#9) and the test harness (#3) against the new version; some APIs may change between versions (the 4.7→4.8 bump's retest evidence: the #71 record's baseline 4.7 suite run and the 4.8 import/boot/suite runs)

### Failure path

A failed download exits nonzero, names the URL and the manual step (download the zip manually, extract `Godot_v4.8-stable_linux.x86_64`, place it at `.godotengine/Godot_v4.8-stable_linux.x86_64`, `chmod +x`), and never leaves a half-extracted artifact (temp-dir extract + atomic rename into place).

## gdmcp CLI (Godot MCP Native companion)

| File | Size (approx) | Description |
|------|---------------|-------------|
| `.tools/gdmcp/bin/gdmcp` | ~3 MB | CLI binary, pinned **v1.0.8** (matches the `godot_mcp` plugin version #9 vendors) |

Download source (pinned): `https://github.com/yurineko73/Godot-MCP-Native/releases/download/v1.0.8/gdmcp-1.0.8-x86_64-unknown-linux-gnu.zip` — verified live 2026-12-01 (HTTP 200). Invoke as `.tools/gdmcp/bin/gdmcp` (absolute or PATH-prefixed), never via system PATH. `gdmcp --version` reports `gdmcp 1.0.8`.

### gdmcp-primary rule

The `gdmcp` CLI is the agent's **primary interaction path** with the Godot project (developer ruling, 2026-11-30). The opencode.jsonc carries **no godot `mcp` entry** of any type — the in-editor `godot_mcp` plugin serves this CLI; the remote-URL MCP transport raced the engine's start/stop lifecycle and was ruled out.

### Fallback

If the pinned CLI release is unreachable, download manually from the upstream "CLI Tools" tab on the Godot-MCP-Native releases page and place the binary at `.tools/gdmcp/bin/gdmcp`, `chmod +x` — this fallback is the provisioning script's own documented error path.

## Why vendored?

- **Reproducibility**: same editor/CLI versions across all machines and CI environments
- **Offline work**: no per-clone download after the first provisioning
- **Stability**: pinned stable releases, never rolling builds

## Gitignore status

`.godotengine/` and `.tools/` are gitignored (repo `.gitignore`): the binary is too large for version control, and both artifacts are re-downloadable through the pinned channels — deleting either and re-running the provision script restores it (verified by #8's SC-2 instrument).

## Engine-instance lifecycle (cleanup SOP)

An editor instance is a **session resource, never an idle fixture**: when a session's engine work
completes — or a stretch of work no longer needs the live editor/MCP service — **stop the editor
instance** (the launcher's editor pid, or `gdmcp tool-call stop_project '{"allow_window": true}'`
plus the editor process itself). Rule of thumb, added from #43/#44's session (2026-12-07): at
every completion report, either hand the still-needed editor to the next work step explicitly or
stop it — no idle editor (or its `xvfb-run`/`Xvfb` wrapper) survives a report. Runtime game
sessions stop at each verification cycle's end (the verify/validation reviewers' drives end with
`stop_project`). Provenance for why it matters: unclaimed editor instances keep the MCP service
and a Vulkan surface alive, hold stale in-editor buffers, and leak ObjectDB resources at teardown
(the leak warnings any unclean stop witnesses).

## Developer-review app run SOP (2026-12-09, witnessed false starts)

A developer-facing game run never spawns the app through `launch.sh`'s client
machinery and never unfences the OpenCode session guard (`OPENCODE_SESSION_ID`
/ `OPENCODE=1`) — the launcher's client is the OpenCode chat client, and
OpenCode never starts inside an OpenCode session. The game app runs through
the gdmcp route, as the editor's own play session:

1. **The editor on the developer's display** — `LAUNCH_DISPLAY=live
   ./launch.sh`. An agent-run invocation is correctly fence-suppressed on the
   client spawn (the fence never suppresses the editor); the "Godot MCP
   service reachable" line means the editor is up, and the launcher process
   stays up serving it.
2. **The app through gdmcp** —
   `.tools/gdmcp/bin/gdmcp tool-call run_project --args-json '{"allow_window": true, "scene_path": "res://scenes/menus/main_menu/main_menu.tscn"}'`.
   - `allow_window: true` is required — the plugin's window gate (Vibe Coding
     mode) blocks the play window without it.
   - `scene_path` is stated explicitly, never omitted: the omitted-scene run
     plays the editor's currently open scene, not the project main scene
     (witnessed 2026-12-09: an omitted-scene run booted
     `res://scenes/menus/menu_shell/menu_shell.tscn`).
3. **Stop at the review's end** — `gdmcp tool-call stop_project --args-json
   '{"allow_window": true}'`, then the editor per the lifecycle SOP above.

## godot_mcp plugin security configuration

The vendored `godot_mcp` plugin (Godot MCP Native v1.0.8, #9) carries these `[mcp]` settings in [`mukunum-akisuwok-mayuk/addons/godot_mcp/plugin.cfg`](../mukunum-akisuwok-mayuk/addons/godot_mcp/plugin.cfg), shipped upstream in that release:

| Key | Value | Rationale |
|---|---|---|
| `auto_start` | `true` | The MCP server must come up with the editor session, so the `gdmcp` CLI (the agent's primary interaction path) can connect without a manual enable step each launch cycle — the launcher (#9's `launch.sh`) starts the editor unattended, under an Xvfb virtual display by default (#43 R-13; the 4K default 3840x2160; the SOP display-check discipline verifies at 4K, 1080p, and 720p via `XVFB_RES` (1080p = the design baseline — the 3.x game was developed against 1080p); `LAUNCH_DISPLAY=live` opts out). |
| `security_level` | `1` | Single-user desktop: the engine is driven locally by the project's one agent session over loopback (`http://127.0.0.1:9080`), never exposed to a shared network. A stricter level would block the local CLI transport; an auth-token setup (upstream's shared-environment recommendation) is unnecessary on a single-occupant host and deliberately not configured. |
| `rate_limit` | `100` | Upstream default; comfortable headroom above the CLI's request cadence for scene/tool operations, with no denial-of-service exposure on a loopback-only transport. |

Deliberate changes to any of these (for example raising `security_level` for a shared host) are recorded in this section when made.

## Future appendix

#9 (engine launcher + `godot_mcp` plugin integration) appends this doc's plugin-security section (`auto_start`, `security_level`, `rate_limit` with rationale) — the doc is #8's deliverable; the plugin section is #9's (appended 2026-12-02).

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
