# [SPEC] Engine reference and asset acquisition plumbing

## 1. Intent and Executive Summary

**Problem Statement.** No curated engine reference and no asset-acquisition plumbing exist in this repo: engine facts would be re-researched every session, and asset sources, licenses, and attribution have no inventory — repeating per-session research and risking unattributed shipped assets.

**Root Cause / Motivation.** The repo is bare (#1). The sibling review (2026-11-30) found the reviewed repo's `docs/engine-reference/` (curated engine reference with a Godot subtree), a manifest-driven itch.io asset-fetch script (`scripts/fetch_assets.sh`: `.env`-sourced token, per-asset failure tolerance, output-dir argument), an assets-inventory doc (per-asset source/license/contents rows), and ATTRIBUTION discipline — and the developer ordered item 8 incorporated.

**Approach Chosen.** Adapt the reviewed structure: seed `docs/engine-reference/` with a Godot-only curated reference (this repo targets a single engine — the unity/unreal/gamemaker subtrees are not carried); adapt the fetch-script mechanics to this repo's asset manifest; adopt the inventory + ATTRIBUTION doc patterns.

**Alternatives Considered & Why Discarded.**
- *Carry all four engine subtrees (godot/unity/unreal/gamemaker) as reviewed* — discarded: this repo's work is Godot-only; dead subtrees are maintenance weight with no consumer in this repo's spec set.
- *No manifest; ad-hoc per-asset downloads* — discarded: the reviewed repo's working inventory proves the manifest discipline's value (license tracking + reproducible acquisition); ad-hoc work is what produced the inventory's corrective doc in the first place.
- *Token stored in repo config for CI convenience* — discarded: no secrets in output/code/commits (floor); the reviewed script's `.env`-at-runtime pattern keeps the token user-side and out of the store.

**Key Design Decisions.**
1. The fetch script reads its token from `.env` at runtime only if present, stays failure-tolerant per asset (a failed download never aborts the manifest run), and takes its output dir as an argument — mirroring the reviewed mechanics verbatim where reviewed behavior was verified.
2. The inventory is maintained at acquisition time: every manifest asset gets a source/license/contents row, and shipped (`my-game/`) assets carry attribution — the license-hygiene bar the founding record's content gates ride beside (tribal-property gate #1 R-8 governs Mohegan content separately).
3. No third-party assets are downloaded by this deliverable — plumbing only; content acquisition stages with the content specs that need it. Trade-off: the manifest ships before its first execution.

**User Intent / Original Prompt.** (all 2026-11-30, this session, verbatim)
- "review sibling repo `catacomb-paws` for godot tooling for use by the agent for development work. discuss."
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" — item 8 per the review's inventory: "Engine reference + asset plumbing — docs/engine-reference/godot/ (curated; unity/unreal/gamemaker siblings exist), docs/AGENTS.md, ASSETS-INVENTORY.md, asset-download-guide, scripts/fetch_assets.sh".

## 2. Not Included

- Downloading any third-party assets now — the manifest and plumbing ship; acquisition executes when a content spec needs its assets.
- The unity/unreal/gamemaker engine-reference subtrees — engine-mismatched for this repo.
- The tribal-property permission gate on Mohegan content — founding record #1 R-8 governs it; this spec's license plumbing is for third-party engine/asset material.
- Any game content creation.

## 3. Requirements

- **R-1.** A curated Godot engine reference SHALL exist under `docs/engine-reference/` — an entrypoint doc plus the topic-file set the reviewed sibling's godot subtree carries (VERSION, breaking-changes, current-best-practices, deprecated-apis, modules), each topic doc adapted to this repo's 4.7+ target — and the entrypoint's internal links resolving.
- **R-2.** An asset acquisition script SHALL exist adapting the reviewed `fetch_assets.sh` mechanics — manifest-driven itch.io downloads, `.env`-sourced token read at runtime (never stored in the repo), per-asset failure tolerance, output-dir argument.
- **R-3.** An asset manifest (the fetch script's input; schema shipped with the deliverable, entries added by later content specs — an empty manifest is valid), an assets-inventory doc, and an attribution discipline SHALL be enforced by a repo-local checker: every manifest entry SHALL carry an inventory row with source/license/contents, and every shipped `my-game/assets/` object SHALL carry an attribution row per the reviewed `my-game/ATTRIBUTION.md` pattern.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The entrypoint exists, its internal links resolve, and every required topic doc exists and states the engine-version target it documents | structural | link check over the entrypoint's link set; read each topic doc for its 4.7 target statement |
| SC-2 | The fetch script completes cleanly without credentials — warns about the missing `.env`, creates its output dir, reports the no-key download path, exits without hanging | behavioral | run the script with `.env` absent; verify warning + output dir created + bounded exit |
| SC-3 | The manifest–inventory/inventory–attribution checker reports agreement on the delivered manifest state and detects a seeded disagreement | behavioral | run the checker: agreement verdict on the delivered manifest; add a manifest entry without an inventory row → run → disagreement verdict; restore → agreement; seed a shipped `my-game/assets/` object without an attribution row → run → disagreement verdict; restore |
| SC-4 | No credential material exists in the repo: the script contains no literal token, and no `.env` is committed | structural | grep the script + repo for token literal / committed `.env` (`.gitignore` carries the exclusion) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Review of `catacomb-paws` reference plumbing | pattern source — `scripts/fetch_assets.sh`, `docs/ASSETS-INVENTORY.md`, `docs/engine-reference/`, `my-game/ATTRIBUTION.md` | satisfied (read live 2026-11-30) |
| itch.io API | the fetch script's download endpoint (`api/1/authors/{author}/items/{id}/download`) | satisfied (endpoint + failure-tolerance behavior read in `fetch_assets.sh`, live 2026-11-30) |
| #4 (game project baseline) | final shipping home of assets (`my-game/assets/`) — not needed for this deliverable | pending (not blocking) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-4 |
| R-3 | SC-3 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Reviewed fetch script | mechanics source | `catacomb-paws/scripts/fetch_assets.sh` | read live 2026-11-30: `.env` load, five-asset manifest loop, per-asset `|| true`, output-dir arg, no-key path |
| Reviewed inventory | pattern source | `catacomb-paws/docs/ASSETS-INVENTORY.md` | read live 2026-11-30 (source/license/contents rows; manual-download-note pattern) |
| Reviewed reference structure | structure source | `catacomb-paws/docs/engine-reference/` | `ls` live 2026-11-30 (`README.md` + gamemaker/godot/unity/unreal) |
| Attribution pattern | pattern source | `catacomb-paws/my-game/ATTRIBUTION.md` | listed live 2026-11-30 |
| Founding record | content-gate context | `mukunum-akisuwok-mayuk#1` R-8 | read live 2026-11-30 |

## 8. Cost Frame

- SC-1: one link sweep + a topic-doc read — minutes; skipping it ships a reference whose dead links and stub topics send every future session re-researching.
- SC-2: one script run — seconds; skipping it leaves an acquisition tool that has never executed (broken-on-first-use risk).
- SC-3: two checker runs — seconds; skipping it ships the inventory/attribution invariant asserted rather than demonstrated.
- SC-4: greps — seconds; skipping it risks a credential leak (the one defect whose cost is unbounded).

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| `.env` present with a valid token | script downloads manifest assets per-asset-tolerantly; summary lists successes + failures | R-2 |
| A manifest asset requires purchase/permission | per-asset failure is reported with the manual-download instruction (reviewed behavior); the manifest run completes | R-2 |
| An asset's license requires attribution strings the inventory lacks | the checker's disagreement verdict fails the deliverable until the row carries the license data | R-3 |
| The manifest grows (content specs add assets) | the checker's agreement verdict re-runs per addition; attribution rows required for shipped assets | R-3 |

## 10. Completion gate

Every success criterion (SC-1 … SC-4) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
