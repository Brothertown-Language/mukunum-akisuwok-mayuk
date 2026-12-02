# [SPEC] Curated Godot engine reference (part of #5)

## 1. Intent and Executive Summary

**Problem Statement.** Engine facts have no curated in-repo reference: implementation sessions (the port #11, the harness #3, the baseline #4) would re-research Godot engine behavior, breaking changes, and current best practice every time — repeating work and risking decisions made from memory or stale posts.

**Root Cause / Motivation.** Issue #5 originally carried this reference bundled with the asset-acquisition plumbing under one ticket; a 2026-12-01 spec review judged the bundle roadmap-fat — its SC set partitioned into two disjoint verifiable sets over disjoint surfaces sharing no seam — and the developer ordered the split ("need splitting or refactoring into multiple specs"). This part carries the reference: the reviewed curated structure (sibling `catacomb-paws/docs/engine-reference/`, reviewed live 2026-11-30), adopted Godot-only for this repo's single-engine target. The plumbing is the sibling part's deliverable (#14).

**Approach Chosen.** Adapt the reviewed structure: seed `docs/engine-reference/` with a Godot-only curated reference — an entrypoint doc plus the topic-file set the reviewed sibling's godot subtree carries (VERSION, breaking-changes, current-best-practices, deprecated-apis, modules), each topic doc adapted to this repo's 4.7+ target. The unity/unreal/gamemaker subtrees are not carried — this repo targets a single engine.

**Alternatives Considered & Why Discarded.**
- *Carry all four engine subtrees (godot/unity/unreal/gamemaker) as reviewed* — discarded: this repo's work is Godot-only; dead subtrees are maintenance weight with no consumer in this repo's spec set.
- *Keep #5 as one spec (reference + plumbing bundled)* — discarded on the 2026-12-01 split order: disjoint surfaces, disjoint instruments, an either/or problem statement — the same structural failure #2's recomposition had already witnessed in this store.
- *No curated reference; re-research per session* — discarded: the developer ordered item 8's reference incorporation; per-session re-research is the stated defect.

**Key Design Decisions.**
1. Godot-only subtree: the reference documents the one engine this repo targets; foreign-engine subtrees stay unreferenced. Trade-off: if a second engine were ever adopted, a separate part adds its subtree — no premature generality carried.
2. Every topic doc states the engine version it documents (4.7+), so a reader can tell which facts are current without opening the environment records; entries carrying upstream-facing claims are original curation citing upstream sources (KDD-3), and a version bump in the environment triggers a reference sweep. Trade-off: the sweep interval is the disclosed staleness window — currency is maintained at sweep events, not per read.
3. The reference is original curation citing upstream sources, not a copy of vendor docs — the attribution discipline covering third-party material rides the sibling part's plumbing (#14), and the reference's own citations name upstream origins. Trade-off: curation cost, bought for a surface the repo can maintain.

**User Intent / Original Prompt.** (verbatim, dated)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" (2026-11-30 — item 8's inventory: "Engine reference + asset plumbing — docs/engine-reference/godot/ (curated; unity/unreal/gamemaker siblings exist), docs/AGENTS.md, ASSETS-INVENTORY.md, asset-download-guide, scripts/fetch_assets.sh")
- "review all open specs for specs which are more roadmap like and need splitting or refactoring into multiple specs and updating the roadmap file for" (2026-12-01 — the split order)

## 2. Not Included

- The asset-acquisition plumbing — sibling part #14; one spec per deliverable (the 2026-12-01 split).
- The unity/unreal/gamemaker engine-reference subtrees — engine-mismatched for this repo.
- The tribal-property permission gate on Mohegan content — founding record #1 R-8 governs it; this part documents engine facts only.
- Any game content creation — no reviewed requirement calls for it (the incorporation items name tooling and content-gated specs, not content).
- The incorporation inventory's `asset-download-guide` and `docs/AGENTS.md` surfaces — the split's requirement set carries neither (the guide's substance rides #14's script summary; the repo's agent documentation lives in the root AGENTS.md and the #6-delivered `.agents/` scaffolding). A future need re-files either.

## 3. Requirements

- **R-1.** A curated Godot engine reference SHALL exist under `docs/engine-reference/` — an entrypoint doc plus the topic-file set the reviewed sibling's godot subtree carries (VERSION, breaking-changes, current-best-practices, deprecated-apis, modules), each topic doc adapted to this repo's 4.7+ target — and the entrypoint's internal links resolving.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The entrypoint exists, its internal links resolve, and every required topic doc exists, states the engine-version target it documents, and carries its topic's substance — its outline covering each substance area of its reviewed counterpart (adaptation allowed, renaming allowed) with prose under every outlined area — a stub (an outlined area with no content) fails | structural | link check over the entrypoint's link set; read each topic doc for its 4.7 target statement; per topic doc, check its outline covers the reviewed counterpart's substance areas and that every outlined area carries prose (the sibling's docs are the outline source: VERSION, breaking-changes, current-best-practices, deprecated-apis, modules — the modules doc per its reviewed subsystem set) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #5 (umbrella, recomposed) | this spec is its reference part — seams recorded there | satisfied |
| Reviewed reference structure | structure source | `catacomb-paws/docs/engine-reference/` — `ls` live 2026-11-30 (`README.md` + gamemaker/godot/unity/unreal subtrees) |
| Godot 4.7 upstream documentation | the facts the topic docs curate (breaking changes, deprecated APIs, best practices) | satisfied (authoritative source for the topic adaptations; consulted live at authoring) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Reviewed reference structure | structure source | `catacomb-paws/docs/engine-reference/` | `ls` live 2026-11-30 (`README.md` + gamemaker/godot/unity/unreal) |
| Founding record | content-gate context — the tribal-property gate governing the §2 exclusion | `mukunum-akisuwok-mayuk#1` R-8 | read live 2026-11-30 (verified in the pre-split parent's §7; the citation carries into this part's §2) |
| #8 environment provisioning | the 4.7+ pin the reference documents — the delivered, version-verified binary | #8 delivered: `4.7.stable.official.5b4e0cb0f` per merged PR #10; #4 R-1 features `PackedStringArray("4.7")` | read live 2026-12-01 (PR #10 evidence carried in #4's and #11's §5 records) |

## 8. Cost Frame

- SC-1: one link sweep + per-topic read (outline coverage + prose presence over the reviewed counterpart's outline) — minutes; skipping it ships a reference whose dead links and stub topics send every future session re-researching — the reference's entire purpose unevidenced.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The environment's pinned version changes (an #8 upgrade) | the topic docs' version statements are swept and updated in the same flow; a stale version statement is SC-1's own failure mode | R-1's version-target statements |
| An upstream Godot deprecation lands between reference updates | deprecation entries in the reference carry their upstream citations per KDD-3 (original curation citing upstream sources), and the environment-version-bump sweep per KDD-2's trade-off covers the dated topic docs; between sweeps, staleness is the disclosed trade-off — the sweep interval is the window, never pretended current | KDD-3's upstream-citation discipline; KDD-2's sweep trade-off; this row's own disclosure |

## 10. Completion gate

Every success criterion (SC-1 … SC-1) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
