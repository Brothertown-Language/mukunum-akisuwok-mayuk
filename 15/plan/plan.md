# Plan — Curated Godot engine reference (mukunum-akisuwok-mayuk#15)

## 1. Goal

Implement the validated spec (`.issues/15/spec.md`, R-1, SC-1): seed
`docs/engine-reference/` with the Godot-only curated engine reference — an
entrypoint doc plus the topic-file set the reviewed sibling's godot subtree
carries (VERSION, breaking-changes, current-best-practices, deprecated-apis,
and the modules set), each topic doc stating this repo's 4.7+ engine-version
target and carrying its topic's substance per the reviewed counterpart's
outline, as original curation citing upstream sources. One SC governs the
deliverable; the item below implements it whole. The plan is the ticket's
implementation-stage surface; the pipeline's PR gate closes the cycle (human
merge).

## 2. Execution surface

- Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session-init
  rooted). Branch `feature/15-engine-reference` off the verified trunk tip;
  trunk freshness (local `main` vs `origin/main`) and the base tip are
  verified live at branch creation per the branch card. Provisionally:
  local `main` at `66e9662`
  (merge of #38); no registered submodules — `.gitmodules` defines none
  (`git submodule status` on this tree exits 128, `fatal: no submodule
  mapping found in .gitmodules for path '.issues'`, on the unregistered
  `.issues` gitlink; zero registered submodule entries is the operative
  fact). The live
  verification at creation governs.
- Landing surface: `docs/engine-reference/` — repo-root documentation, plain
  markdown; not engine-owned game-project files, so the gdmcp authoring
  mandate does not govern these paths.
- Structure source (read-only): the reviewed sibling checkout verified live
  this session at `/home/muksihs/git/catacomb-paws`
  (session-bound fact; its `docs/engine-reference/` carries the reviewed
  structure — `README.md` plus the `godot/` subtree: `VERSION.md`,
  `breaking-changes.md`, `current-best-practices.md`, `deprecated-apis.md`,
  `modules/*.md` ×8). Those files are the outline source; the sibling is
  never written to.
- Fact source: live Godot 4.7 upstream documentation
  (docs.godotengine.org 4.7 migration/changelog/release paths) — consulted
  live at authoring per the spec's §5/§7 dependencies (KDD-3: original
  curation citing upstream sources). The reviewed sibling's topic facts are
  a 4.6-era snapshot (verified 2026-02-12); they carry into the timeline
  facts' history and never stand in for 4.7's delta.
- Engine: no engine interaction — this change touches no game-project file;
  the vendored binary and the gdUnit runner are out of scope for its items.
- Store record: `.issues/15/` (its `issues-data` worktree); instrument
  evidence writes under `.issues/15/evidence/` via `local-issues
  sync-file`/`sync`.
- Scratch workspace: `/tmp/opencode/` (pre-created, approved).

## 3. Items — one item per success criterion

**Item 1 — the curated Godot 4.7+ engine reference (SC-1).**

