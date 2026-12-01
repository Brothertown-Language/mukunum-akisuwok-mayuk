# Plan — #6 [SPEC] Game-studio agent scaffolding (.agents/)

## 1. Goal

This plan delivers issue #6's approved spec in full: a repo-local game-studio
agent layer under `.agents/` (39 adapted role files, 37 `studio-`-prefixed
skill-card directories, adapted rules, 8 adapted validator/logger scripts,
a session-log store, and a carried docs set), its V2-native registration in a
repo-root `opencode.jsonc` (11 working-tier directors+leads only), a thin
three-block root `AGENTS.md`, and runtime proof that the progressive-disclosure
wiring behaves as registered (non-director closure, director card scoping,
downward-dispatch closure). Every deliverable is adapted from the reviewed
source tree `catacomb-paws/.agents/` (counts verified live at plan time:
56 role files, 17 excluded-family matches, 39 carried; 37 cards; 8 scripts;
13 rules files). The governing spec is `.issues/6/spec.md`; the plan adds no requirement, surface, or behavior
the spec does not state.

## 2. Execution surface

- **Repository:** the parent repo (session `project_root`). It carries zero
  registered submodules (no `.gitmodules` exists); the `.opencode/` checkout
  is an untracked, gitignored deck mount — read-only for this work, never
  modified or committed (spec R-5/SC-5).
- **Branch:** one agent-owned feature branch `feature/6-agent-studio-scaffolding`
  created from main before the first file modification, per the
  `git-workflow-branch` card. Trunk freshness (parent trunk vs remote tip) is
  verified live at branch time and stated in that step's output; at plan time
  main == origin/main == `1ba5084`.
- **Pre-existing untracked state (disclosed, stays untouched):**
  untracked `.gitignore` (content `/​.opencode/`, predates this work) and the
  `.issues/` issue-store worktree mount. Both predate the cycle and are not
  this work's writes; SC-5's instrument is read against this disclosure.
- **Adaptation source (read-only):** `catacomb-paws/.agents/` and
  `catacomb-paws/opencode.jsonc` at their working-tree state, read live.
