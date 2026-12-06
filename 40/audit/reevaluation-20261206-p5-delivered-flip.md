# Re-evaluation (2026-12-06) — the P5 delivered-flip's store-gating (SC-6 timing)

## Discovery (during item 6's GREEN)

The derived-view repair initially landed `P5 delivered` claims (progress marker, phase-graph cell, root-ROADMAP staging narrative) while store record #40 is `open` — the derivation checkers failed on exactly those rows (SC-2: `P5: marker 'delivered' contradicts store state of #40 (open)`; roadmap-store: `narrative 'P5 delivered' vs store #40 'open'`).

## Adjudication

The rolling workflow's store-first mechanic (docs/migration/roadmap.md §Updating; root ROADMAP.md's own contract) pins the marker vocabulary to ticket state: `selected<->open`, `delivered<->closed`. The prior-cycle precedent is recorded in git history (`git show c09a4f9:docs/migration/roadmap.md` — the #35 delivery PR landed `P4 selected`; its delivered flip rode the next cycle's re-derivation): a delivery PR never carries its own point's `delivered` claim, because closure follows the merge (post-merge cleanup, per the issues card's closure semantics). SC-6's `P5 delivered` element is therefore store-gated: it reconciles when #40 closes (the post-merge ticket-state reconciliation), which is the same workflow that closes the re-derived record — it cannot be carried by the pre-merge tree without weakening the checker (the instrument's selected/delivered consistency is SC-6's own extension).

## Amendment applied

The pre-merge tree carries the store-true form everywhere: P4 delivered (closed #33), P5 selected/#40 in the marker table, phase-graph cell `#40 (selected 2026-12-06)`, root-ROADMAP staging `P5 selected — #40`, ladder-complete deferral line removed (P5 is spec'd/ticketed — the deferral no longer exists regardless of delivered state). The checker is green across all six modes (55 assertions, exit 0). The P5 delivered-flip rides the post-merge closure flow: #40's ticket-state reconciliation updates the three rows in the same change, per the store-first contract, as the record's closing entry.

## State

Items 1–6's pre-merge implementable content is complete; SC-6's checker-green is evidenced on the store-true tree. The delivered-flip reconciliation is the recorded disposition for the post-merge flow, not an open question.
