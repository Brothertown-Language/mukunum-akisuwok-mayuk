# [SPEC] Working-tree tracking SOP — pull-and-redeploy files tracked at all times; engine-regen files tracked whenever they change

## 1. Intent and Executive Summary

**Problem Statement.** Tracked project files are left modified-but-uncommitted across agent sessions: engine sessions regenerate project content without the regenerating session dispositioning the change. The observed case (2026-12-08, this repo): `mukunum-akisuwok-mayuk/themes/game_theme.tres` and `mukunum-akisuwok-mayuk/fonts/CherokeeHandone-64-outlined.tres` carried regenerative modifications (theme sub-resource id renames; font glyph-cache rows) that sat in the working tree across at least two sessions, surfacing only as uncommitted residue at PR-composition time — at which point the deliverable's pull-and-redeploy surface was, per the developer's standing requirement, at risk of carrying untracked state. Uncommitted tracked files are untracked state: a clean clone of any committed tree does not reproduce them.

**Root Cause / Motivation.** The repo's agent guidance carries discipline for specific artifact classes (the Godot `.uid` sidecar mandate; the gdmcp authoring mandate) but no general rule binding the working tree: nothing states that every tracked file's every change is dispositioned in the session that observes it, and nothing enumerates the engine-regeneration class that mutates files as a side effect of engine sessions. The motivating case's root cause is that gap: a session that did not author a regeneration had no rule telling it to track the regenerated file's state.

**Approach Chosen.** The rule lands as SOP text in the two guidance surfaces the repo already carries, stated at two altitudes with no restatement between them: the root `AGENTS.md` (repo-general — the tracking rule, the disposition duality, the never-defer clause, and the commit-time review as the mechanical check) and the Godot project's `AGENTS.md` (the engine-regeneration class enumerated, tracked-when-changed). Each file keeps its section; neither restates the other's row set.

**Alternatives Considered & Why Discarded.**
- *Deck-level adoption only* — discarded: the `.opencode/` deck checkout is read-only in this repo by design; deck changes route through the deck's upstream governance (a separate work order). The repo's own AGENTS.md files are the living-guidance surfaces this repo carries today.
- *Extend the pre-commit hook (`.agents/scripts/validate-commit.sh`) with a working-tree check* — discarded for this change: the developer's directive marks the SOP in agent guidance; a hook change alters the enforcement surface (the `ci-boundary`/commit gate machinery) and was not asked for; the commit-time `git status` review is the standing mechanical check agents run now.
- *One combined section in the root file only* — discarded: the engine-regeneration class is project-specific content (font caches, theme sub-ids, sidecars, all under the project tree); the Godot project's own AGENTS.md is the surface whose folder's work the class governs, per the repo's AGENTS.md scoping rule (guidance lives per folder so it is in scope where the work happens).

