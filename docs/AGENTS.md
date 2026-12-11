# AGENTS.md — the `docs/` tree

Agent guidance for working on anything under `docs/`. This file composes
with the root [AGENTS.md](../AGENTS.md) and the agent floor it points to;
it governs this tree's surfaces and adds nothing beyond them.

## What lives here

| Surface | What it is | How agents use it |
|---|---|---|
| `engine-reference/` | The curated Godot 4.8+ engine reference (#15): entrypoint `README.md`, plus `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, and `modules/` (8 subsystem notes) | Read the entrypoint README first; consult before suggesting or writing any engine API; edit per the working rules below |
| `godotengine-directory.md` | The engine provisioning contract: the vendored 4.8-stable binary, the `gdmcp` CLI, and the tri-point version rule | Read before any engine-version, provisioning, or tooling-path work |
| `migration/roadmap.md` | The 3.x→4.8+ conversion ladder's evergreen record (P1–P5 phase graph, its delivered points and residue) | Consult for porting history, phase sequencing, and the rolling workflow contract |

## Reference working rules (`engine-reference/`)

- Edits keep the reference's discipline: every topic doc states its
  engine-version target (4.8+) in its header block, carries a "Last
  verified" date, keeps `modules/*.md` under 150 lines, and cites the
  upstream source for anything an agent should re-verify — never strip a
  citation to fit a rewrite.
- After any reference edit, run the structural check:
  `python3 scripts/check_engine_reference.py` (entrypoint links, topic
  presence, version statements, prose-under-outs). Exit 0 or fix before
  committing.
- A version bump in the environment (`godotengine-directory.md`'s tri-point
  rule — delivered by the provisioning flow) sweeps every topic doc's
  version statement in the same flow. Between sweeps, staleness is the
  disclosed trade-off — state it, never claim currency.

## Boundaries

- Everything under `docs/` is prose documentation — not engine-owned. The
  gdmcp authoring mandate (root AGENTS.md) governs engine files under
  `mukunum-akisuwok-mayuk/`, never this tree.
- The reference's content is original curation citing upstream sources; the
  sibling checkouts it was reviewed against (e.g. `catacomb-paws`
  `docs/engine-reference/`) are read-only structure sources — never write
  targets.
- Changes land through the pipeline like any other repo work; PRs are
  merged by humans — no agent merge, ever.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
