# [SPEC] Project ROADMAP.md — evergreen staged-work sequence document

## 1. Intent and Executive Summary

**Problem Statement.** The repo's staged work is distributed across a growing spec store with no single sequencing view: a reader opening the repo sees individual tickets but not the order work lands in, what is delivered versus pending, or which future tracks are deliberately not yet specs.

**Root Cause / Motivation.** The 2026-12-01 scope review of #4 (and its split) surfaced the need for a standing sequence view; the developer ordered a "proper roadmap.md file" in the same flow, then specified its property: "the roadmap.md file needs to be an evergreen document" — ruling out a point-in-time snapshot and requiring the document to stay current as the store evolves.

**Approach Chosen.** Write `ROADMAP.md` at the repo root as an evergreen, store-derived view: a sequence table for every store ticket (number, one-line description drawn from its record, pipeline state matching the recorded state), a dependency-informed ordering narrative with grounds cited from the records' own dependency tables, and future staging lines for not-yet-spec'd work citing their governing records. An embedded "Updating this roadmap" maintenance rule carries the evergreen property: the local issue store is the source of truth, the doc is its derived view, and state-changing workflows update the affected rows in the same flow.

**Alternatives Considered & Why Discarded.**
- *Point-in-time snapshot with an as-of date* — discarded on the developer's evergreen directive: statuses rot between store events with no in-flow repair.
- *Auto-generation (a script regenerating the doc from the store)* — discarded: unrequested scope; adds a tooling deliverable and a build surface the developer never ordered. The embedded update rule is the evergreen mechanism the directive requires.
- *Statusless sequence (sequence only, no state column)* — discarded: the delivered/pending split is one of the questions the reader opens the roadmap to answer; omitting it removes the doc's second basic job.
- *Carry the roadmap in the issue store only* — discarded: the deliverable is a repo-root doc ("a proper roadmap.md file"); repo-root placement makes it the project's standing entry point, visible where the code lives.

**Key Design Decisions.**
1. Extracted, never invented: every ticket row's description and state comes from its store record at the update moment; future tracks are only the deferrals the records name (#1's staging + gates; #4's recorded exclusions). Trade-off: the doc mirrors store truth instead of expressing roadmap opinions — the developer's sequencing authority stays in the tickets.
2. Evergreen by maintenance rule, not by machinery: the "Updating this roadmap" section binds state-changing workflows to update affected rows in the same flow. Trade-off: relies on the rule being carried (each workflow reading the doc) rather than on a generator — no unrequested tooling.
3. Dependency-informed ordering with stated grounds: rows order by the records' dependency tables; the doc states which record grounds each position. Trade-off: no invented ranks; the sequencing stays auditable back to the tickets.
4. Implementation is documentation-only: the roadmap documents the sequence and authorizes nothing. Trade-off: a reader cannot "action" the doc alone — they open the sequenced tickets, as intended.

**User Intent / Original Prompt.** (all 2026-12-01, this session, verbatim)
- "then generate a proper roadmap.md file"
- "file a spec for the ROADMAP.md creation and then implement for PR"
- "the roadmap.md file needs to be an evergreen document"
- Context: the 2026-12-01 scope review accepted the #4 split with "revising the original to be the first needed spec in the sequence" (the sequence the roadmap documents).

## 2. Not Included

