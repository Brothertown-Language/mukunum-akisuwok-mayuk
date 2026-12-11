# Plan — #71: Godot 4.8-stable environment upgrade

## Goal

Implements `mukunum-akisuwok-mayuk#71`'s spec (validated PASS, 2026-12-10):
the environment's engine pin moves from Godot 4.7-stable to 4.8-stable —
`scripts/provision-godot.sh`'s pin constants and the executed provisioning of
the 4.8-stable vendored binary, every referencing script, and
`project.godot`'s features row (engine-owned, gdmcp route) — a
documentation sweep restating every repo-owned engine-version surface as 4.8
with the curated engine-reference tree carrying the 4.7→4.8 delta from live
upstream sources, the check instruments moved with the sweep, and the
post-flight remediation survey whose detected app-code problems become filed
remediation tickets (zero findings is a recorded disposition). Surfaces:
`scripts/`, `launch.sh`, `mukunum-akisuwok-mayuk/project.godot`,
`docs/` (directory doc, engine-reference tree, migration roadmap),
`ROADMAP.md`, the AGENTS.md version-statement rows, `.godotengine/AGENTS.md`,
and the `.issues/` store (evidence + tickets).

## Execution surface

- **Repository**: workspace root is the parent repo (`owner:
  Brothertown-Language`, repo `mukunum-akisuwok-mayuk`, GitHub, remote
  `origin`); all work binds to the session's `project_root`; no submodules.
- **Branch**: `feature/71-godot-4.8-upgrade`, cut from the trunk tip verified
  live at implementation start (`git-workflow-branch` discipline; the branch
  exists before the first file modification). One branch, one PR; `Closes
  #71` at PR time; per-item commits squash to one commit at PR prep.
- **Environment facts**: the vendored 4.7-stable binary currently at
  `.godotengine/Godot_v4.7-stable_linux.x86_64`; `gdmcp` v1.0.8 at
  `.tools/gdmcp/bin/gdmcp` (invoked from the workspace root; connects only
  while the editor session from `./launch.sh` runs under Xvfb); the engine
  console is checked for compile/runtime errors after every authoring batch
  (the #46 edit-verification ruling — `success: true` with empty output is a
  failed call). Test runs: `bash scripts/run-tests.sh` from the workspace
  root. The committed runner captures its own audio; engine/launcher sessions
  route per the Test-audio capture SOP (private sink + `pw-record`, the
  three-legged verification, the session WAV dispositioned with the
  session's evidence).
- **Issue-store note**: the `.issues` gitlink records the store's commit at
  each parent commit; store commits produced by this cycle's plan/evidence
  updates ride the branch's work commits (include disposition; the #47
  precedent).

## Items

Daisy-chained — item N's completion is item N+1's RED precondition. Each
item is one concern, independently verifiable, committable, and revertable.
**Pre-bump ordering (spec R-8(a)/KDD-4):** the baseline suite run of Item
12's leg (a) executes on the intact 4.7 environment **before** Item 1's pin
constants move — it re-runs the committed runner and retains its report as
the survey's comparison record before the pin changes.

### Item 1 — the pin constants

- **Deliverable**: `scripts/provision-godot.sh` pins 4.8-stable —
  `GODOT_VER="4.8-stable"` (binary filename, download URL, and version-check
  pattern follow), with the script's header comment restated.
- **RED**: the script's constants read `4.7-stable` / `Godot_v4.7-stable_linux.x86_64`
  and the check pattern matches `^4\.7\.stable` — the 4.8 pin the spec
  requires is absent.
- **GREEN**: the constants become the 4.8-stable forms (URL via the release
  tag `4.8-stable`; version grep `^4\.8\.stable(\.|$)`).
- **Tier marks**: authors no tests — instrument class: fact checks (greps),
  recorded at the evidence store.
- **Instrument**: grep the pinned constants; `grep -c 4\.7 scripts/provision-godot.sh`
  returns zero hits (SC-1).

### Item 2 — the executed provisioning

- **Deliverable**: an executed `bash scripts/provision-godot.sh` run that
  downloads the 4.8-stable editor zip and installs a healthy binary at
  `.godotengine/Godot_v4.8-stable_linux.x86_64` (the idempotent
  mismatch-replace path removes the 4.7 binary).
- **RED**: the provisioned binary is absent (the script has not executed
  under the 4.8 constants; the workspace holds only the 4.7 binary).
