<!-- SPDX-FileCopyrightText: 2026 Michael Conrad -->
<!-- SPDX-License-Identifier: MIT -->
<!-- Provenance: AI-authored, plan for issue mukunum-akisuwok-mayuk#58; derives from .issues/58/spec.md (validation round 2, PASS) -->

# Plan — mukunum-akisuwok-mayuk#58: the working-tree tracking SOP

## 1. Goal

This plan implements issue mukunum-akisuwok-mayuk#58's spec: the working-tree
tracking rule lands as SOP text in the two guidance surfaces it names — the
root `AGENTS.md` (repo-general: tracked at all times, the disposition duality,
the never-defer clause, the commit-time `git status` review) and the Godot
project's `AGENTS.md` (the enumerated engine-regeneration class and the
tracked-when-changed rule at the project altitude). It implements R-1..R-2 and
closes SC-1..SC-2; the spec's Out-of-scope set (the deck, hook/CI enforcement,
backfill PRs, store pointer handling) is out of this plan.

## 2. Execution surface

- Repo `Brothertown-Language/mukunum-akisuwok-mayuk` (root). Branch:
  `feature/working-tree-tracking-sop` from the verified trunk tip `4c5442b`.
- The two edit targets (`AGENTS.md`, `mukunum-akisuwok-mayuk/AGENTS.md`) are
  tracked regular files of this repo, edited through the normal edit tools
  (markdown guidance, not engine files — the gdmcp authoring mandate does not
  bind markdown).
- No build/test surface changes: the deliverable is guidance text; the cycle's
  verification is the SC greps plus the working-tree review the SOP itself
  mandates (no engine run, no suite run — the store-recorded #50 suite output
  stands as the branch family's suite evidence; this branch carries no code).

## 3. Items — one item per success criterion

Items are daisy-chained: item N's committed state is item N+1's RED
precondition. Each item is one concern, independently verifiable, committable,
and revertable.

### Item 1 — the repo-general tracking rule (SC-1)

- **Deliverable:** the root `AGENTS.md` carries a working-tree tracking SOP
  section with the four operative rows the spec's R-1 states — the
  tracked-at-all-times statement (every file needed for pull and redeploy is
  tracked at all times), the disposition duality (every file change a session
  observes is dispositioned in that session: committed with its owning work,
  or reverted deliberately with the ground recorded), the never-defer/no-park
  clause (the disposition is never deferred to the developer and never parked
  as uncommitted residue), and the commit-time `git status` review against the
  staged set as the rule's standing mechanical check.
- **RED:** grep of `AGENTS.md` for the rule's row set returns no rows (the
  round-2 spec validation verified the negation live on this checkout).
- **GREEN:** the section is written with the four rows, one operative
  statement per row.
- **Tier marks:** no authored test — instrument class: fact checks.
- **Instrument:** SC-1 — grep of the file for all four rows (the check
  demands every row present; a partial set fails).

### Item 2 — the engine-regen rule at the project altitude (SC-2)

- **Deliverable:** the project `AGENTS.md` states the engine-regeneration
  rule with the class enumerated — font glyph-cache rows regenerating inside
  `.tres` font resources; theme and scene sub-resource id renames; `.uid` and
  `.import` sidecar changes — and the tracked-when-changed statement as its
  operative row, composing with the file's existing `.uid` sidecar mandate
  row by reference (the mandate stays; the rule names the regen class it
  generalizes).
- **RED:** grep of `mukunum-akisuwok-mayuk/AGENTS.md` for the class rows and
  the tracked-when-changed statement returns no rows.
- **GREEN:** the rule lands after the file's authoring-rules rows (the
  compose-with surface), naming the generalization and the existing mandate.
- **Tier marks:** no authored test — instrument class: fact checks.
- **Instrument:** SC-2 — grep of the file for the enumerated class rows and
  the tracked-when-changed statement (all present).

## 4. Dependency order

Item 1 precedes item 2 only by commit order (the repo-altitude rule first,
the project rule second — the spec's dependency row treats both surfaces as
ready and independent); neither item's RED or GREEN reads the other's state.

| # | Item | Reason it precedes its dependents |
|---|---|---|
| 1 | Repo-general rule (SC-1) | The repo-wide rule is the read order's first surface; the PR review reads root-first. |
| 2 | Project regen rule (SC-2) | Lands with the root rule committed; its compose-by-reference rows resolve against the file's standing mandates. |

No cycles.

## 5. Traceability

| Item | SC |
|---|---|
| 1 | SC-1 |
| 2 | SC-2 |

## 6. Verification summary

- **Fact checks** (grep at the moment of the item): items 1 and 2; the
  working-tree review (`git status` showing only intended staging at commit
  time) is the plan's session-level check per the rule the SOP states.
- **Recorded dispatch evidence:** none (no engine run, no suite run — the
  deliverable is guidance text).
- **Authored tests:** none; the instruments are fact-check greps.
- **Cycle-time runs:** the two items run in order on the feature branch.
- **PR-check time:** the PR review re-states both greps and reads the
  sections.

## 7. Status boundary

No STATUS fields, completion markers, or progress indicators live in this
body; pipeline state lives with the pipeline, and measured loop history
appends to `.issues/58/audit/validation.yaml` per the canonical rule.