- **Deliverable**: `docs/engine-reference/` holding, for this single-engine
  repo, the README entrypoint plus the reviewed godot subtree's topic-file
  set at the entrypoint's own level (the engine subdirectory collapses —
  Godot-only): `README.md`, `VERSION.md`, `breaking-changes.md`,
  `deprecated-apis.md`, `current-best-practices.md`, and `modules/` with the
  eight reviewed subsystem docs (animation, audio, input, navigation,
  networking, physics, rendering, ui). Each topic doc states the engine
  version it documents (4.7+) per KDD-2, carries a "Last verified" date
  (the authoring date of each pass), keeps module docs inside the entrypoint's
  ≤150-line budget,
  and carries its topic's substance — its outline covering each substance
  area of its reviewed counterpart with prose under every outlined area:
  README (why the reference exists — model knowledge-cutoff rationale,
  structure, how agents consume it, maintenance rules); VERSION (the
  version table incl. the repo's pin `4.7.stable` per the tri-point record
  at `docs/godotengine-directory.md`, knowledge-gap warning, post-cutoff
  timeline, verified sources); breaking-changes (per-version-transition
  change tables at risk levels — history carried from the reviewed fact set,
  plus the researched 4.6→4.7 delta from live upstream sources);
  deprecated-apis (replacement lookup tables — classes, methods/properties,
  patterns); current-best-practices (version-tagged practices with code
  examples); each module doc (what changed beyond the cutoff, current API
  patterns, common mistakes). Facts are original curation citing upstream
  sources (KDD-3); the facts researched live for 4.7 travel from the
  research dispatch into this authoring step. A committed fact-check
  instrument `scripts/check_engine_reference.py` (root-agnostic, following
  the repo's committed-checker precedent `scripts/check_migration_doc.py`)
  implements the SC-1 link check and the structural topic checks: entrypoint
  link-target resolution, every required topic doc present, per-topic
  engine-version-target statement present, and prose present under every
  outlined area (a stub fails). The script is the committed vehicle of
  SC-1's structural instrument surfaces — a prerequisite of the SC-1
  instrument itself, not an additional deliverable of R-1 (R-1's affected
  surface stays `docs/engine-reference/`; the script exists so the SC-1
  instrument, its PR re-run, and the KDD-2 sweep events all run the same
  executable check). Evidence lands under `.issues/15/evidence/`.
- **RED**: the SC-1 instrument fails against the pre-state — the entrypoint
  does not exist (`docs/engine-reference/` absent), no topic doc states a
  4.7+ target, and the outline-substance coverage has nothing to verify
  against (fact: the directory does not exist in the working tree).
- **GREEN**: (1) a live research pass on Godot 4.7 upstream sources — the
  4.7 release date and the 4.6→4.7 breaking/deprecation/best-practice delta,
  cited to their upstream URLs — feeding the fact set; (2) the reference
  tree authored per the deliverable above, adapted to this repo's 4.7+
  target with the sibling's outlines covered; (3) the committed instrument
  implemented; (4) the instrument executed over the authored tree and the
  per-topic substance-area comparison (each doc's outline vs its reviewed
  counterpart's substance areas, prose under every area) recorded at
  `.issues/15/evidence/`.
- **Tier marks**: no test files are authored. The committed instrument is a
  fact-check script, marked `Tier: regression` in its docstring per the
  repo's committed-instrument precedent — it runs on demand (cycle time,
  PR check, version-bump sweeps per KDD-2), never as a default-run test
  suite. Scratch link checks stay out of test files (ephemeral).
- **Instrument**: `python3 scripts/check_engine_reference.py` — exit 0 over
  the authored tree (links resolve, topic docs present, 4.7+ target
  statements present, prose under every outlined area); plus the recorded
  per-topic substance-area comparison evidence. The instrument's per-topic
  checks are mechanical structure checks; the substance-area coverage
  comparison against the reviewed counterparts is a read instrument recorded
  as evidence — SC-1's own two-part instrument.

## 4. Dependency order

Item 1 is the sole item; its internal sequence orders to the RED/GREEN
chain: research (facts exist before prose claims them) → authoring (the
outline substance covers the counterpart before the instrument measures it)
→ instrument implementation along with the tree → instrument execution and
evidence recording (the tree exists before the check runs). Nothing cycles:
every step's input precedes it.

## 5. Traceability

| Item | SC | R |
|---|---|---|
| Item 1 — the curated Godot 4.7+ engine reference | SC-1 | R-1 |

Every SC is covered (SC-1 → item 1); every item traces to an SC (item 1 →
SC-1). No orphan in either direction.

## 6. Verification summary

- No authored tests exist. The plan's verification rests on: (a) the
  committed fact-check instrument `scripts/check_engine_reference.py`
  (`Tier: regression`, on demand); (b) recorded read evidence — the
  per-topic substance-area comparison at `.issues/15/evidence/`; (c) the
  research dispatch's recorded findings carrying upstream source URLs for
  the 4.7 delta claims (KDD-3).
- Cycle time: the instrument runs over the authored tree and its output plus
  the comparison evidence record at `.issues/15/evidence/` before the
  implementation claim. PR-check time: the instrument re-runs over the
  branch state (structural gate). Sweep events (an #8 environment version
  bump): the instrument + the per-topic version statements' sweep per KDD-2
  and the spec's edge-case table.

## 7. Status boundary

No status fields, completion markers, or progress indicators appear in this
plan; implementation state lives in the pipeline, and the issue's validation
record (`.issues/15/audit/`) owns measured loop history.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
