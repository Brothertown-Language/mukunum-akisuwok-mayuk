# AGENTS.md — `.godotengine/` (vendored engine binary home)

This directory holds the vendored Godot 4.7-stable binary
(`Godot_v4.7-stable_linux.x86_64`). Nothing here is hand-configured.

- **Provisioning is idempotent and scripted**: `bash
  scripts/provision-godot.sh` (repo root) installs/repairs this home — a
  fresh clone runs it before any engine work.
- **The version is a tri-point pin** — binary filename, `project.godot`
  features, and this home agree; the contract lives in
  [../docs/godotengine-directory.md](../docs/godotengine-directory.md).
- **Interaction path**: `gdmcp` (`.tools/gdmcp/bin/gdmcp`) against the
  editor `./launch.sh` starts — never ad-hoc invocation of the binary, and
  never in place of the committed runner (`scripts/run-tests.sh`).

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
