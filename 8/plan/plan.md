# [PLAN] #8 — Godot 4.7-stable binary + gdmcp CLI provisioning

## Goal

Make a fresh clone reprovision its Godot dev environment: idempotent provisioning script (editor binary + gdmcp CLI), environment doc, opencode.jsonc godot-MCP exclusion preserved.

## Execution surface

- Repo: `mukunum-akisuwok-mayuk` (root; no submodules registered).
- Files: `scripts/provision-godot.sh` (new), `.gitignore` (extend — `.godotengine/`, `.tools/`), `docs/godotengine-directory.md` (new). Build framework: none declared (no gradle/make manifest at trunk) — verification runs the deliverables' own instruments (shell + binary version checks); nothing else builds here.
- Languages: bash (POSIX-ish, `#!/usr/bin/env bash`, `set -euo pipefail`).

## Verified facts stated once (input to items)

- Binary URL `https://github.com/godotengine/godot/releases/download/4.7-stable/Godot_v4.7-stable_linux.x86_64.zip` — live-verified HTTP 200 (2026-12-01).
- CLI URL `https://github.com/yurineko73/Godot-MCP-Native/releases/download/v1.0.8/gdmcp-1.0.8-x86_64-unknown-linux-gnu.zip` — live-verified HTTP 200 (2026-12-01; template from sibling `cli_release.json`).
- CLI zip carries upstream `install.sh` targeting `.tools/gdmcp/bin/gdmcp` — the repo-local path convention the sibling's AGENTS.md and `gdmcp --version` (returns `1.0.8`) both exercise; adopted here.
- Binary path contract: `.godotengine/Godot_v4.7-stable_linux.x86_64` (umbrella seam 1).
- opencode.jsonc godot-`mcp` grep already returns zero matches (2026-12-01, live).

## Dependency order

Items 1 → 2 → 3 → 4, executed strictly in sequence:
- Item 1 precedes Item 2 because both write `scripts/provision-godot.sh` — Item 1 commits the script's binary half, Item 2 extends that same committed file with the CLI section (its RED re-runs, still failing, against the committed state).
- Items 1–2 precede Item 3 because the doc (Item 3) cross-checks its stated path/URL strings against the constants Items 1–2 established — writing the doc first would rest on unimplemented claims.
- Item 4 is independent (verification-only) but runs last at suite-green, when the branch's final committed tree is subject.

## Items

Items cover SCs 1, 3, 4, 5 directly and SC-2 jointly (SC-2 spans both provisioned artifacts, so Items 1 and 2 each carry its half — the traceability table states this):

### Item 1 — vendored editor binary (SC-1, SC-2 binary half) — tier: regression (script + behavioral checks are the area's tests); instrument class: runtime behavioral

- Deliverable: `scripts/provision-godot.sh` (binary half) + `.gitignore` entries.
- RED: `.godotengine/Godot_v4.7-stable_linux.x86_64 --version` — fails (file absent).
- GREEN: script section downloads the zip (temp dir), extracts `Godot_v4.7-stable_linux.x86_64`, atomic move into `.godotengine/`, `chmod +x`. Idempotence: same-version binary present → sha256-equal → short-circuit, no change; absent/mismatched → restore. Download failure exits nonzero naming URL + manual step, leaving nothing half-extracted.
- Instrument: run script → binary `--version` output matches `4.7-stable`; capture sha256 → re-run script → sha256 identical; delete binary → re-run → version check passes again.

### Item 2 — gdmcp CLI (SC-3 second half of SC-2) — tier: regression; instrument class: runtime behavioral + fact-check

- Deliverable: script's CLI section (same idempotence rule) → `.tools/gdmcp/bin/gdmcp`, executable.
- RED: `.tools/gdmcp/bin/gdmcp --version` — fails (absent).
- GREEN: script section downloads the pinned zip (temp dir), extracts, atomic move to `.tools/gdmcp/bin/gdmcp`, `chmod +x`; same present-equal short-circuit.
- Instrument: `gdmcp --version` matches `1.0.8`; same sha256/delete/re-run cycle as Item 1.

### Item 3 — environment doc (SC-4) — tier: regression; instrument class: fact-check (no test authored)

- Deliverable: `docs/godotengine-directory.md` — sibling's doc adapted: vendored binary section (pinning rule filename ↔ `config/features` ("4.7") ↔ doc; update procedure download new → replace → update referencing scripts → compatibility retest), gdmcp section (gdmcp-primary rule — developer ruling 2026-11-30; CLI repo-local path `.tools/gdmcp/bin/gdmcp`; version pin 1.0.8), gdmcp-install-fallback (upstream CLI Tools tab manual download), and the binary's no-network/manual-step error path. Header names #9's future plugin-security section as the doc's expected later appendix (placeholder prose only — no plugin content).
- RED: doc absent — `docs/godotengine-directory.md` does not exist (structural check fails).
- GREEN: write the doc; gitignore `.godotengine/` and `.tools/` documented in the doc's Gitignore Status (sibling pattern).
- Instrument: read the doc; verify the four SC-4 items present; cross-check stated path/url strings match Items 1–2's constants.

### Item 4 — opencode.jsonc exclusion (SC-5) — verification-only

- SC-5 is a preservation invariant already satisfied (grep zero matches, 2026-12-01). No GREEN; no test authored (an assertion over repo config the repo already satisfies is the environment-reread offender class). Instrument runs at suite-green: grep `godot` keys inside any `mcp` block in opencode.jsonc — zero matches required.

## Traceability

| Item | SC | Requirement |
|---|---|---|
| 1 | SC-1, SC-2 | R-1 |
| 2 | SC-3, SC-2 | R-2 |
| 3 | SC-4 | R-3 |
| 4 | SC-5 | R-4 |

## Verification summary

Per item instruments + suite-green: Items 1–2's full idempotence cycle (sha256 equal-after-rerun; delete → rerun → version match per artifact), Item 3 doc read, Item 4 grep. Smoke tier: the provisioning script's own successful run after a fresh-copy checkout of the branch. No pr-validation tests authored: each SC's instrument is a direct runtime check this PR's review can rerun; a test file wrapping them adds no evidence.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
