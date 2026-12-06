# AGENTS.md — the `.agents/` studio layer

The game-studio agent layer's scaffolding. The layer's registration (the 11
working-tier roles and the top-level `studio-*` deny) lives in
[../opencode.jsonc](../opencode.jsonc); the root
[AGENTS.md](../AGENTS.md)'s Studio layer section carries the summary.

## The directories

| Path | What it is |
|---|---|
| `agents/` | the 39 carried role files — directors, leads, specialists; working-tier registrations link their read-at-need guidance from here |
| `skills/` | 37 `studio-` ID directories holding the studio cards; admitted per director by function-matched allowlists — never loaded outside the allowlisted roles |
| `rules/` | read-at-need rule files (ai-code, engine-code, test-standards, …); linked from the role files whose work needs them |
| `scripts/` | standalone-callable validators/loggers — see its own [AGENTS.md](scripts/AGENTS.md) for the invocation surface |
| `session-log/` | the loggers' read/write store (agent invocation + session archives) |
| `docs/` | agent-readable reference material — start from [INDEX.md](docs/INDEX.md) |

## Working here

- These files are repo content: updating them (including this file) is part
  of any work that touches the layer — AGENTS.md files are living guidance,
  never fenced off.
- Role/card edits keep the layer's own structure consistent: a role file's
  read-at-need links must resolve; a card's references must point at files
  that exist. A change to the layer's registration itself happens in
  `opencode.jsonc` (root-level), not here.
- The deck (`.opencode/`) is a separate read-only mount — this layer is not
  it, and nothing here modifies the deck.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
