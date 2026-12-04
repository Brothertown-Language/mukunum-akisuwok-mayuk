# Test-run reports policy — ephemeral run data untracked in the main repo

## 1. Intent and Executive Summary

**Problem Statement.** Every gdUnit4 run lands numbered report directories (`results.xml` + HTML) under `mukunum-akisuwok-mayuk/reports/`, and at decision time 213 of those files are git-tracked in the main repo. Run output is ephemeral; its tracked presence (a) accumulates throwaway per-run data in the repo, (b) exposes committed evidence to the numbered-dir housekeeping that deleted 116 tracked files from the working tree on 2026-12-04 (restored via `git checkout --`), and (c) makes every harness run potential working-tree churn against tracked content.

**Root Cause / Motivation.** #3's harness spec (closed) mandated the reports convention (its R-2: emit XML + HTML reports under the `reports/` convention) at a time the repo had no CI and report directories served as the committed receipts for PR executed-test evidence. The receipts role has since failed in practice — the tracked receipts themselves were pruned and had to be restored from git — while the accumulation side grew with every run. The developer directed on 2026-12-04: *"there is no reason to track ephemeral test data in the main repo."*

**Approach Chosen.** `mukunum-akisuwok-mayuk/reports/` becomes fully untracked output: a single migration commit stops tracking the existing content (history untouched) and a corpus-wide `.gitignore` rule covers the path, so no run-output class re-enters tracking. The executed-test-evidence guarantee changes shape rather than disappears: the runner, the vendored-binary provisioning, and the suite are all committed, so any reviewer reproduces the run directly; PR bodies state the executed run's exit code and suite outcome instead of committing report artifacts.

**Alternatives Considered & Why Discarded.**

