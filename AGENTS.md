# AGENTS.md — the issue store (`.issues/`)

This tree is the local issue store — a linked worktree of this repository's
`issues-data` branch. Ticket records live as `{N}/` folders; the remote
tracker (GitHub) carries the structured summary body, while this store is
local-authoritative for full content.

## Record anatomy

| Path | What it is |
|---|---|
| `{N}/issue.yaml` | ticket metadata — title, status, labels, remote tracking URL |
| `{N}/spec.md` | the governing spec (the record's full content) |
| `{N}/plan/` | the implementation plan (+ its validation rounds in `../{N}/audit/`) |
| `{N}/evidence/` | executed instrument outputs and recorded read evidence |
| `{N}/audit/validation.yaml` | the validation loop record (spec/plan/implementation rounds) |
| `{N}/comments.yaml`, `{N}/links.yaml` | ticket comments and issue relationships, where present |
| `research-cards/` | durable research findings (topic-dated YAML; findings carry sources) |

## Operating rules

- Every operation runs through `.opencode/tools/local-issues` — qualified
  `repo#N` names on every numbered command; bare numbers are rejected.
  Session start: `init` then `sync`; mutations (`create`, `update`,
  `comment`, `close`, `link`, …) auto-commit and auto-push this branch.
- Remote tracker operations (issue bodies, labels, PRs) go through the
  platform CLI (`gh`), never hand-rolled API code; the remote-assigned
  number is each record's identity anchor — never renumber by hand.
- Never delete or rewrite store content outside the tool; validation-finding
  repairs (invalid YAML, schema violations) are agent-owned store
  maintenance done on discovery, preserving content byte-exactly except the
  defect.
- This AGENTS.md is store content like the records: updating it is part of
  any work changing the store's shape — committed through the tooling
  (`sync-file`), never left untracked.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