- **GREEN**: the run completes with the `godot: provisioned` line and
  `"$GODOT_EXE" --version` reports `4.8.stable...`.
- **Tier marks**: authors no tests — instrument class: recorded executed
  output at the evidence store.
- **Instrument**: execute the script; run the binary's `--version`; observe
  `4.8.stable` (SC-2).

### Item 3 — the referencing scripts

- **Deliverable**: every script referencing the vendored binary path carries
  the 4.8 filename — `scripts/run-tests.sh` (`GODOT_BIN` and its header
  comment) and `launch.sh` (`GODOT_BIN`), plus any further hit a repo-wide
  grep names at implementation time.
- **RED**: `grep -rn "Godot_v4\.7-stable" $(git ls-files)` finds hits in the
  referencing scripts.
- **GREEN**: the `GODOT_BIN` constants re-point to
  `Godot_v4.8-stable_linux.x86_64`; comments restated.
- **Tier marks**: authors no tests — instrument class: fact checks.
- **Instrument**: the SC-3 exhaustively-swept grep — zero `Godot_v4\.7-stable`
  hits in tracked files outside the exception classes; the 4.8 filename
  present in both scripts.

### Item 4 — project features row (gdmcp route)

- **Deliverable**: `mukunum-akisuwok-mayuk/project.godot`'s
  `config/features` row carries `["4.8"]`, edited through `gdmcp` against
  the live 4.8 editor session.
- **RED**: the row reads `PackedStringArray("4.7", ...)` under the 4.8
  binary — the engine-generation declaration trails.
- **GREEN**: the gdmcp project-setting edit carries `4.8` (with the editor
  receipt verified non-empty; the engine console checked after the batch) —
  the gdmcp route is the mandatory authoring step for this deliverable; any
  row churn the 4.8 boot later produces rides the regeneration rule as a
  disposition, not as an authoring route.
- **Tier marks**: authors no tests — instrument class: recorded gdmcp
  receipts + fact checks.
- **Instrument**: grep the features row; the authoring-route record states
  the gdmcp tool call used (SC-4). Any row churn the 4.8 boot produces is
  engine-regenerated state — dispositioned per the project AGENTS.md
  regeneration rule, never an authoring route for the deliverable.

### Item 5 — the engine-reference delta content

- **Deliverable**: the curated tree carries the 4.7→4.8 delta —
  `docs/engine-reference/VERSION.md` (the lineage row
  `| 4.8 | 2026-12-10 |`, the header-block current-stable statement, the
  point-releases line restating 4.7.1/4.7.2 as delivered lineage with no
  current attachment to 4.7.x, the knowledge-gap window naming 4.8);
  `breaking-changes.md` and `deprecated-apis.md` gain 4.7→4.8 sections
  citing the live migration-guide URL and dated verification; every
  research-card-mapped topic doc carries its mapped delta items with the
  Last-verified row refreshed to the sweep's date. Content derives from the
  store research card `godot-48-upgrade-20261210.yaml` (whose delta facts
  were fetched live) and, where the implementation refines the
  `repo_surface_mapping` touching-set, from the same live sources.
- **RED**: `grep -n "^\| 4\.8 \| 2026-12-10" docs/engine-reference/VERSION.md`
  is empty, etc. — the mapped delta items are absent.
- **GREEN**: the edits above land as dated, cited content.
- **Tier marks**: authors no tests — instrument class: fact checks (greps).
- **Instrument**: SC-8's per-item greps over the specific sub-deliverables,
  outputs recorded at the evidence store.

### Item 6 — the check-instrument currency

- **Deliverable**: `scripts/check_engine_reference.py` carries
  `VERSION_TOKEN = "4.8"` and its header statement restated.