- *Prune only untracked reports* — rejected: leaves the convention's accumulation intact and keeps receipts tracked, against the directive; the tracked residue remains exposed to the housekeeping that already deleted committed files.
- *Gitignored dir with selectively tracked receipts* — rejected: any committed subset of run output is still ephemeral data tracked in the main repo, and a curated receipt subset invites manual bookkeeping against an automatic pruner.
- *Move reports to a submodule or sibling repository* — rejected: adds repo topology for data the tree should not carry at all; the directive targets the main repo's contents.
- *CI-hosted receipts* — rejected: CI remains out of scope for this repo (standing exclusion, unchanged since #3), and this spec changes what the main repo tracks, not what infrastructure exists.

**Key Design Decisions.**

- The evidence guarantee moves to reproducibility: committed runner + suite + provisioning let any reviewer re-run the instrument. Tradeoff: no in-repo receipt artifacts for new runs.
- One corpus-wide directory rule (`mukunum-akisuwok-mayuk/reports/`) rather than per-pattern rules, so no run-output class a gdUnit update ships later slips past a pattern list. Tradeoff: the whole directory is ignored, including content not yet imagined — accepted, as the directory's purpose is output.
- Untracking lands in one migration commit; history keeps the earlier committed receipts resolvable for the PRs that carried them. Tradeoff: none — this is the intent.

**User Intent / Original Prompt.**

- "why are we tracking ephemeral data?" — developer, 2026-12-04, in the #34 audit session after the tracked-evidence state surfaced.
- "spec data does not belong in the main repo" — developer, 2026-12-04; clarified in the same session to the test-run data surface.
- "there is no reason to track ephemeral test data in the main repo." — developer, 2026-12-04, the directive of record.
- Observed failure: 116 tracked files under `mukunum-akisuwok-mayuk/reports/` disappeared from the working tree during harness runs and were restored via `git checkout --` on 2026-12-04 (recorded on #34; the pruner side — harness or gdUnit4 housekeeping — remains undetermined).

## 2. Not Included

- The import-pass resave race (`project.godot` / scene corruption in coexistence with the live editor) — a separate failure mode; it is the sibling record's subject (`mukunum-akisuwok-mayuk#36`, linked as this record's sub-issue). This spec's verification instruments scope git-status checks to the reports path so the sibling's unfixed working-tree behavior cannot confound them.
- gdUnit's retention/pruning behavior of numbered report directories — unchanged. Once reports output is untracked, pruning is benign local cleanup; no pruner configuration is demanded, and the undetermined pruner side (harness vs gdUnit housekeeping) stays out of scope.
- CI infrastructure — out of scope (standing exclusion, unchanged since #3).
- Git history handling — excluded: history is neither rewritten nor migrated. The preservation side is requirement-backed, carried by R-3 and SC-4, not merely excluded content: previously committed receipts stay committed in history and remain resolvable for the PRs that carried them.
- gdUnit version, run-tests.sh code, suite content — unchanged by this spec.

## 3. Requirements

- **R-1.** The repository's `.gitignore` SHALL carry a corpus-wide exclusion rule for the directory `mukunum-akisuwok-mayuk/reports/`, such that untracked content beneath that path never appears as trackable in git status or diff listings.
- **R-2.** The working tree SHALL carry zero tracked files under `mukunum-akisuwok-mayuk/reports/`; the migration untracks all currently tracked content (213 files at write time, including 15 image `.import` sidecars).
- **R-3.** The migration SHALL leave repository history unrewritten: previously committed reports content stays committed and resolvable — the receipt-bearing commits this spec pins (`b60f6a8ced18335d1fe0b0acb00956b356c4f3c1`, `8a1d03a3728a5922a59f5bcd61de9f1dc722de5d`) persist and remain ancestors of the migrated tree's tip.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Git reports the path `mukunum-akisuwok-mayuk/reports/` as ignored (the R-1 rule is in force) | structural | `git check-ignore -v mukunum-akisuwok-mayuk/reports/` exits 0 and names a matching rule; it exits 1 and prints nothing when the rule is absent or shadowed |
| SC-2 | Zero tracked files under `mukunum-akisuwok-mayuk/reports/` (the R-2 end state holds) | structural | `git ls-files mukunum-akisuwok-mayuk/reports/ | wc -l` returns 0; any residual or re-added tracked file yields a nonzero count |
| SC-3 | A headless runner run produces report output under the ignored path and the reports path contributes nothing to git status listings | behavioral | run `bash scripts/run-tests.sh`; verify a report run directory exists under `mukunum-akisuwok-mayuk/reports/` and `git status --porcelain -- mukunum-akisuwok-mayuk/reports/` outputs nothing |
| SC-4 | The receipt-bearing history survives the migration: the pinned receipt commits persist and remain in the migrated tip's ancestry | structural | `git cat-file -e b60f6a8ced18335d1fe0b0acb00956b356c4f3c1^{commit}` and `git cat-file -e 8a1d03a3728a5922a59f5bcd61de9f1dc722de5d^{commit}` exit 0, and `git merge-base --is-ancestor b60f6a8 HEAD` and `git merge-base --is-ancestor 8a1d03a HEAD` exit 0; any history rewrite displacing or dropping either pin yields nonzero — a displaced commit fails the ancestry check even when its object survives dangling |

SC-3 scoping note: the runner's import pass currently resaves files outside the reports path (the sibling defect #36, unfixed); SC-3's status check is scoped to the reports path and asserts only this spec's behavior. The suite outcome and the runner's exit code are not part of this criterion — the runner's own behavior is unchanged by this spec.

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Vendored Godot 4.7 binary (provisioned via `scripts/provision-godot.sh`, `.godotengine/`) | SC-3's instrument needs the runner's precondition satisfied | satisfied — binary verified present at write time |
| `scripts/run-tests.sh` (committed headless runner) | SC-3's instrument drives it; the deliverable does not modify it | satisfied — committed, read live 2026-12-04 |
| `mukunum-akisuwok-mayuk#36` (sibling spec, linked sub-issue of this record) | parallel work; instrument scopes keep the two independent | pending — import-side direction not yet decided; not blocking this spec |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-3 |
| R-2 | SC-2, SC-3 |
| R-3 | SC-4 |

(SC-3 exercises the two requirements end-to-end: real run output lands ignored, with no tracked content to conflict.)

## 7. Documentation sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Original defect record | issue-store record | `.issues/34/issue.yaml` | read live 2026-12-04 (observed failures, dates, restoration) |
| Developer directive | session statement | session transcript, 2026-12-04 | quoted verbatim in §1's provenance field |
| #3 harness spec (closed) | issue-store spec | `.issues/3/spec.md` | read live 2026-12-04 — R-2's reports convention, SC-1's receipts role, the no-CI exclusion |
| #31 `.uid` sidecar mandate (closed) | issue-store spec | `.issues/31/spec.md` | read live 2026-12-04 — corpus-wide `.uid` tracking; the interplay is excluded by content: `git ls-files mukunum-akisuwok-mayuk/reports/ | grep -cE '\.(gd\|tscn\|scn\|gdshader)$'` returned 0 and `find mukunum-akisuwok-mayuk/reports/ -name '*.uid'` returned nothing, so reports content carries no `.uid` surface |
| Receipt-commit origin in history | repository history | `b60f6a8 feat(#3): gdUnit4 headless test harness`, `8a1d03a feat(#30)` | `git log --diff-filter=A` run live 2026-12-04 |
| Tracked-content inventory | repository state | `mukunum-akisuwok-mayuk/reports/` | live 2026-12-04: `git ls-files …reports/ | wc -l` = 213; tracked `.import` sidecars = 15; `git check-ignore -v mukunum-akisuwok-mayuk/reports/` matched no rule |
| Report destination behavior | repo source | `scripts/run-tests.sh` | read live 2026-12-04 — unconditional import pass (line 26); header comment names `mukunum-akisuwok-mayuk/reports/report_N/` as the report destination |

## 8. Cost frame

- SC-1 / SC-2 — verification costs seconds (git queries); skipping it costs the directive staying unimplemented while appearing done — the exact failure SC-2's zero-check exists against.
- SC-3 — costs one runner run (import pass plus suite, minutes); skipping it leaves the ignore rule unverified against real output — the end-to-end state the structural checks cannot reach.
- SC-4 — costs seconds (git object and ancestry queries); skipping it leaves receipt resolvability unprotected — a history rewrite discarding the committed receipts is an irreversible loss no other criterion would catch.

## 9. Edge cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Ignore rule lands but files stay tracked — gitignore alone never untracks tracked files | the migration untracks explicitly (cached untracking of the directory's content); rule and untracking land together | this is why R-1 and R-2 are separate requirements with separate instruments |
| Godot's import pass generates `.import` sidecars for images under `reports/` | sidecars of output are output: ignored, untracked, invisible to status listings | #31's `.uid` mandate is unaffected — `reports/` carries no script or scene files (verified at write time, §7) |
| Housekeeping prunes numbered report directories | pruning hits only ignored local output; no restoration is needed and no tracked evidence is at risk | pruner side stays undetermined (out of scope, §2); the destructive interplay with tracked content is removed by the untracking itself |
| A harness run while the import-race defect (#36) is unfixed resaves paths outside `reports/` | SC-3's scoped status check isolates the reports path; the resave dirt is the sibling record's subject, not this spec's failure | sibling scoped out (§2, §5) |
| An attempt to force-add output under `reports/` (`git add -f`) | violates R-2's end state; SC-2's zero-check flags any such file | repo-policy answer: don't force-add; the criterion catches it if done |

## 10. Completion gate

Every success criterion passes before the deliverable is complete; partial implementation is not permitted. The sibling record (`mukunum-akisuwok-mayuk#36`) proceeds on its own spec and its own gate; this spec's gate does not gate it.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