- Auto-generation tooling — the generator alternative is unrequested scope; the embedded update rule is the evergreen mechanism (R-4).
- Roadmap content beyond store records — no invented work items, no roadmap opinions the tickets do not carry (R-1's extraction rule).
- Advancing any sequenced ticket's pipeline state — the doc documents; it never authorizes: sequencing in the doc is not progress in the store.
- Per-ticket content beyond a one-line description + state — the store stays authoritative for full spec detail; the doc stays a view.

## 3. Requirements

- **R-1.** `ROADMAP.md` SHALL exist at the repo root documenting the staged work sequence from the issue store, in two sections: every store filing (open or closed) has a row in the section its derived state assigns — **Delivered** for closed-state records, **Pending** for open-state records — the row carrying its number, a one-line description drawn from its record, and its pipeline state matching the recorded state.
- **R-2.** The sequence SHALL be dependency-informed: row order respects the complete prerequisite pair set derivable by sweep from their records' dependency tables — every prerequisite precedes its dependent — and each row's ground is stated from those records by citation: a row bearing swept pairs cites the record rows stating them; a row bearing none states that no-prerequisite fact; grounds are never invented.
- **R-3.** Not-yet-spec'd future tracks SHALL appear as staging lines in a bounded staging section — exactly: Mohegan language-content replacement (citing #1's R-5/R-7/R-8 gates), the audio-pipeline workstream (citing #1's staging sentence), export presets, and itch publishing (citing the #4/#11 exclusion records that name them) — never as tickets, and no other staging line beyond the four.
- **R-4.** The document SHALL be evergreen: an "Updating this roadmap" maintenance rule is embedded (store = source of truth; the doc = derived view; ticket-state-changing workflows update affected rows in the same flow), with no whole-document snapshot dating.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Store coverage is complete, bidirectional, and bijective across both sections; the section structure reads as a roadmap | structural | scripted: (i) every `.issues/{N}/` folder in the store has exactly one row across the document's ticket tables (Delivered, Pending); (ii) the tables parsed row-by-row: every data row resolves to a distinct store filing number — a non-resolving row (work presented as a ticket with no record, R-3's prohibition) or a duplicated filing row fails; (iii) every number referenced anywhere in `ROADMAP.md` resolves to an existing store record; (iv) the `## Delivered` and `## Pending` section headings present, with a narrative orientation paragraph before them |
| SC-2 | Ordering follows dependency grounds, complete and record-sourced, across both sections in document order | structural | scripted: (i) completeness sweep — every store record's §5 row whose Reference cell names a bare same-store `#N` ticket (a qualified `repo#N` cross-store reference is not a store ticket) and whose Reference or Relationship cell carries none of the store's own non-prerequisite markers — membership "Part 1"/"Part 2" phrasing in either cell; non-block marks ("not a blocker"/"not blocking"/"not needed") in the Relationship cell; a cross-reference: the Relationship cell (that cell only, never the Status cell) carrying a bare same-store `#N` other than the Reference cell's own — yields the pair (prerequisite, owning record); (ii) every swept pair's precedence holds in the document's row order (rows read in document order across the Delivered and Pending tables); (iii) ground single-sourcing — a row bears a swept pair when it is that pair's prerequisite or its dependent, and each swept pair's ground citation rides its dependent row's Why-here (a prerequisite row may narrate its role; the citation duty is the dependent's cell's): (iii-a) for every swept pair, the dependent row's cell resolves to the owning record's §5 row stating exactly that pair, and every Delivered row's pairs — all prerequisite-side — are grounded by the section's closure premise plus the citing dependent cells; (iii-b) every pair-free Pending row (one in no swept pair as either role) carries the `no recorded prerequisite` marker; (iii-c) no ground states a pair no record states |
| SC-5 | Row fidelity: each row's pipeline state matches its record and sits in its state's section; its description is drawn from its record | structural | scripted per-row compare: the state cell equals the record's `issue.yaml` `status` value when the labels list is empty, else `status (label1, label2)` from that record's `labels` field in order — no other state vocabulary; each row sits in the section its state assigns (Delivered ↔ closed, Pending ↔ open); the description is the record's title (minus the [SPEC] prefix) or a substring of its §1 problem statement |
| SC-3 | The four named staging lines present with governing-record citations; the staging set is exactly the four | structural | scripted: (i) each staging-section entry carries the citation R-3 assigns to its line (Mohegan content → R-5/R-7/R-8; audio pipeline → #1's staging sentence; export presets → the #4/#11 exclusion records; itch publishing → the #4/#11 exclusion records) — no cross-wired pairing; (ii) line census of the bounded staging section: the entry count equals four and each entry parses to one of the named lines — no invented or omitted track |
| SC-4 | Evergreen rule present; no snapshot dating | structural | grep `ROADMAP.md` for the "Updating this roadmap" section carrying all three R-4 rule elements verbatim (the store is the source of truth; the doc is its derived view; ticket-state-changing workflows update affected rows in the same flow); grep for absence of whole-document as-of/snapshot markers |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Issue store (`.issues/{N}/` records) | the content source the doc extracts from — every row's number, description, and state; consumed at authoring and update time, never implementation-blocking | satisfied (not blocking; read live 2026-12-01) |
| #1 (founding record) | identity/context block + the gated staging lines R-3 cites; consumed at authoring, never implementation-blocking | satisfied (not blocking; closed; cited live 2026-12-01: R-5 entry-canon, R-7 consultation register, R-8 tribal-property gate) |
| #4 + #11 (the 2026-12-01 split sequence) | the sequence's ground pattern the ordering narrative rides; consumed at authoring and update time, never implementation-blocking | satisfied (not blocking; read live 2026-12-01: #4 revised as first-needed spec, #11 its sub-issue port) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-5 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Issue store records | content source (descriptions + states) | `.issues/{N}/spec.md`, `.issues/{N}/issue.yaml` | read live 2026-12-01 (all nine existing folders at authoring time) |
| Founding record #1 | identity + gated staging lines | `.issues/1/spec.md` R-5/R-7/R-8 rows | read live 2026-12-01 (gate rows verified in place) |
| #4 + #11 split records | sequence ground | `.issues/4/spec.md` DD-4; `.issues/11/spec.md` §1 | read live 2026-12-01 (authored in this session's split) |
| Remote tracker states | pipeline states | GitHub issue/PR list (state all) | read live 2026-12-01 (labels/statuses per record; PR #10's MERGED state grounds #8's delivered row) |

## 8. Cost Frame

- SC-1: one scripted compare — minutes; skipping it lets the doc drift from the store silently — the doc's entire claim ("derived view") unevidenced.
- SC-2: one scripted precedence check — minutes; skipping it ships an ordering whose grounds are asserted but wrong — the sequence is the doc's second basic job.
- SC-3: one grep sweep — minutes; skipping it loses the future-tracks half of the doc — the deliberate not-yet-spec lines a reader needs to see the whole surface.
- SC-4: one grep sweep — minutes; skipping it leaves evergreen as a claim instead of a designed property — the directive's core requirement unchecked.
- SC-5: one scripted per-row compare — minutes; skipping it lets a row's state or description drift from its record while coverage passes — silent divergence inside a doc whose claim is "derived view".

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A ticket's state changes while the roadmap PR is open | the doc refreshes to write-time state before merge (re-run the extraction in the PR); a follow-up update lands post-merge per the rule's first firing | R-4 update-in-flow rule |
| A ticket is closed after its row was written | the row moves to the delivered group (or is updated to closed state) in the next state-change flow, per the embedded rule | R-4 |
| A new spec files after the doc lands | a row is added in the same flow as the filing (the rule's update-in-flow trigger) | R-4 |
| A deferral becomes a spec (e.g., content work files) | the staging line converts to a ticket row in the same filing flow; the staging line's citation moves to the new ticket | R-3/R-4 together |

## 10. Completion gate

Every success criterion (SC-1 … SC-5) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
