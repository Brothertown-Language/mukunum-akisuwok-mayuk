# Plan — ROADMAP.md implementation (issue #12)

## 1. Goal

Implement issue #12's spec: create the repo-root `ROADMAP.md` — the evergreen, store-derived view of the project's staged work sequence (a bijective ticket table with record-sourced grounds in dependency order, the four named staging lines, and the embedded update rule). The deliverable is one repository file; the issue store stays untouched (the doc derives from it).

## 2. Execution surface

- Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session root). Working tree at the root; a feature branch from the verified trunk tip is created at implementation start per the branch card (the trunk has moved this session — PR #10 merged; freshness is verified live, never assumed).
- Environment facts the items depend on: the local issue store `.issues/` with folders 1,2,3,4,5,6,8,9,11,12 (each carrying `issue.yaml` with `status`/`labels` and `spec.md` with a six-field §1); no test framework exists and none is needed — every instrument is a scripted fact check run from the working tree; no `ROADMAP.md` exists at the root (verified 2026-12-01).
- Grain note: the deliverable is one untracked file gaining tracked status in a single commit. The five items chain through working-tree states — each item's instrument runs at its chain point — and the file is committed once after item 5's instrument passes. Verification granularity comes from the items; the file boundary is the revert point.

## 3. Items — one item per success criterion

### Item 1 — ticket table coverage and bijectivity (SC-1)

- **Deliverable:** `ROADMAP.md` skeleton at the repo root: the H1 (project identity from #1: "Mukunum Akisuwok Mayuk — the Modern Mohegan numbers maze"), a one-paragraph intro naming the store as the extracted source, and the complete `Sequenced work` ticket table with exactly one row per store filing — numbers 1, 2, 3, 4, 5, 6, 8, 9, 11, 12, each row's first cells carrying the number and a title-derived description.
- **RED:** against the current tree, the coverage/bijectivity check fails: the file does not exist (root verified), so the "every folder has a row" and row-by-row resolution checks both fail.
- **GREEN:** write the skeleton + table with all ten rows, one per folder, no extra rows, no duplicated numbers.
- **Tier marks:** no test files authored; the instrument class is a scripted fact check (file-parse + store-compare). Scratch observation is not recorded anywhere.
- **Instrument:** the SC-1 script — parse the table's data rows; assert set(rows) == set(store folders); assert every row's number cell resolves to a distinct existing store record; grep every number referenced anywhere in the file against the store.

### Item 2 — row fidelity: state + description derivations (SC-5)

- **Deliverable:** each table row's state and description cells finalized in the pinned derivations: state cell = the record's `issue.yaml` `status` value bare when its `labels` list is empty, else `status (label1, label2)` from that record's `labels` field in order, read live per record (e.g., #1 → `closed`; #2 → `open (needs-approval)`; #12 → the derivation of its live labels list, `open (needs-approval, documentation)`); description cell = the record's title minus the `[SPEC] ` prefix, or a substring of its §1 Problem Statement.
- **RED:** with item 1's table in the working tree, the pinned per-row compare fails: state cells are not yet in the pinned derivation format.
- **GREEN:** set each row's state and description cells exactly per the derivations from the live `issue.yaml` and title reads.
- **Tier marks:** no test files; scripted fact check.
- **Instrument:** the SC-5 script — for every row, re-read the record's `issue.yaml`, rebuild the derived state string, compare; assert every description matches its record's title (prefix-stripped) or a §1 Problem Statement substring.

### Item 3 — dependency-informed order with record-sourced grounds (SC-2)

- **Deliverable:** the table's row order fixed and an ordering-ground cell added per row: rows land as 1, 6, 8 (delivered), then 2 (umbrella — closes when its parts close; #8 delivered, #9 below), then 4, 9, 3, 11, then the pair-free 5, then 12 ("this document's spec" — last). Ground rule, one principle for all rows: each ground cites, for every pair it bears, the record-and-section row that states that pair — its own record's §5 where the row is the dependent (e.g., #9's ground cites #9 §5 rows for #4 and #8; #4's ground cites #4 §5 rows for #8 and #1 *and* the dependent records' §5 rows for (4,3), (4,9), (4,11), (4,12) — #4 bears pairs in both roles and its ground cites both sides); each pair-free row (#5, #6) carries the `no recorded prerequisite` marker. Narrative context (an umbrella's closure semantics, group membership) rides the row text or the section narrative, never the citation contract.
- **RED:** with the table in place, the sweep + precedence check fails if run against a row order that violates any swept pair — and the ground-citation validity check fails because grounds are absent; both assert against the intermediate state.
- **GREEN:** order the rows to satisfy every swept pair (the swept pair set from the pinned reading: (2,3), (4,3), (8,4), (1,4), (4,9), (8,9), (4,11), (3,11), (8,11), (1,11), (1,12), (4,12), (11,12) — the stated order satisfies all thirteen) and populate ground cells strictly from record citations.
- **Tier marks:** no test files; scripted fact check.
- **Instrument:** the SC-2 script — run the pinned sweep over all store §5 tables; assert every swept pair's precedence in the row order; assert every pair-bearing row's ground citations resolve to the named records' real §5 rows *stating exactly those pairs* (no partial citation of stated pairs); assert pair-free rows carry the marker; assert no ground cites a pair no record states.

### Item 4 — the four staging lines, bounded (SC-3)

- **Deliverable:** append the `## Not yet spec'd` section with exactly four entries, each naming its track and its own citation marker: (1) Mohegan language-content replacement — cites: #1 gates R-5/R-7/R-8; (2) audio-pipeline workstream — cites: #1 §2 staging sentence; (3) export presets (android/html5/tv) — cites: #4/#11 exclusion records; (4) itch publishing — cites: #4/#11 exclusion records.
- **RED:** the citation-per-entry check and the four-line census fail against the item-3 state: the section does not exist.
- **GREEN:** write the section with exactly those four entries in the citation-carrying form above.
- **Tier marks:** no test files; scripted fact check.
- **Instrument:** the SC-3 script — census the bounded section: entry count equals four; entry 1 carries `R-5` and `R-7` and `R-8`; entry 2 carries `#1 §2 staging sentence`; entries 3 and 4 each carry an exclusion-record reference (`#4` or `#11` with exclusions context); no fifth entry exists.

### Item 5 — the evergreen update rule, embedded (SC-4)

- **Deliverable:** append the `## Updating this roadmap` section carrying the three rule elements verbatim (the local issue store is the source of truth; the document is its derived view; any workflow that changes a ticket's state — filing, split, approval, closure — updates the affected rows in the same flow), then commit the file once.
- **RED:** the three-element grep fails against the item-4 state: the section does not exist.
- **GREEN:** write the section with the three elements; no as-of/snapshot dating anywhere in the document.
- **Tier marks:** no test files; scripted fact check.
- **Instrument:** the SC-4 script — grep for the section and its three elements; run `grep -in 'as of\|as-of\|snapshot' ROADMAP.md` and assert zero matches (whole-document snapshot dating absent); after green, commit the file — running the repo's own staged-commit check `.agents/scripts/validate-commit.sh` on the staged change per the repo's documented check conventions (the installed pre-commit hook is trunk protection and is a separate mechanism, not this check).

## 4. Dependency order

1 → 2 → 3 → 4 → 5. Reason: item 1 creates the file and row set every later instrument parses (their RED preconditions are item 1's working-tree state); item 2 fixes row cells before item 3 reorders rows (a reorder would invalidate per-cell verification done in-flight); item 3's stable order precedes item 4's appended section (the census parses a stable document); item 5 completes the document and lands the single commit — the PR surface. No item's RED or GREEN depends on a later item.

## 5. Traceability

| Item | SC |
|---|---|
| 1 | SC-1 |
| 2 | SC-5 |
| 3 | SC-2 |
| 4 | SC-3 |
| 5 | SC-4 |

Every SC covered exactly once; no orphan items.

## 6. Verification summary

- All five instruments are scripted fact checks, runnable from the working tree against the working tree plus the `.issues/` store — no runtime surface exists (doc deliverable), so no runtime instrument applies.
- Items 1-4 verify at cycle time in the working tree; item 5 verifies and lands the commit; the five instrument outputs are re-run as the PR-check-time suite and the fresh-context verify dispatch consumes those outputs.
- No authored tests exist (fact-check class only); scratch observations stay ephemeral, recorded in no test file.

## 7. Status boundary

No status fields, completion markers, or progress indicators in this body; implementation state lives in the pipeline and the issue's validation record.
