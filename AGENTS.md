# AGENTS.md

## Agent floor

The agent instruction floor is the repo's `.opencode/` deck checkout — a
read-only mount in this repo: start from
[.opencode/AGENTS.md](.opencode/AGENTS.md) and read the floor it points to
before any work here. The deck owns floor-level function (hooks, skills, the
session-init/tooling surfaces under `.opencode/tools/`); it is never modified
from this repo's work.

## Studio layer

The game-studio agent layer is registered in
[opencode.jsonc](opencode.jsonc) — 11 working-tier roles (directors and
leads), and the top-level `studio-*` skill deny that keeps the studio cards
out of every non-director session.

- Role definitions: [.agents/agents/](.agents/agents/) — the 39 carried role
  files; the 11 registered working-tier files link their read-at-need
  specialist guidance.
- Studio skill cards: [.agents/skills/](.agents/skills/) — 37 `studio-`
  ID directories, admitted per director by function-matched allowlists.
- Rules: [.agents/rules/](.agents/rules/) — read-at-need; linked from the
  role files whose work needs them.
- Validators and loggers: [.agents/scripts/](.agents/scripts/) —
  standalone-callable.
- Session log store: [.agents/session-log/](.agents/session-log/) — the
  loggers' read/write store.
- Documentation set: [.agents/docs/INDEX.md](.agents/docs/INDEX.md).

## Build and check commands

Commands run from the repo root. The Godot project itself is not yet created
in this repo; its build/test commands will be pointed here when it is.

- `bash .agents/scripts/validate-assets.sh` — asset naming/format checks
- `bash .agents/scripts/validate-commit.sh` — staged-commit checks
- `bash .agents/scripts/validate-push.sh` — protected-branch push checks
- `bash .agents/scripts/detect-gaps.sh` — project-state gap scan
- `bash .agents/scripts/session-start.sh` / `session-stop.sh` — session
  context and end-of-session archive
- `bash .agents/scripts/log-agent.sh` — agent invocation audit trail
- `bash .agents/scripts/pre-compact.sh` — pre-compaction state snapshot
