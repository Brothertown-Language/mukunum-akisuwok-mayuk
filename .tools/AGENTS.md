# AGENTS.md — `.tools/` (vendored tooling homes)

Vendored, non-build tooling lives here. This directory is not a build
framework — nothing here replaces the repo's documented build/test paths
(root AGENTS.md's Engine tooling + the runner `scripts/run-tests.sh`).

## The homes

| Path | What it is | Sanctioned use |
|---|---|---|
| `gdmcp/bin/gdmcp` | the `gdmcp` CLI — the agent's primary interaction path with the Godot project | invoke from the repo root (PATH-prefixed), against the editor session `./launch.sh` starts; see [../docs/godotengine-directory.md](../docs/godotengine-directory.md) for the full contract |
| `node/` | bundled Node.js toolchain for tooling that needs it | per-tool invocation behind its documented entry; not a build toolchain |

## Boundaries (unchanged by anything here)

- Alternative distributions, sibling wrappers, and ad-hoc binary invocations
  of build tooling are prohibited — for any reason; a verified failure of
  the sanctioned workflow routes to a report, never to a different
  toolchain.
- These are vendored artifacts: never edited, never re-versioned in place —
  provisioning flows (e.g. `scripts/provision-godot.sh`) own their
  installation.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