- **RED**: the token reads the stale `"4.7"` value; at Item 6's position the
  full check also fails mid-sweep (the documentation sweep, Items 7–8, has
  not executed — Item 6's own RED evidence is that failing state recorded).
  This item's verifiable deliverable is the token change alone; the **pass
  runs execute solely as Item 9's verification**.
- **GREEN**: the token is `4.8` and the header statement is restated.
- **Tier marks**: authors no tests — instrument class: fact checks (reads).
- **Instrument**: read the token and header; record the token state (SC-9's
  criterion completes at Item 9, as does SC-10's).

### Item 7 — the documentation sweep statements

- **Deliverable**: every repo-owned surface stating the engine version or
  pin states 4.8 — the enumerated R-4 set:
  `docs/godotengine-directory.md` (pin tables, download source,
  version-pinning and failure-path text), `docs/migration/roadmap.md`,
  `ROADMAP.md`, `.godotengine/AGENTS.md`, and the version-statement rows of
  AGENTS.md (root), `mukunum-akisuwok-mayuk/AGENTS.md`, `docs/AGENTS.md`,
  `scripts/AGENTS.md` — plus any further surface Item 8's exhaustive sweep
  names (including each `docs/engine-reference/` topic/module doc's header
  version statement and Last-verified date, which Item 5 touched). Historical
  references (dated lineage, point-release rows, delivered-ticket titles,
  dated citations) stay as history.
- **RED**: per-file greps over the set find the operative rows carrying the
  4.7 generation.
- **GREEN**: the operative current-state rows carry
  `4.8`/`4.8-stable`/`4.8+`/`("4.8"` per their class.
- **Tier marks**: authors no tests — instrument class: fact checks (greps).
- **Instrument**: SC-7's per-file greps, outputs recorded.

### Item 8 — the exhaustive stale-statement sweep

- **Deliverable**: the SC-6 sweep executed over ALL tracked files — binary
  media excluded by file type; the Not Included exclusions (vendored upstream
  addon content, `.tools/`) never sweep targets; every hit adjudicated into:
  a swept exclusion, an enumerated exception class (dated lineage/
  point-release/migration-guide-history/citation rows, delivered-ticket
  titles), a non-statement adjudication (recorded ground), or
  stale-statement-FAIL — with every FAIL remediated in the same flow (the
  remediation edits route back through Items 7/5's surfaces) and the
  sweep re-run.
- **RED**: the sweep's hit list carries at least one undisposed stale
  statement at execution.
- **GREEN**: every hit disposed; zero FAIL dispositions remain.
- **Tier marks**: authors no tests — instrument class: recorded sweep
  execution + adjudication table at the evidence store.
- **Instrument**: SC-6's exhaustive tracked-file sweep procedure, its output
  and the disposition table recorded.


### Item 9 — the instruments + import state verified

- **Deliverable**: the executed instrument passes of Items 6's GREEN
  recorded — the full structural check over the swept tree and the
  migration-doc check — plus the runner's isolated-copy import pass executed
  clean under the 4.8 binary (its exit state and loud-failure-line absence
  recorded).
- **RED**: at this point in the daisy chain the sweep is complete, so the
  instruments can pass — RED was stated at Item 6.
- **GREEN**: both checks exit 0; the runner's import pass is clean.
- **Tier marks**: authors no tests — instrument class: recorded executed
  output.
- **Instrument**: the check runs' recorded output (SC-9, SC-10); the
  runner's import-pass exit state (SC-5's import leg).

### Item 10 — the launcher boot + gdmcp connection

- **Deliverable**: `bash scripts/provision-godot.sh` fresh (idempotent
  no-op), then `./launch.sh` boots the 4.8-stable editor under Xvfb with the
  `gdmcp` CLI connecting; the engine console read for compile/runtime errors
  attributable to the project's own sources (SC-5's boot-console leg — each
  error-class hit adjudicated and recorded). The session-routed audio
  capture runs for the engine session per the SOP.
- **RED**: with the 4.7-editor-era state already left by Items 1–4, the boot
  under the 4.8 binary with a `4.8` features row has not yet been witnessed.
- **GREEN**: the launcher's reachability line, a successful gdmcp tool-call
  probe, and the console read recorded; the editor stopped at the end of
  engine work (lifecycle SOP).
- **Tier marks**: authors no tests — instrument class: recorded executed
  output.
- **Instrument**: the boot log + gdmcp probe receipt + console adjudication
  (SC-11, SC-5) recorded at the evidence store.

### Item 11 — the 4.8 suite run

- **Deliverable**: a full committed-runner suite run on the 4.8 binary.
- **RED**: no runner report yet exists whose run was served by the 4.8
  binary (the baseline in Item 12's leg (a) was 4.7-served).
- **GREEN**: the run completes green, producing its `reports/report_N/`
  report and `audio_capture.wav` through the runner's route.
- **Tier marks**: the suite itself is the committed runner's authored tests —
  no new tests authored. Instrument class: recorded executed run.
- **Instrument**: the run's exit state + fresh report contents (SC-12).

### Item 12 — the post-flight survey

- **Deliverable**: the survey's execution and its disposition record —
  leg (a) the pre-bump baseline suite run on the intact 4.7 environment
  (retained with its pre-bump provenance; executes before Item 1 per the
  pre-bump ordering above); the remaining legs after Item 11: (b) the
  headless import pass (Item 9's record), (c) the 4.8 suite (Item 11's
  record), (d) the boot + main-scene play session through the gdmcp route
  under Xvfb with the console read (Item 10's record, extended with a
  `main_menu` main-scene play per the developer-review app-run SOP), (e) the
  migration-derived static scan of the app sources (`.gd`/`.tscn`/`.tres`)
  for 4.8-removed/renamed API surface (scan candidates from the research
  card's delta: each hit verified against the migration-guide delta before
  filing per KDD-3). The disposition record names each surface with its
  executed-output location and its comparison against the baseline record.
- **RED**: no survey disposition record exists.
- **GREEN**: the record lands at the issue's evidence store, naming every
  surface, and every detected-and-verified problem is dispatched to Item 13.
- **Tier marks**: authors no tests — instrument class: recorded executed
  outputs (the named legs' own records).
- **Instrument**: SC-13's cross-check — each named surface's output exists,
  the baseline ordering is in the evidence trail.

### Item 13 — remediation ticketing

- **Deliverable**: for every problem Item 12's record detects: a typed
  remediation ticket in the store (defect-class or `[BITROT]`-class), carrying
  its evidence, its classification against the pre-upgrade baseline, and its
  remediation scope — filed through the store tooling with remote sync; OR
  the record's zero-findings outcome stands with its executed evidence
  (KDD-5) and this item's deliverable records that disposition.
- **RED**: the item executes zero-finding-agnostic — RED is Item 12's
  finding set unmapped.
- **GREEN**: the disposition record maps its finding set completely: each
  recorded problem's ticket number resolves, or the zero-findings outcome is
  recorded with the executed evidence.
- **Tier marks**: authors no tests — instrument class: the store-tooling
  filings' receipts.
- **Instrument**: SC-14's cross-check of the record's finding set against
  the store's `{N}/` records and the remote tracker.

## Dependency order

Pre-bump baseline (Item 12 leg (a)) → Item 1 (pin constants) → Item 2
(provisioning; needs Item 1's URL) → Item 3 (referencing scripts) → Item 4
(features row through the live 4.8 editor) → Item 5 (reference delta
content) → Item 6 (instrument token; the pass runs at Item 9) → Item 7
(sweep statements) → Item 8 (exhaustive sweep adjudication; FAILs route
through Items 7/5) → Item 9 (instruments + import pass) → Item 10
(boot + probe) → Item 11 (suite run) → Item 12 (survey record) → Item 13
(ticket filings). Items 5–8 are content work orderable as stated; Item 8's
sweep adjudication closes before Item 9's instrument pass so the checks run
over the final tree. The editor session needed for Item 4 is provided by the
launcher whose binary Item 2 provisioned.

## Traceability

| Item | SC(s) |
|------|-------|
| 1 | SC-1 |
| 2 | SC-2 |
| 3 | SC-3 |
| 4 | SC-4 |
| 5 | SC-8 |
| 6 | SC-9, SC-10 |
| 7 | SC-7 |
| 8 | SC-6 |
| 9 | SC-9, SC-10, SC-5 (import leg) |
| 10 | SC-11, SC-5 (boot-console leg) |
| 11 | SC-12 |
| 12 | SC-13 |
| 13 | SC-14 |

(Items are numbered contiguously — the SC-9/SC-10 instrument passes fold
into Items 6/9: Item 6 changes the token, Item 9 executes the pass runs;
every SC is covered.)

## Verification summary

- **Fact checks (greps/inventories)**: Items 1, 3, 4, 5, 6, 7, 8 — outputs
  recorded at `.issues/71/evidence/`.
- **Recorded executed outputs**: Items 2, 6 (the recorded failing-check RED
  state), 9, 10, 11, 12 (each leg), 13 —
  the executed script/check/boot/suite receipts and the survey disposition
  record.
- **Committed authored tests**: none — the change owns no new test suite;
  the committed runner's existing suite is the behavioral instrument
  (Item 11's committed suite and Item 12's leg (a) baseline), and all
  authored-artifact discipline rides the repo's
  committed tests unchanged.
- **Cycle-time runs**: the baseline (pre-bump), the instrument checks, the
  runner import pass, the boot/probe, the 4.8 suite run, the static scan —
  all executed and recorded in this cycle; PR-check time re-verifies the
  structural instruments per the PR card's pre-create checklist.
