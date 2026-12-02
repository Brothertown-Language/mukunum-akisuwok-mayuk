# [SPEC] Game-folder naming default — rename my-game to the game's name across this repo's surfaces

## 1. Intent and Executive Summary

**Problem Statement.** The game project folder is named `my-game/` across this repo's spec surfaces — an inherited placeholder: the reviewed sibling `catacomb-paws`'s folder name (its own `launch.sh` hard-codes `PROJECT_DIR="$SCRIPT_DIR/my-game"`), which is also the Godot documentation's stock example name. It rode inside the reviewed layout mirror un-isolated as a decision; the developer ruled the game folder must reflect the name of the game.

**Root Cause / Motivation.** The 2026-11-30 review incorporation carried the sibling's layout wholesale (#4's Key Design Decision 1), and the folder name rode along with the structure — no card governs project-folder naming, and the validators verified the carried facts against the sibling without ever weighing the name itself (an intent-decidable judgment outside their criteria set). The developer's naming probes (2026-12-02: the reason question, the "lame" verdict, the cargo-cult challenge) surfaced the gap; the ruling converts it to a standing default.

**Approach Chosen.** Establish the default and update every referencing live surface in place: the game folder is named `mukunum-akisuwok-mayuk/` — the game's canonical identifier (the repo name; founding record #1's title form "the Modern Mohegan numbers maze (mukunum-akisuwok-mayuk)") — and the five open path-contract records (#4, #9, #3, #11, #14) have their path references and instrument surfaces amended in place, #4's title re-worded, and `ROADMAP.md` re-extracted. Closed records keep their historical text; every `catacomb-paws/my-game/...` sibling citation survives as history — it names a different repo's real structure. Nothing is implemented yet: the rename is record-and-documentation work with zero migration.

**Alternatives Considered & Why Discarded.**
- *Keep `my-game/`* — discarded on the developer's naming rule: it is a placeholder the developer never chose, and the ruling makes the game's name the standing default.
- *A generic name (`game/`, `project/`)* — discarded: still not the game's name; the ruling requires the name to reflect the game.
- *Title-case or underscored forms of the canonical name* — discarded: the canonical identifier form is already established by the repo name and the store's own usage (`mukunum-akisuwok-mayuk`); inventing a second filesystem form splits the identity.

**Key Design Decisions.**
1. The canonical folder string is `mukunum-akisuwok-mayuk` — the game's identifier form, traceable to the repo name and #1's title. Trade-off: the folder echoes the repo name — deliberate: the standing default demands the name reflect the game unambiguously.
2. The default is standing: future game-facing surfaces derive their folder from the game's name; placeholder names are excluded from game surfaces in this repo. Trade-off: adopting the second game (if ever) means its folder reflects that game's name under the same rule.
3. Closed records are history: #2, #6, #8 keep their pre-rename text (their references describe a retired plan, not a live surface). Trade-off: a historical read shows the old name beside the renamed live surfaces — that is what historical accuracy costs.
4. Zero migration: no game files exist (trunk has no game folder), so the rename touches records and `ROADMAP.md` only; the unimplemented baseline (#4) lands its folder directly under the standing name. Trade-off: none — this is the cheapest moment the rename will ever have.
5. The sibling is a different game: `catacomb-paws/my-game/...` citations are preserved byte-for-byte as historical review citations; the sibling is never touched. Trade-off: the phrase `my-game` appears within sibling-prefixed citations inside records whose own surfaces are renamed — the sweep instrument distinguishes them by prefix.

**User Intent / Original Prompt.** (all 2026-12-02, this session, verbatim)
- "is there any reason the default subfolder for the code named 'my-game'?"
- "this looks a bit lame"
- "so you cargo culted in violation of the deck?"
- "the game folder should reflect the name of the game. this needs to be the default. add a spec to update the appropriate files in this root repo."
- "revise specs as needed also"

## 2. Not Included

- The sibling repo `catacomb-paws` — read-only reference for a different game; its folder name is its own.
- The closed records' historical text (#2, #6, #8) — history stays history (DD-3).
- Any code migration — no game files exist (DD-4); the baseline #4 is unimplemented.
- #15 — its record carries no folder-name reference.
- #9's "(part of #2)" title form — membership history referencing the closed umbrella, outside this name change's scope.

## 3. Requirements

- **R-1.** The project's game folder SHALL be named `mukunum-akisuwok-mayuk/` — reflecting the game's canonical name — and this naming SHALL be the standing default for the project's game-facing surfaces in this repo; generic placeholder names (`my-game` et al.) SHALL NOT name game surfaces.
- **R-2.** Every referencing live surface in this root repo SHALL carry the standing name, amended in place with recorded semantics preserved — the five open path-contract records (#4, #9, #3, #11, #14: path references, titles where they name the folder, instrument wordings: the launcher's `--path` target, the harness's addons location, the port's landing project, the acquisition output home) and `ROADMAP.md`'s extracted rows. Semantics are preserved by attribution: reviewed-source sentences name the sibling; this repo's surfaces carry the standing name — no sentence may co-occur the standing name with review-sourcing language.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Zero live references to the placeholder name across the governed records and the roadmap; the standing name present at every instrument site | structural | scripted sweep over exactly the five governed records (#4, #9, #3, #11, #14) plus `ROADMAP.md` — this record is definitionally outside (its subject is the retired name), and its own `ROADMAP.md` filing row is excluded (that row exists to name the retirement and is mandated by SC-4 to derive from the title that carries it): grep `my-game` excluding `catacomb-paws/`-prefixed sibling citations — zero; grep `mukunum-akisuwok-mayuk/` at each previously-`my-game` instrument site (#4 project root, #9 `--path`, #3 addons, #11 landing, #14 output home) — present |
| SC-2 | Sibling citations preserved: every `catacomb-paws/my-game/` occurrence captured pre-rename survives the rename unchanged in count and content; the set may grow only by attribution restorations — extra sibling-prefixed lines whose sentence cites the sibling in review context (contains the `catacomb-paws` slug and a review-sourcing word) — which is exactly the remediation shape the five corrupted sibling-context sites took | structural | scripted compare: the sibling-prefixed occurrence set (file, line, text) captured pre-rename equals the set post-rename; post-set minus captured set permitted only where each extra line's sentence contains the `catacomb-paws` slug and a review-sourcing word |
| SC-3 | Closed records untouched: #2, #6, #8 records' `spec.md` content byte-identical to pre-rename | structural | recorded pre-rename copies compared byte-exact post-rename (byte-exactness is legitimate here: identity/preservation of unamended history is the stated requirement) |
| SC-4 | The roadmap extraction is current: every amended record's `ROADMAP.md` row derives from its amended title, per #12's derivation rule | structural | scripted: each retitled/amended record's row equals its title minus the `[SPEC] ` prefix (#4's retitled row; #18's own filing row) |
| SC-5 | No corrupted sibling-attribution: a review-sourcing sentence that names the standing name without naming the sibling is the corruption shape — flagged and absent | structural | scripted sentence-level sweep: across #4, #9, #3, #11, #14 — split on sentence boundaries; flag any sentence containing `mukunum-akisuwok-mayuk/` AND a review-sourcing word (`reviewed`, `review evidence`, `pattern source`, `review inventory`, `reviewed pattern`, `review's inventory`) AND NOT the `catacomb-paws` slug — zero (the sibling-named sentences passing are legitimate: citing the sibling as the reviewed source while landing on our surfaces); `catacomb-paws/`-prefixed paths pass |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #1 (founding record) | the canonical game name the folder reflects (title form) | satisfied (closed) |
| #12 (ROADMAP specification) | the extraction rule SC-4 re-runs and whose evergreen rule carries this filing's row | satisfied (closed) |
| Open records #4, #9, #3, #11, #14 | the surfaces R-2 amends | satisfied (read live 2026-12-02: reference counts 13, 12, 9, 5, 7) |
| Closed records #2, #6, #8 | the historical records the rename must not touch | satisfied (read live 2026-12-02) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-1, SC-2, SC-3, SC-4, SC-5 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Review incorporation record | the layout-mirror provenance | #4 Key Design Decision 1 | read live 2026-12-02 (the carry named here was recorded there) |
| Sibling launcher + fetch script | the placeholder's provenance in the reviewed repo | `catacomb-paws/launch.sh:5` (`PROJECT_DIR="$SCRIPT_DIR/my-game"`), `catacomb-paws/scripts/fetch_assets.sh` | read live 2026-12-02 |
| Founding record | the canonical game name | `mukunum-akisuwok-mayuk#1` title form ("the Modern Mohegan numbers maze (mukunum-akisuwok-mayuk)") | read live 2026-12-02 |
| Godot documentation convention | the stock-example name (secondary provenance) | the Godot docs' example naming | developer-stated context (2026-12-02); not load-bearing beyond motivation |
| Store reference counts | the amendment's surface inventory | `.issues/{4,9,3,11,14}/spec.md`, `.issues/{2,6,8}/spec.md` | grepped live 2026-12-02 (counts 13, 12, 9, 5, 7; 6, 1, 7) |

## 8. Cost Frame

- SC-1: one scripted sweep — seconds; skipping it ships a half-renamed contract set in which launcher, harness, port, and acquisition instruments still aim at a folder the ruling retired — every future game-facing file lands in the wrong name.
- SC-2: one scripted compare — seconds; skipping it risks silently rewriting the sibling citations that anchor the review provenance.
- SC-3: one byte compare — seconds; skipping it lets history get rewritten (the one defect whose cost is silent confusion later).
- SC-4: one scripted per-row check — seconds; skipping it leaves the roadmap rows stale against their amended titles.
- SC-5: one scripted sentence sweep — seconds; skipping it lets a "reviewed" sentence assert our name over the sibling's files — a fabricated provenance claim the lexical greps all pass.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A record's `my-game` occurrence sits inside a sibling citation (`catacomb-paws/my-game/...`) | the citation survives verbatim — it names the sibling's real structure, not this repo's surface | R-2's sibling-citation preservation; SC-1's prefix exclusion |
| An occurrence names this repo's surface inside a historical/closed record | it stays verbatim — closed records are history | R-2's closed-record exemption; SC-3 |
| A future content spec is filed before #4 implements | its surfaces name the standing folder directly (the default is standing from this record forward) | R-1's standing clause |
| The developer later refines the name (wording, casing) | an amendment to this record's R-1 string under the revision discipline — the standing-default rule stays | R-1 |

## 10. Completion gate

Every success criterion (SC-1 … SC-5) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
