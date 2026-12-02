# [SPEC] Asset acquisition plumbing — manifest-driven itch.io fetch + inventory/attribution checker (part of #5)

## 1. Intent and Executive Summary

**Problem Statement.** Asset sources, licenses, and attribution have no pipeline in this repo: acquisition would be per-asset ad-hoc work, and shipped assets would risk shipping unattributed — repeating per-session research and risking unattributed shipped content.

**Root Cause / Motivation.** Issue #5 originally carried this plumbing bundled with the curated engine reference under one ticket; a 2026-12-01 spec review judged the bundle roadmap-fat — its SC set partitioned into two disjoint verifiable sets over disjoint surfaces sharing no seam — and the developer ordered the split ("need splitting or refactoring into multiple specs"). This part carries the acquisition plumbing: the reviewed mechanics (sibling `catacomb-paws`, reviewed live 2026-11-30 — its `catacomb-paws/scripts/fetch_assets.sh`, `catacomb-paws/docs/ASSETS-INVENTORY.md`, `catacomb-paws/my-game/ATTRIBUTION.md`), whose patterns are adopted as this repo's own pipeline. The engine reference is the sibling part's deliverable (#5).

**Approach Chosen.** Stand up the manifest-driven acquisition pipeline: an asset manifest (schema shipped with the deliverable; entries added by later content specs — an empty manifest is valid), a manifest-driven itch.io fetch script adapting the reviewed mechanics, an assets-inventory doc, an attribution discipline, and a repo-local checker enforcing manifest↔inventory↔attribution agreement. No third-party assets are downloaded by this deliverable — plumbing only; acquisition executes when a content spec needs its assets.

**Alternatives Considered & Why Discarded.**
- *Keep #5 as one spec (reference + plumbing bundled)* — discarded on the 2026-12-01 split order: disjoint surfaces, disjoint instruments, an either/or problem statement — the same structural failure #2's recomposition had already witnessed in this store.
- *No manifest; ad-hoc per-asset downloads* — discarded: the reviewed repo's working inventory proves the manifest discipline's value (license tracking + reproducible acquisition); ad-hoc work is what produced the inventory's corrective doc in the first place.
- *Token stored in repo config for CI convenience* — discarded: no secrets in output/code/commits (floor); the reviewed script's `.env`-at-runtime pattern keeps the token user-side and out of the store.

**Key Design Decisions.**
1. The fetch script reads its token from `.env` at runtime only if present, stays failure-tolerant per asset (a failed download never aborts the manifest run), and takes its output dir as an argument — adapted from the reviewed mechanics where verified (`.env` load, per-asset failure tolerance, output-dir argument), with this deliverable's NEW manifest input construct (the reviewed source hard-codes its five downloads — §7 carries the exact source facts) and its per-asset manual-download note emission (the reviewed source emits one hard-coded keyed note block; per-asset emission is this part's adaptation). Trade-off: behavior carried where verified, and the carried-vs-new boundary stated on both sides rather than claimed.
2. The no-key run is a clean, accounted completion — not the reviewed source's abort: live execution of the reviewed script (2026-12-01) evidenced warn-then-abort at the unguarded token dereference under `set -euo pipefail` (exit 1 before any summary); this part's script deliberately diverges — with `.env` absent it emits the missing-credential warning, then completes the manifest run reporting every asset's no-key status with its destination path and the manual-download note (the reviewed summary pattern), exiting 0. Trade-off: the run never downloads without credentials, and an unattended no-key invocation is an accounted state, not an error.
3. The inventory is maintained at acquisition time: every manifest asset gets a source/license/contents row, and shipped (`mukunum-akisuwok-mayuk/`) assets carry attribution — enforced by the checker, not by memory. Trade-off: a seeded disagreement must be remediated before the checker passes again — the discipline is mechanical, not aspirational.
4. No third-party assets are downloaded by this deliverable — the manifest ships before its first execution. Trade-off: the pipeline is verified to the no-credential/no-key path and the checker's agreement behavior; first real acquisition is a later flow's demo.

**User Intent / Original Prompt.** (verbatim, dated)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" (2026-11-30 — item 8's inventory: "Engine reference + asset plumbing — docs/engine-reference/godot/ (curated…), docs/AGENTS.md, ASSETS-INVENTORY.md, asset-download-guide, scripts/fetch_assets.sh")
- "review all open specs for specs which are more roadmap like and need splitting or refactoring into multiple specs and updating the roadmap file for" (2026-12-01 — the split order)

## 2. Not Included

- The curated engine reference — the sibling part's deliverable (recorded on #5); one spec per deliverable.
- Downloading any third-party assets now — the manifest and plumbing ship; acquisition executes when a content spec needs its assets.
- The tribal-property permission gate on Mohegan content — founding record #1 R-8 governs it; this part's license plumbing is for third-party engine/asset material.
- Any game content creation.
- The incorporation inventory's `asset-download-guide` surface — its substance is the per-asset manual-download guidance the fetch script's no-key/failed-asset summary emits (KDD-1/SC-1); a standalone guide surface is not carried.
- The incorporation inventory's `docs/AGENTS.md` surface — no requirement in this split's set carries it; the repo's agent documentation lives in the root AGENTS.md and the #6-delivered `.agents/` scaffolding. A future need re-files it.