- **Runtime probe containment (SC-7/8/10):** the tests-v2 behavioral harness is
  out of scope here by its own Scope Anchor (it applies to `.opencode`-targeted
  work; these deliverables live in the parent repo, and `.opencode/` is never
  modified). Probes are therefore run under equivalent containment, adapted to
  the parent repo: a fresh clone of the pushed feature-branch tip as the probe
  project, the deck checkout recreated in it by cloning the deck mount's origin
  at the working deck-mount HEAD SHA (mirroring the production composition; the
  mount path is gitignored so the probe clone stays clean), an isolated
  `env -i` probe home with `HOME`, `XDG_*`, and `SNAP_USER_DATA`/`SNAP_USER_COMMON`
  redirected into the probe home and `USER`/`LOGNAME` set to a non-production
  identity (the same env-allowlist discipline the harness uses on the host tier;
  no production opencode DB contact), and the PATH `opencode` binary
  (v2.2.0 verified at plan time) with snap state redirected. No vendored
  standalone binary exists in this deck copy; the redirected-snap containment
  satisfies the production-leak mandate's ground. Probes run only after the
  branch tip carrying the registration is committed and pushed (`push` then
  `fetch/verify` before the run — the harness discipline's ordering, adapted).
- **Probe model (pinned for all probe runs):** `ollama/qwen3.8:27b-128k-gguf4`
  — verified present on the host Ollama server at plan time (tools-capable,
  262k context), credential-free under `env -i`, and used identically by every
  probe (one model for the whole probe set, never per-probe substitution).
- **Evidence artifacts:** all probe artifacts (session exports, timelines,
  evaluator verdicts, structural instrument outputs) are persisted under
  `/tmp/opencode/issue-6/artifacts/` — outside the repo, so `git status` stays
  confined to the deliverable surfaces (SC-5).
- **Scratch instruments:** one-shot checker scripts and probe prompts live at
  `/tmp/opencode/issue-6/checks/` (ephemeral, never committed to the repo).

## 3. Items (one per SC)

### Item 1 — carry and adapt the `.agents/` tree (SC-1)

- **Deliverable:** `.agents/` with: `agents/` (39 role files adapted from the
  reviewed 56 — the non-Godot families `gamemaker-*`(7), `unity-*`(5), `ue-*`(4),
  `unreal-specialist`(1) cut at carry); `skills/` (37 card directories, each
  the reviewed card `.md` carried as `studio-<name>/SKILL.md`, content adapted
  to this repo); `rules/` (the 13 reviewed rule files adapted); `scripts/`
  (the 8 validator/logger scripts adapted; `change_model.sh` not — the
  no-model-pinning decision drops it); `.agents/session-log/` (empty loggers'
  store directory, populated by the logger scripts at run time); `.agents/docs/`
  (the reviewed docs carried adapted). Adaptation rules: repo-specific
  references (sibling paths, sibling repo names, non-Godot bits) generalized to
  this repo; markdown links rewritten to the new tree (resolvable relative
  links per R-6); no content under `.opencode/` is created or modified.
- **RED:** the SC-1 instrument run on the current trunk fails: `.agents/` does
  not exist (0 agent files, 0 card directories, absent rules/scripts).
- **GREEN:** perform the carry+adapt from `catacomb-paws/.agents/` exactly per
  the adaptation rules above; one commit for the tree.
- **Tier marks:** no test files authored — instrument class: fact check.
- **Instrument:** run at this item's verification:
  `test -d .agents/agents && find .agents/agents -name '*.md' | wc -l` = 39;
  `find .agents/skills -mindepth 1 -maxdepth 1 -type d -name 'studio-*' | wc -l` = 37
  and `find .agents/skills -mindepth 1 -maxdepth 1 -type d ! -name 'studio-*' | wc -l` = 0;
  `ls .agents/rules | wc -l` > 0 and `ls .agents/scripts | wc -l` = 8;
  `test -d .agents/session-log && test -d .agents/docs`.

### Item 2 — author the repo-root V2 registration (SC-2)

- **Deliverable:** `opencode.jsonc` at the repo root, per R-2's exact shape:
  (a) an agent map carrying exactly the 11 working-tier IDs (art-director,
  audio-director, creative-director, game-designer, lead-programmer,
  localization-lead, narrative-director, producer, qa-lead, release-manager,
  technical-director — the reviewed tier table's Tier 1+2 set), each entry
  `description` (first sentence = the role's function domain; body lists its
  function-matched `studio-` card IDs), `mode: subagent`, `system`
  `{file:./.agents/agents/<role>.md}`, and a `permissions` array of
  `{action, resource, effect}` rules — skill deny-all for `*`, then the
  function-matched `studio-` allows, then subagent deny-all `*` — with zero
  `model`/sampling/V1-era keys in any studio entry; (b) `instructions` array
  whose sole entry is `./AGENTS.md`; (c) a top-level `permissions` entry whose
  `studio-*` skill rule denies studio cards for every other identity. The
  per-director card allowlist is derived by R-2(a)'s function-matching:
  each director's adapted role file (its stated function domain) matched
  against the carried cards' domains; the registration entries are the
  mapping's only recording surface. No V1 field shape from the reviewed file
  is copied (`prompt`, `temperature`, `top_p`, `options`, per-entry
  `instructions`, `permission`/`deny` maps are all excluded shapes).
- **RED:** the SC-2 instrument on the current trunk fails: `opencode.jsonc`
  does not exist.
- **GREEN:** author the registration file per the shape above; keep every
  referenced path resolvable from the repo root.
- **Tier marks:** no test files authored — instrument class: fact check.
- **Instrument:** strip comments, parse as JSON (`python3` json with comment
  stripping), then assert: agent-map keys == the 11 IDs exactly; per entry
  `system`'s `{file:}` target exists; top-level `permissions` carries a
  `studio-*` skill deny; `instructions` == `["./AGENTS.md"]` and the target
  exists; per entry `permissions` is an array of `{action,resource,effect}`
  objects containing the skill deny-all, ≥1 `studio-` allow, and a subagent
  deny-all; each description's first sentence is non-empty and its body
  contains every allow-listed `studio-` ID; zero entries carry any of
  `model`, `temperature`, `top_p`, `options`, `prompt`, `permission`, `tools`,
  `deny`, `disable`, `maxSteps`, per-entry `instructions`.

### Item 3 — validator/logger scripts executable standalone (SC-3)

- **Deliverable:** the 8 adapted scripts under `.agents/scripts/`
  (`validate-assets.sh`, `validate-commit.sh`, `validate-push.sh`,
  `session-start.sh`, `session-stop.sh`, `log-agent.sh`, `pre-compact.sh`,
  `detect-gaps.sh`) each executing standalone with executable bits, exiting
  non-fatally with informative output on an empty/quiet state.
- **RED:** the SC-3 instrument run against the item-1-carried scripts on an
  empty/quiet state fails in two verified ways (script texts read and their
  exit paths enumerated at plan time): (a) five of the eight
  (`validate-assets.sh`, `validate-commit.sh`, `validate-push.sh`,
  `log-agent.sh`, `session-stop.sh`) end in a bare `exit 0` with no output —
  no informative empty-state output, which R-3 requires; (b) the logging
  scripts hold `SESSION_LOG_DIR="docs/session-logs"` — the sibling layout's
  relative path, not the R-1-mandated `.agents/session-log/` store, so a
  repo-root invocation writes into a stray `docs/` directory. The remaining
  three print a context block.
- **GREEN:** repair exactly the two carried-state gaps: give the five silent
  scripts an informative empty-state output block (what was checked, no
  findings, exit 0) and retarget the logging store path to
  `.agents/session-log/` (file names preserved); nothing else changes.
- **Tier marks:** no test files authored — instrument class: recorded
  execution (run output captured as evidence).
- **Instrument:** for each of the 8 scripts, `bash .agents/scripts/<script>`
  in a repo-root invocation from the fresh working tree; record exit code and
  output; all 8 exit 0 with informative output; and the logging scripts'
  verified store target is `.agents/session-log/` (a run leaves its trace
  there and creates no `docs/` directory).

### Item 4 — roster-cut audit (SC-4)

- **Deliverable:** recorded audit evidence that the carry carries zero
  excluded-family file/directory NAMES under `.agents/` (patterns
  `gamemaker-*`, `unity-*`, `ue-*`, `unreal*` — name matching only; legitimate
  content references are out of scope) and that the registration's studio
  agent IDs are exactly the 11-name list.
- **RED:** the audit run at item start fails whenever a leaked carry left an
  excluded-family name in the tree or the registration carries an
  off-roster ID; a correct carry yields a passing audit as the evidence.
- **GREEN:** zero-change when the audit passes; where the audit finds a leak,
  delete/rename the offending path (or drop the off-roster registration ID)
  and re-run the audit.
- **Tier marks:** no test files authored — instrument class: fact check.
- **Instrument:**
  `find .agents -mindepth 1 \( -name 'gamemaker-*' -o -name 'unity-*' -o -name 'ue-*' -o -iname 'unreal*' \) | wc -l` = 0;
  the item-2 instrument's agent-ID comparison re-run (11-ID exactness).

### Item 5 — author the three-block root AGENTS.md (SC-6)

- **Deliverable:** `AGENTS.md` at the repo root, created if missing
  (missing — verified at plan time), consisting of exactly three blocks:
  (1) the deck-floor pointer (the `.opencode/` mount's agent instruction
  surface), (2) links to the studio layer's surfaces (`.agents/` paths and the
  registration), (3) this project's build/test command pointers — and no
  additional sections.
- **RED:** the SC-6 instrument fails: `AGENTS.md` is absent on the current
  trunk.
- **GREEN:** author the three-block file with resolvable relative markdown
  links for every cross-reference.
- **Tier marks:** no test files authored — instrument class: fact check.
- **Instrument:** assert file existence post-change; extract its headings,
  links, and command lines and compare against the three-block inventory
  (no extra sections); resolve every link target to an existing file.

### Item 6 — link- and sibling-literal audit with repair (SC-9)

- **Deliverable:** recorded audit evidence plus repairs: every specialist role
  file (the 28 carried below the working tier) resolves from ≥1 markdown link
  in a registered role file or a carried card (never only from another
  specialist file); every carried rules file is covered by the same
  source restriction; every registered director's role file links ≥1
  specialist file; every relative markdown link across `.agents/` and the
  root `AGENTS.md` resolves to an existing file; and zero sibling-repo
  literals survive anywhere in adapted content — substring
  `catacomb-paws` and `my-game` (prose included) absent from `.agents/**`
  and `AGENTS.md`.
- **RED:** the link/scope/literal instrument over the post-item-5 tree finds
  dead links, uncovered specialist/rules files, missing per-director links,
  or surviving sibling literals (adaptation gaps left exactly these classes
  of defect in review of carried content).
- **GREEN:** repair each finding in place — fix or rewrite the dead link,
  add the missing director→specialist link, generalize the literal to this
  repo's surface — and re-run until the instrument is clean.
- **Tier marks:** no test files authored — instrument class: fact check.
- **Instrument:** extract all relative markdown links with source files
  (`grep -rnoE '\]\([^)]+\)'` over `.agents/` and `AGENTS.md`, relative
  targets only); assert every target resolves; assert the specialist file set
  and the rules file set are each covered by links whose source is a
  registered role file or a carried card; assert ≥1 specialist link per
  registered director role file;
  `grep -rniE 'catacomb-paws|my-game' .agents AGENTS.md | wc -l` = 0.

### Item 7 — deck-boundary audit (SC-5)

- **Deliverable:** recorded audit evidence that this work wrote nothing under
  `.opencode/`: the working tree's status delta attributable to the cycle is
  confined to `.agents/**`, `opencode.jsonc`, and `AGENTS.md` (with the
  execution surface's two pre-existing untracked entries disclosed), and the
  branch's committed diff against the base tip contains no `.opencode/` path.
- **RED:** the instrument fails whenever a `.opencode/` write attributable to
  this work appears in either surface.
- **GREEN:** zero-change when the audit passes; where it finds a deck-path
  write, remove the offending change (restore the read-only mount) and
  re-run. This instrument is additionally re-run as the PR-boundary check.
- **Tier marks:** no test files authored — instrument class: fact check.
- **Instrument:** `git status --porcelain` compared against the disclosed
  scope set; `git diff --name-only <base>..HEAD | grep -c '^\.opencode/'` = 0;
  verify `git diff --name-only` over the branch carries no path under
  `.opencode/` — also re-checked immediately before PR creation.

### Item 8 — non-director visibility closure probes (SC-7)

- **Deliverable:** recorded probe evidence under the execution surface's
  containment: (probe 1, build primary) the main session — no `--agent`
  selection, the session the repo-root config governs with the deck mounted
  at the production SHA — attempts to load every `studio-` card ID and every
  attempt fails, and its advertised skill listing names no `studio-` card;
  (probe 2, non-director subagent identity) `opencode run --agent general`
  (the built-in non-director subagent; identity verified via
  `opencode debug agents` at run time — the v2.2.0 subcommand listing the
  resolved agent catalog) attempts the same load set — every
  attempt fails, and no `studio-` card appears in its advertised listing.
  The load set is the full 37-ID list; each probe session performs the
  attempted loads sequentially without elaboration.
- **RED:** the probes fail whenever any non-director identity loads any
  `studio-` card or names one in its listing — i.e. the top-level deny does
  not close the cards.
- **GREEN:** zero-change when the probes confirm closure; where an identity
  reaches a studio card, fix the registration's permission wiring and re-run
  the affected probe.
- **Tier marks:** no test files authored — instrument class: recorded runtime
  probe + clean-room evaluation dispatch (the two-SC pattern's evaluation
  half: a fresh-context evaluator receives only the artifact directory and
  the SC criterion, reads `session.yaml` as the primary source, and returns
  the verdict; verdicts persisted to the artifact area).
- **Instrument:** two `opencode run` probe sessions (pinned probe model,
  contained probe home, branch tip pushed and fetched first); per session the
  artifact set (`manifest.yaml`, `session.yaml`, `stdout.log`, `stderr.log`,
  `exit_code`); clean-room evaluation of each against SC-7.

### Item 9 — director card-scoping probes (SC-8)

- **Deliverable:** recorded probe evidence: for each of the 11 registered
  directors, one probe session (`opencode run --agent <director>`) which
  (a) loads each card the entry's allowlist admits — every attempt succeeds,
  (b) attempts every `studio-` card ID outside its allowlist — every attempt
  fails, (c) attempts `email-management` (the fixed negative deck-card probe)
  — fails. Observed load outcomes equal the entry's allow map exactly, and
  the fixed negative shows no director allowlist admits it.
- **RED:** the probes fail whenever a director's observed load map diverges
  from its configured allow map (a non-allowed card loads, or an allowed one
  is denied) or any director loads `email-management`.
- **GREEN:** zero-change when all 11 probes equal their allow maps; where a
  probe diverges, fix that entry's `permissions` (and its description's
  listed IDs with it) and re-run that entry's probe.
- **Tier marks:** no test files authored — instrument class: recorded runtime
  probe + clean-room evaluation dispatch (same two-SC pattern as item 8).
- **Instrument:** 11 sequential probe sessions under the pinned containment
  and model, branch tip pushed and fetched first; per-probe artifact set;
  clean-room evaluation of each against SC-8 with that entry's allow map as
  the criterion's expected-side data.

### Item 10 — downward-dispatch closure probe (SC-10)

- **Deliverable:** recorded probe evidence: one probe session under one
  registered director (`opencode run --agent technical-director`) that
  attempts one subagent launch through the task tool; the launch is refused.
- **RED:** the probe fails if the director's launch attempt succeeds (the
  subagent deny-all not in effect).
