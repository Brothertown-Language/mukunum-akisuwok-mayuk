# Plan — #34: untrack test-run reports (ephemeral run data out of the main repo)

## 1. Goal

Untrack the gdUnit4 run-output directory `mukunum-akisuwok-mayuk/reports/` in this repository and cover it with a corpus-wide `.gitignore` exclusion, in one migration commit that preserves history — implementing the validated spec stored at `.issues/34/spec.md` (mukunum-akisuwok-mayuk#34). Artifact surfaces touched: `.gitignore` and the git tracking state under `mukunum-akisuwok-mayuk/reports/`. No runner code, suite content, or CI is changed.

## 2. Execution surface

Repository: `mukunum-akisuwok-mayuk` (this workspace, `project_root`). Branch: `feature/34-reports-untrack`, cut from the verified trunk tip `3d3e975a0b15a8823e239e1baac837a27f29f05e` (== `origin/main` at branch creation, 2026-12-04). Environment facts: no registered submodules; the pinned receipt commits `b60f6a8ced18335d1fe0b0acb00956b356c4f3c1` and `8a1d03a3728a5922a59f5bcd61de9f1dc722de5d` exist and are ancestors of the branch tip (verified live: both resolve via `git cat-file -e` and pass `git merge-base --is-ancestor` against the branch tip). The Godot 4.7 vendored binary is provisioned (verified present on this workspace) for SC-3's behavioral instrument.

## 3. Items — one item per success criterion

### Item 1 (SC-1, SC-4)

- **Deliverable:** a corpus-wide exclusion rule for the directory `mukunum-akisuwok-mayuk/reports/` appended to the repository's `.gitignore`, keeping every existing rule otherwise intact.
- **RED:** `git check-ignore -v mukunum-akisuwok-mayuk/reports/` exits 1 and prints nothing against the current tree — the path is not ignored. (`git cat-file -e` + `git merge-base --is-ancestor` SC-4 preconditions verified at plan time; re-verified at item time.)
- **GREEN:** append a directory rule matching `mukunum-akisuwok-mayuk/reports/` to `.gitignore`; commit on the feature branch.
- **Tier marks:** no authored test — the instruments are fact checks (SC-1 `git check-ignore -v` exit-0 naming the rule; SC-4 `git cat-file -e` on both pinned SHAs exit 0 and `git merge-base --is-ancestor <pin> HEAD` exit 0 for both pins).
- **Instrument:** run the four SC-1/SC-4 checks above on the committed tree.

### Item 2 (SC-2, SC-4)

- **Deliverable:** the migration commit — `git rm -r --cached mukunum-akisuwok-mayuk/reports/` untracks all currently tracked content (213 files at plan time) in a single commit; history untouched (no rewrite, filter, or amend of prior commits).
- **RED:** `git ls-files mukunum-akisuwok-mayuk/reports/ | wc -l` returns 213 against the current tree — nonzero tracked files, violating R-2.
- **GREEN:** untrack the path in one commit (working-tree files remain on disk; only the index entries are removed). Depends on Item 1: the `.gitignore` rule must be in force first, so the freshly untracked files are ignored (not re-surfaced as untracked-then-trackable) the moment the index entries are dropped.
- **Tier marks:** no authored test — the instruments are fact checks (SC-2 `git ls-files mukunum-akisuwok-mayuk/reports/ | wc -l` returning 0; SC-4 re-run as the post-migration history check).
- **Instrument:** run the SC-2 count check and both SC-4 ancestry checks on the migration commit.

### Item 3 (SC-3)

- **Deliverable:** recorded behavioral evidence that a real runner run produces report output under the ignored path and contributes nothing to git status.
- **RED:** at present, any runner run churns tracked content under `mukunum-akisuwok-mayuk/reports/` (status shows modifications/deletions) — after Items 1–2, the same run must leave the reports path silent in status. This item verifies the migrated end state; it authors no change.
- **GREEN:** none — verification-only item running `bash scripts/run-tests.sh` through the repo's committed runner (provisioned binary precondition per the spec's dependency table), then asserting (a) a numbered report run directory exists under `mukunum-akisuwok-mayuk/reports/`, and (b) `git status --porcelain -- mukunum-akisuwok-mayuk/reports/` outputs nothing.
- **Tier marks:** no authored test — the instrument is a recorded dispatch/run observation scoped to the reports path (the run's exit code and suite outcome are not criteria here, per the spec's SC-3 scoping note; sibling defect #36's out-of-path resave behavior may surface in status and is out of this item's scope).
- **Instrument:** existence check on the produced `mukunum-akisuwok-mayuk/reports/report_N/` directory + empty `git status --porcelain -- mukunum-akisuwok-mayuk/reports/` for the run.

## 4. Dependency order

Item 1 → Item 2 → Item 3. Item 2's GREEN depends on Item 1's rule being in force first: untracking while the path is unignored would surface the untracked files as trackable content; with the rule committed first, the untracked files are ignored immediately. Item 3 is an end-state behavioral check and requires both prior items' commits as its precondition. No cycles.

## 5. Traceability

| Item | SC(s) | Requirement(s) |
|---|---|---|
| Item 1 | SC-1; SC-4 (precondition) | R-1 |
| Item 2 | SC-2; SC-4 (post-migration re-check) | R-2, R-3 |
| Item 3 | SC-3 | R-1, R-2 (end-state behavioral) |

Every SC (SC-1..SC-4) is covered; every item traces to at least one SC.

## 6. Verification summary

All instruments are fact checks and one recorded run observation; no authored tests exist in this plan (the change touches no code, so no test tier applies). SC-1/SC-2/SC-4 verify by exact git exits at item time; SC-3 verifies through the recorded `run-tests.sh` execution at cycle time (its output is quoted in the implementation report / PR body), not at PR-check time. The SC-4 ancestry checks run before the branch's first commit (precondition), after Item 1, and after Item 2 (migrated tip).

## 7. Status boundary

No status fields in this body; implementation state lives in the pipeline, loop history in `.issues/34/audit/`.