**Key Design Decisions.** The rule is normative at session level rather than mechanical at hook level (the developer's request marked it SOP in agent files); the disposition duality is exactly two states (committed with the owning work, or reverted deliberately with the ground recorded) — "parked unstaged", "left for review", and "deferred to the developer" are dispositions the rule names out; the engine-regen class is enumerated in the project file rather than open-ended ("regenerating files that should be tracked"), so future agents can classify a file against a list, not a judgement without ground.

**User Intent / Original Prompt.** Dated 2026-12-08, this session, verbatim: "you are supposed to track *all* files needed for pull and redeploy at all times." / "mark the *all* files needing to tracked requirement as SOP. regenerating files that should be tracked must be tracked whenever they change." / "add SC/spec as needed and update the appropriate agent files."

## 2. Not Included

- The `.opencode/` deck — read-only in this repo; deck-level SOP adoption rides the deck's own upstream governance (a separate work order), and this spec's rule is repo-scoped until then.
- A pre-commit-hook or CI enforcement extension (`.agents/scripts/validate-commit.sh` check row, CI gate) — the SOP's commit-time `git status` review is the rule's mechanical check now; enforcement machinery was not requested and would change the gate surface.
- Backfilling the two motivating files' historical regen content as separate PRs — the #50 cycle's composition already carried that state tracked (the developer's requirement was applied to that cycle in place; this spec carries the rule forward, not the retroactive PR).
- The `.issues/` issues-data orphan tree — the developer's dated rule (2026-12-08): it is NOT tracked content; its records are carried by the store's own pushed `issues-data` branch, never by parent-tree pointer records. The parent's gitlink rows for it untrack (this change carries the untrack; the parent records no pointer for the mount).

## 3. Requirements

- R-1. The root `AGENTS.md` SHALL carry a working-tree tracking SOP section stating: all files needed for pull and redeploy are tracked at all times; every file change a session observes is dispositioned in that session — committed with its owning work, or reverted deliberately with the ground recorded; the disposition is never deferred to the developer and never parked as uncommitted residue; the commit-time `git status` review against the staged set is the rule's standing mechanical check.
- R-2. The Godot project's `AGENTS.md` SHALL state the engine-regeneration rule: regenerating files that should be tracked are tracked whenever they change — with the class enumerated (font glyph-cache rows regenerating inside `.tres` font resources; theme and scene sub-resource id renames; `.uid` and `.import` sidecar changes) — composing with the existing `.uid` sidecar mandate by reference, not by restatement.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The root `AGENTS.md` carries the working-tree tracking rule with the disposition duality and the never-defer clause as its operative rows | structural | grep of the file for the rule's rows: the tracked-at-all-times statement, the committed-or-reverted duality, the no-defer/no-park clause, and the commit-time `git status` review row — all present |
| SC-2 | The project `AGENTS.md` states the engine-regen class enumeration and the tracked-when-changed rule at the project altitude | structural | grep of the file for the enumerated class rows (font glyph caches, sub-resource id renames, `.uid`/`.import` sidecar changes) and the tracked-when-changed statement |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Issue mukunum-akisuwok-mayuk#50 (delivered in PR #57, pending merge) | The motivating observation's cycle: the churn case this SOP now regulates | satisfied (the worked example; this spec's work is independent of it) |
| `AGENTS.md` (root) — living-guidance surface | The file R-1 edits | satisfied |
| `mukunum-akisuwok-mayuk/AGENTS.md` — project guidance surface | The file R-2 edits; its existing Godot authoring-mandate rows are the compose-with surface | satisfied |

## 6. Traceability

| Requirement | SC |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| The observed dangling regen state and its disposition at PR time | session record | this session's transcript (2026-12-08): the two files' churn diffs; the #50 composition carrying the state tracked | read live 2026-12-08 |
| The developer's verbatim directives (the provenance anchor) | session record | section 1's User Intent field | quoted verbatim 2026-12-08 |
| The developer's `.issues` untrack rule (the mount is an issues-data orphan tree, not tracked content) | session record | the 2026-12-08 correction following PR #59's first composition | stated verbatim 2026-12-08; supersedes the pointer-capture precedent this spec's earlier draft cited |
| The repo's guidance surfaces (the two files the change edits) | code | `AGENTS.md` (root); `mukunum-akisuwok-mayuk/AGENTS.md` | read live 2026-12-08 (the root's sections; the project's authoring-mandate rows) |
| The engine-regen class's motivating artifacts | code | `mukunum-akisuwok-mayuk/themes/game_theme.tres`, `mukunum-akisuwok-mayuk/fonts/CherokeeHandone-64-outlined.tres` (their observed regen diffs: sub-id renames; `cache/0/50/` glyph rows) | read live 2026-12-08 |

## 8. Cost Frame

- SC-1 (root rule in place): acting costs one file read + grep sweep (seconds); skipping it leaves the repo-general rule unstated — each future session re-derives the discipline or repeats the motivating incident.
- SC-2 (project regen rule in place): acting costs one grep sweep (seconds); skipping it leaves the engine-regen class unenumerated — the exact ambiguity the motivating case exposed.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A regeneration belongs to another session's delivered work (the motivating case) | The observing session dispositions it: tracked with its own disposition commit, or reverted with the ground recorded — never parked | R-1's duality |
| A file is gitignored engine-managed cache (`.godot/`) | Outside the rule's object: ignored cache state is transient engine state, not source content | the class enumeration's boundary |
| The `.issues/` orphan-tree mount advances (store records land on `issues-data`) | Not a tracked-file disposition at all: the mount is not tracked content; the parent carries no pointer for it (the untrack landed with this change) | the developer's dated rule; the SOP's tracked-at-all-times object excludes it |
| A genuine content correction arrives inside a "regen-looking" churn file | Classified against the enumerated class and its owning work: tracked with that work, not filed away as churn | R-2's class rows are the classification input |

## 10. Completion gate

Every success criterion above passes before this deliverable is complete; partial implementation is not permitted.