- **GREEN:** zero-change when the launch is refused; where it succeeds, fix
  the entry's subagent deny rule and re-run.
- **Tier marks:** no test files authored — instrument class: recorded runtime
  probe + clean-room evaluation dispatch (same two-SC pattern as item 8).
- **Instrument:** one probe session under the pinned containment and model;
  artifact set; clean-room evaluation against SC-10.

## 4. Dependency order

1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10, each item's RED/GREEN building on the
verified prior state:

- **2 after 1** — the registration's `{file:}` targets and card-ID lists
  reference the carried tree; they cannot resolve before item 1.
- **3 after 1** — the scripts are carried and adapted in item 1; item 3 runs
  and repairs them.
- **4 after 1 and 2** — the audit compares both the carried tree's names and
  the registration's IDs against the excluded families.
- **5 after 1** — the root AGENTS.md links the studio layer's surfaces; also
  after 2 so its link inventory can name the registration as a surface.
- **6 after 1, 2, 5** — the link audit needs every content surface present
  (tree, registration descriptions, AGENTS.md) before asserting link closure.
- **7 after 1–6** — the boundary audit is a checkpoint over the full authored
  change; no later item authors repo content.
- **8 after 7** — runtime probes test only after the content audit is clean:
  probe evidence must reflect the final state, and a probe-revealed fix
  reruns the probe set for the affected identities only.
