# [PLAN] #24 — Godot 3.x→4.7+ conversion — migration roadmap document (P0)

## Goal

Deliver the conversion's design-of-record at `docs/migration/roadmap.md` per `.issues/24/spec.md` (R-1/R-2/R-3/R-4 → SC-1/SC-2/SC-3): the P0–P5 phase graph with seams and exit evidence, the modernization mandate, the maaacks template ownership map, the API trap table, the rolling workflow contract, the evergreen update contract, progress markers derived from the issue store, and the derived rows in root `ROADMAP.md` — verified by a committed instrument runner.

## Execution surface

- Repo: `mukunum-akisuwok-mayuk` (workspace root; no registered submodules). Branch: `feature/24-migration-roadmap-doc` off the verified trunk tip (`git-workflow-branch` card verifies freshness live before the branch exists).
- Files touched: `docs/migration/roadmap.md` (new), `scripts/check_migration_doc.py` (new — the SC instruments' committed runner), `ROADMAP.md` (derived-row addition only). Store artifacts stay on the `issues-data` branch, mounted at `.issues/` — read-only from the implementation side.
- Environment facts the instruments depend on: `python3` present (stdlib only, no third-party deps); the `.issues/` store mount readable at check time (session-local store worktree — the SC-2/SC-3 derivations are session-bound instruments keyed to this checkout, not CI machinery).
- **Implementation amendment (2026-12-02, blocker re-evaluation at Item 1's commit):** the repo's pre-commit hook blocks tracked files referencing numbered issue-store paths (`*\.issues/[0-9]*` — records renumber and dangle in fresh clones), so the runner's store access is **flag-parameterized**: `--issues <store-root>` (default `.issues` at repo root, no numbered literal) and `--ticket N` (default 24) — the derivation stays session-bound exactly as stated above, and no tracked byte carries a numbered store path. The doc's evidence-base pointer cites the research card **by name on the store branch**, not as a relative mount link (same fresh-clone ground). Item RED/GREEN criteria unchanged.

## Items

### Item 1 — the design half: `docs/migration/roadmap.md` + instrument runner (SC-1) — tier: regression; instrument class: structural

- **Deliverable**: the roadmap document carrying exactly the SC-1 section set — conversion target state; rolling workflow contract (roadmap → select point → spec against live code → pipeline gates → implement → re-select); the P0–P5 phase graph (each point: scope line, dependency seams, exit evidence; P0 marked by this ticket, P1–P5 pending until selected); modernization mandate (no deprecated 4.x surface enters the corpus; TileMap→TileMapLayer headliner; cites [BITROT] #23); template-adaptation ownership map (entry/autoloads/scene-flow/menus/music/settings/theme split; P2/P3 template-neutral; P1 registration probe; P4 wiring; P5 template-path exercise); trap table with the eight adjudicated compiles-but-differs row classes (center-vs-corner `map_to_local` semantics; collision-body identity `TileMap`/`TileMapLayer`; `extents`→`size` doubling; `angle_to_point` direction flip; `apply_impulse` argument-order swap; `MODE_CHARACTER` removal → freeze/`lock_rotation` decision; collision layer/mask relocation to `TileSet` physics layers; project-settings value/key traps — stretch `2d`→`canvas_items`, pixel-snap keys, fullscreen→mode, dropped keys); evergreen update contract (in-place revision at loop transitions; store-first progress half; points added/removed/split/merged under developer selection). Plus `scripts/check_migration_doc.py` — the committed runner implementing all three SC instruments (SC-1 assertion mode complete in this item; SC-2/SC-3 modes present, exercised by their items). Root-agnostic paths: repo root resolved relative to the script.
- **RED**: `scripts/check_migration_doc.py --sc1` exits nonzero — the doc is absent (file-not-found assertion).
- **GREEN**: write the document (design half only — progress markers are Item 2's deliverable) and the runner; re-run: exit 0.
- **Instrument**: the committed SC-1 mode — section/row-class presence assertions with a printed PASS/FAIL list; zero failing assertions.

### Item 2 — the progress half: store-derived markers (SC-2) — tier: regression; instrument class: structural

- **Deliverable**: the roadmap document's progress-marker table — one row per point: P0 `selected` (this ticket, #24), P1–P5 `not selected` — each marker carrying its derivation date and, for ticket-backed rows, the store number.
- **RED**: `scripts/check_migration_doc.py --sc2` exits nonzero — markers absent from the doc; the derivation diff reports the missing/mismatched rows against `.issues/*/issue.yaml`.
- **GREEN**: add the marker table to the doc; re-run: exit 0.
- **Instrument**: the committed SC-2 mode — parse doc markers, compare with store ticket states, print divergences; zero divergences.

### Item 3 — the derived rows: root `ROADMAP.md` (SC-3) — tier: regression; instrument class: structural

- **Deliverable**: `ROADMAP.md` Pending table gains the #24 row (work line + its dependency-table grounds, matching the store's own record) and the conversion staging line; nothing else in the file changes (its "store first" contract governs wording the same way #12's delivered form does).
- **RED**: `scripts/check_migration_doc.py --sc3` exits nonzero — no `#24` conversion row in `ROADMAP.md`.
- **GREEN**: add the row + the conversion's one-line staging entry in the doc's existing structure and wording conventions.
- **Instrument**: the committed SC-3 mode — grep the row, cross-check number/title fragments against `.issues/24/issue.yaml`; report match.

## Dependency order

Item 1 → Item 2 → Item 3. Item 2's markers are rows of Item 1's document (its RED runs the runner asserting against the existing doc); Item 3's row addition is independent in file terms but sequenced last so the derivation diff (Item 2) is green on the doc before the store-facing derived view is extended — each item's commit is the next item's RED precondition, and no item's RED or GREEN depends on a later item.

## Traceability

| Item | SC |
|---|---|
| Item 1 | SC-1 |
| Item 2 | SC-2 |
| Item 3 | SC-3 |

Every SC covered by exactly one item; every item traces to its SC — no orphans.

## Verification summary

- Tiers: regression for all three items (mark-on-creation); **no authored test files** — a documentation deliverable has no gdUnit surface (the #3 harness is a GDScript test framework, not applicable); the instruments are the committed fact-check runner itself. Scratch observation stays out of test files (`ephemeral`).
- Instrument class: structural fact checks (SC-2's and SC-3's derivations are session-bound store reads, run in this checkout — stated in the execution surface).
- Runs at cycle time: each item's RED (fails on current state) then GREEN re-run (exit 0), full printed assertion list captured as the item's evidence. Runs at PR-check time: all three modes re-run against the final committed tree; output summarized in the PR body's evidence section.