## 3. Requirements

- **R-1.** An asset acquisition script SHALL exist adapting the reviewed `fetch_assets.sh` mechanics — manifest-driven itch.io downloads, `.env`-sourced token read at runtime (never stored in the repo), per-asset failure tolerance, output-dir argument.
- **R-2.** An asset manifest (the fetch script's input; schema shipped with the deliverable, entries added by later content specs — an empty manifest is valid), an assets-inventory doc, and an attribution discipline SHALL be enforced by a repo-local checker: every manifest entry SHALL carry an inventory row with source/license/contents, and every shipped `mukunum-akisuwok-mayuk/assets/` object SHALL carry an attribution row per the reviewed sibling pattern (`catacomb-paws/my-game/ATTRIBUTION.md`).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | With `.env` absent, the script warns about the missing credentials, completes the manifest run without aborting, reports every manifest asset's no-key status with its destination path and the manual-download note, creates its output dir, and exits 0 in bounded time | behavioral | run the script with `.env` absent over a scratch-copied manifest fixture carrying at least two schema-valid entries (the delivered manifest stays entry-free per R-2; the fixture is scratch, never committed); assert warning emitted, exit code 0, output dir exists, and the per-asset summary names every fixture asset with its destination path, its no-key status, and the manual-download note |
| SC-2 | The manifest–inventory/inventory–attribution checker reports agreement on the delivered manifest state and detects a seeded disagreement | behavioral | run the checker: agreement verdict on the delivered manifest; add a manifest entry without an inventory row → run → disagreement verdict; restore → agreement; seed a shipped `mukunum-akisuwok-mayuk/assets/` object without an attribution row → run → disagreement verdict; restore |
| SC-3 | No credential material exists in the repo: the script contains no literal token, and no `.env` is committed | structural | grep the script + repo for token literal / committed `.env` (`.gitignore` carries the exclusion) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #5 (umbrella, recomposed) | this spec is its acquisition part — seams recorded there | satisfied |
| Review of `catacomb-paws` reference plumbing | pattern source — its `catacomb-paws/scripts/fetch_assets.sh`, `catacomb-paws/docs/ASSETS-INVENTORY.md`, `catacomb-paws/my-game/ATTRIBUTION.md` — sibling-cited | satisfied (read live 2026-11-30) |
| itch.io API | the fetch script's download endpoint (`api/1/authors/{author}/items/{id}/download`) | satisfied (endpoint + failure-tolerance behavior read in `fetch_assets.sh`, live 2026-11-30) |
| #4 (game project baseline) | final shipping home of assets (`mukunum-akisuwok-mayuk/assets/`) — not needed for this deliverable | pending (not blocking) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-3 |
| R-2 | SC-2 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Reviewed fetch script | mechanics source | `catacomb-paws/scripts/fetch_assets.sh` | read live 2026-11-30: `.env` load, five hard-coded sequential asset downloads (no manifest construct, no loop — the manifest is this deliverable's NEW input mechanic per R-1/KDD-1), per-asset `|| true`, output-dir arg; executed live 2026-12-01 (no-key path): warn-then-abort at the unguarded token dereference under `set -euo pipefail`, exit 1 — the reviewed defect this part's KDD-2 deliberately diverges from |
| Reviewed inventory | pattern source | `catacomb-paws/docs/ASSETS-INVENTORY.md` | read live 2026-11-30 (source/license/contents rows; manual-download-note pattern) |
| Attribution pattern | pattern source | `catacomb-paws/my-game/ATTRIBUTION.md` | listed live 2026-11-30 |
| itch.io API | download endpoint | `api/1/authors/{author}/items/{id}/download` | read live 2026-11-30 in the reviewed script's request shape |
| Founding record | content-gate context | `mukunum-akisuwok-mayuk#1` R-8 | read live 2026-11-30 |

## 8. Cost Frame

- SC-1: one script run — seconds; skipping it leaves an acquisition tool that has never executed (broken-on-first-use risk).
- SC-2: two checker runs — seconds; skipping it ships the inventory/attribution invariant asserted rather than demonstrated.
- SC-3: greps — seconds; skipping it risks a credential leak (the one defect whose cost is unbounded).

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| `.env` present with a valid token | script downloads manifest assets per-asset-tolerantly; summary lists successes + failures | R-1 |
| A manifest asset requires purchase/permission | per-asset failure is reported with the manual-download instruction and note — this deliverable's per-asset note contract (the reviewed source's note was a single hard-coded keyed block, never per-asset); the manifest run completes | R-1 |
| An asset's license requires attribution strings the inventory lacks | the checker's disagreement verdict fails the deliverable until the row carries the license data | R-2 |
| The manifest grows (content specs add assets) | the checker's agreement verdict re-runs per addition; attribution rows required for shipped assets | R-2 |

## 10. Completion gate

Every success criterion (SC-1 … SC-3) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