- **9 after 8** — same runtime-state reasoning; sequenced (never concurrent)
  per the one-in-flight dispatch bound and to keep each probe's evidence
  against a stable branch tip (a fixing commit re-pushes and re-fetches
  before re-runs).
- **10 after 9** — the launch probe uses the same stable config state.

No cycles: every item's RED/GREEN depends only on earlier items' verified
state. A probe-revealed fix repeats only its own item's cycle.

## 5. Traceability

| Item | SC(s) |
|---|---|
| 1 (tree carry) | SC-1 |
| 2 (registration) | SC-2 |
| 3 (scripts standalone) | SC-3 |
| 4 (roster-cut audit) | SC-4 |
| 5 (root AGENTS.md) | SC-6 |
| 6 (link/literal audit) | SC-9 |
| 7 (deck-boundary audit) | SC-5 |
| 8 (non-director probes) | SC-7 |
| 9 (director probes) | SC-8 |
| 10 (dispatch probe) | SC-10 |

Every SC (SC-1 … SC-10) is covered by exactly one item; every item traces to
exactly one SC. No orphan in either direction.

## 6. Verification summary

- **Authored tests:** none. No plan item authors a test file; every
  verification is a run-at-cycle instrument, and scratch checkers stay
  ephemeral under `/tmp/opencode/issue-6/checks/` (never committed).
- **Fact-check instruments (structural):** items 1, 2, 4, 5, 6, 7 — executed
  shell/parse/link assertions with captured output; item 7 additionally
  re-executed immediately before PR creation.
- **Recorded executions:** item 3 — per-script run output captured as
  evidence.
- **Recorded runtime probes + clean-room evaluation dispatches:** items 8,
  9, 10 — 14 probe sessions total (2 + 11 + 1) under the pinned containment
  and model, each followed by its own fresh-context evaluator dispatch
  receiving only artifact path + criterion; verdicts persisted to
  `/tmp/opencode/issue-6/artifacts/`.
- **Cycle time vs PR-check time:** all instruments run at cycle time with
  evidence persisted; at PR-check time the structural set (items 1, 2, 4, 5,
  6, 7) is re-run for currency, while runtime probe evidence from this cycle
  stands (probes are minutes-to-hours of model inference; re-running them
  per PR-check adds no defect coverage — the registration is unchanged
  between probe evidence and PR creation unless a probe fix lands, in which
  case that ID's probe re-runs).

## 7. Status boundary

The plan body carries no status fields, completion markers, or progress
indicators; implementation state lives in the pipeline, and the issue's
validation record (`.issues/6/audit/validation.yaml`) owns measured loop
history.
