# [SPEC] Engine reference and asset acquisition plumbing — umbrella over recomposed parts (engine reference part; asset acquisition plumbing #14)

## 1. Intent and Executive Summary

**Problem Statement.** The spec this record originally carried — the engine reference and the asset acquisition plumbing as one artifact — crossed concerns: its success-criterion set partitioned into two disjoint verifiable sets over disjoint surfaces sharing no seam (the reference's link-check instrument over `docs/engine-reference/` vs the plumbing's script-run, checker-run, and credential-grep instruments), and an either/or problem statement ("no curated engine reference and no asset-acquisition plumbing") stated two separate defects.

**Root Cause / Motivation.** The 2026-12-01 developer review ordered the restructuring ("review all open specs for specs which are more roadmap like and need splitting or refactoring into multiple specs"): this record is accordingly recomposed into an umbrella — the reference part and the plumbing part now live in part specs, and this umbrella records the distribution, the seams between the parts, and the re-evaluation's grounds. The original incorporation order itself bundled the two groups ("add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]") — the split executes the delegated judgment on the observed partition, the same structural failure this store's #2 recomposition had already witnessed.

**Approach Chosen.** Umbrella over two parts, with no requirements of its own: the reference part — the curated Godot engine reference (see Parts); the plumbing part — **#14**, the asset acquisition pipeline. The original reviewed toolset shape (sibling `catacomb-paws`, reviewed live 2026-11-30) is unchanged — only its distribution across specs moved.

**Alternatives Considered & Why Discarded.**
- *Keep #5 as one spec* — discarded on the 2026-12-01 order; the observed failure is structural: two disjoint verifiable sets over disjoint surfaces, the store's third instance of the pattern (after #2 and #4).
- *Three-way split (reference; fetch script; manifest/inventory/attribution)* — discarded: fetch script, manifest, inventory, and attribution form one pipeline whose checker enforces the manifest↔inventory↔attribution agreement — separating them duplicates the checker's seam without separating concerns further.

**Key Design Decisions.**
1. The part count is two, split on the natural fault line the instruments reveal: documentation-content artifacts (reference docs; link/read instruments) vs acquisition tooling (script/checker/greps). Trade-off: two numbers to shepherd; bought for independently verifiable, independently deliverable parts.
2. The umbrella carries no requirements of its own — every requirement lives in exactly one part spec; the umbrella's content is parts, seams, and grounds only. Trade-off: a reader follows the sibling references for requirements — the part bodies are self-sufficient.
3. **Authorization consequence (recorded per the recomposition protocol):** implementation/PR authorization carried for the pre-split scope was none — the ticket sat at the approval gate — so nothing was void; the parts proceed only under the authorization the developer states for them.

**User Intent / Original Prompt.** (verbatim, dated)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" (2026-11-30)
- "review all open specs for specs which are more roadmap like and need splitting or refactoring into multiple specs and updating the roadmap file for" (2026-12-01 — the restructuring order this record executes)

## 2. Not Included

- No requirements live in this umbrella — every requirement lives in a part spec; this record states the distribution and seams only.
- The tribal-property permission gate on Mohegan content — founding record #1 R-8 governs it; the plumbing part's license discipline is for third-party engine/asset material.
- Any game content creation.

## 3. Parts

| Part | Spec | Deliverables | Verification surface |
|---|---|---|---|
| Part 1 | Engine reference (carried by the next part filing's split — this umbrella records its spec as the reference part itself pending its own renumbering) | curated Godot engine reference under `docs/engine-reference/` (entrypoint + topic set: VERSION, breaking-changes, current-best-practices, deprecated-apis, modules) | link check + topic-doc reads |
| Part 2 | #14 — Asset acquisition plumbing | fetch script (`.env`-sourced, per-asset tolerant), manifest schema, inventory doc, attribution discipline, repo-local checker | script run, checker runs, greps |

## 4. Seams

1. **No shared seam between the parts' instruments** — the split's own ground: the reference part's surface (`docs/engine-reference/`) and instruments (link check, topic reads) never touch the plumbing part's surface and instruments. The parts share only the umbrella's provenance.
2. **Attribution vs reference content:** the plumbing part's attribution discipline covers third-party engine/asset material; the reference part's docs are original curation citing upstream sources — the two content classes stay in their parts.
3. **Content-gate boundary:** Mohegan content (founding record #1 R-5/R-7/R-8) is outside both parts; the reference part documents engine facts, and the plumbing part enforces third-party attribution only.

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #14 (Part 2) | acquisition pipeline deliverables — closes by its own delivered work | pending |
| Reference part (Part 1) | reference deliverables — closes by its own delivered work | pending |
| Review of `catacomb-paws` | reviewed pattern both parts carry | satisfied |
| #1 (founding record) | content-gate context (R-8) both parts respect | satisfied (closed) |

## 6. Re-evaluation grounds

The restructuring was developer-ordered (2026-12-01: "review all open specs for specs which are more roadmap like and need splitting or refactoring into multiple specs and updating the roadmap file for"). The review examined every open spec in the store against the observed-split factors (disjoint verifiable SC sets over disjoint surfaces; internally-sequenced stages; union-of-separate-directives provenance): #2 (already umbrella), #3, #4, #9, #11, #12 read focused — #5 read as the bundle-fat instance. The reference part's spec is the pre-split artifact's R-1/SC-1 content pending its own renumbering at the next store reconciliation; the plumbing part is #14. The prior spec's validation history is carried by the part specs' remediated instruments.

## 7. Closure order

Each part closes by its own delivered work or triage verdict; this umbrella closes only after both parts have closed, as a verdict-backed closure recording the redistribution.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
