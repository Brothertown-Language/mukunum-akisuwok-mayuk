# [SPEC] gdUnit4 headless test harness

## 1. Intent and Executive Summary

**Problem Statement.** No GDScript test harness exists in this repo. The Cherokee Numbers Maze code port (#11) needs a verification instrument the agent can run headlessly, and the environment's delivered code needs a runnable check surface (#8 provisioned the binary; the environment concern's delivered parts own the surfaces it checks).

**Root Cause / Motivation.** The repo is bare (founding record #1); the review of sibling `catacomb-paws` (2026-11-30) found a proven, working harness — gdUnit4 v6.2.0 with a headless runner and six recorded test-report runs (report_1…report_6, results.xml + HTML) — and the developer ordered its incorporation as review item 4.

**Approach Chosen.** Vendor gdUnit4 v6.2.0 into the game project's `addons/` exactly as reviewed; wire a headless runner entry invoking the vendored 4.7-stable binary (#8) against the project suite; emit machine-readable XML + HTML reports under a `reports/` convention mirroring the reviewed repo's; land an initial smoke suite so the instrument demonstrably runs from filing forward.

**Alternatives Considered & Why Discarded.**
- *GUT (Godot Unit Testing)* — discarded: the reviewed, working reference in this developer's own game repo is gdUnit4; switching frameworks abandons the proven reference for no stated gain.
- *gdUnit4 via Node.js/companion runner variants* — discarded with the same ground: the reviewed setup is the addon + its own `runtest.sh` wired to the vendored binary; that is the shape being carried.
- *No automated tests; manual verification only* — discarded: the port work (#11) is behavior-critical; an untestable upgrade cannot demonstrate the port's R-2 outcomes, and the developer's directive incorporates item 4 outright.

**Key Design Decisions.**
1. The runner drives the vendored binary (#8) — no second engine install. Trade-off: the harness depends on #8's delivered provisioning.
2. Reports land under the reviewed `reports/report_N` convention (numbered runs, results.xml + HTML alongside), not a CI-format export: the repo has no CI surface (named out of scope; none exists).
3. Failure detection is exercised, not assumed: the instrument set itself probes the runner with an injected failing assertion and its restoration — the harness's own capability under test.

**User Intent / Original Prompt.** (all 2026-11-30, this session, verbatim)
- "review sibling repo `catacomb-paws` for godot tooling for use by the agent for development work. discuss."
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" — item 4 per the review's inventory: "gdUnit4 — unit test framework with stock runtest.sh/runtest.cmd headless-capable runners; smoke test exists (catacomb-paws/my-game/test/SplashTest.gd); enabled; catacomb-paws/my-game/reports/report_1…report_6 hold HTML + results.xml — evidence the headless test loop was actually run ~6 times".

## 2. Not Included

- Depth of game-logic test coverage — staged with the implementation specs that own those behaviors (this spec delivers the instrument, not the coverage program).
- CI pipeline integration — no CI exists in this repo; integration is a later surface if one arrives.
- The port work itself (#11) — this spec is its verification instrument, not its executor.
- Any game content or scenes beyond the smoke suite's own minimal fixtures.

## 3. Requirements

- **R-1.** gdUnit4 v6.2.0 SHALL be vendored at `mukunum-akisuwok-mayuk/addons/gdUnit4/` and enabled in the project's `editor_plugins/enabled`.
- **R-2.** A headless runner entry (the addon's `runtest.sh` wired per upstream usage) SHALL invoke the vendored 4.7-stable binary (#8) in headless mode against the project's test suite, SHALL reflect the suite outcome in its exit code (zero = all pass, nonzero = any failure), and SHALL emit XML + HTML reports under the `reports/` convention (numbered run directories carrying `results.xml` and the HTML report).
- **R-3.** An initial smoke suite SHALL exist (GDScript test suites in the project's test directory) exercising project load and at least one core behavior, passing under the vendored binary.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | A headless runner run completes, produces a report run directory with `results.xml` + HTML report, and its exit code is zero for a passing suite | behavioral | run the runner headlessly against the suite; verify artifacts exist and exit code is 0 |
| SC-2 | The runner detects failures: a temporarily-injected failing assertion yields a nonzero exit and the failure recorded in the report; after restoration the suite passes again | behavioral | inject a failing assertion in the smoke suite → run → verify nonzero exit + failure entry in `results.xml`; restore → run → zero exit |
| SC-3 | The smoke suite passes and its coverage includes project load plus at least one core behavior | behavioral | run the runner: zero exit; the report's test list names a project-load test and a core-behavior test |
| SC-4 | gdUnit4 is vendored at `mukunum-akisuwok-mayuk/addons/gdUnit4/` (plugin.cfg v6.2.0) and enabled in project settings | structural | grep addon path + `project.godot` enabled-plugins for `gdUnit4` |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #8 (binary + CLI provisioning) | vendored 4.7-stable binary the runner drives | satisfied (delivered: version-verified `4.7.stable.official.5b4e0cb0f` per merged PR #10, 2026-12-01) |
| #4 (game project baseline) | `mukunum-akisuwok-mayuk/addons/` + project.godot the harness lives in | pending (#4 files in sequence with this spec; the addon enablement instruments both) |
| gdUnit4 upstream (Mike Schulze) | framework source — vendored copy reviewed in `catacomb-paws/my-game/addons/gdUnit4/` (v6.2.0, runtest.sh/runtest.cmd present) | satisfied |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-4 |
| R-2 | SC-1, SC-2 |
| R-3 | SC-3 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Working gdUnit4 install | review evidence (review item 4) | `catacomb-paws/my-game/addons/gdUnit4/` — plugin.cfg v6.2.0, runtest.sh, runtest.cmd | read live 2026-11-30 |
| Test reports | working-loop evidence | `catacomb-paws/my-game/reports/report_1…report_6/` — HTML + `results.xml` | `ls` live 2026-11-30 (six report runs) |
| Smoke-test shape | pattern source | `catacomb-paws/my-game/test/SplashTest.gd` | listed live 2026-11-30 |
| Enabled-plugin wiring | spec source | `catacomb-paws/my-game/project.godot` → `editor_plugins/enabled` includes `addons/gdUnit4/plugin.cfg` | read live 2026-11-30 |
| Founding record | staging authority | `mukunum-akisuwok-mayuk#1` §2 | read live 2026-11-30 |

## 8. Cost Frame

- SC-1/SC-3/SC-4: one headless run + greps — minutes; skipping them leaves the port work (#11) without its regression instrument — every behavior change ships unverified.
- SC-2: two instrumented runs — minutes; skipping it leaves a runner that "completes" while quietly reporting failures as success — the exact defect an upgrade port cannot afford.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Vendored binary absent (environment not yet provisioned) | runner exits with a clear missing-binary error naming #8's provisioning path, never a hang | R-2's binary precondition |
| A test suite itself hangs | the runner entry is invoked under the agent's timeout convention; reports state last-known progress | instrument discipline (agent-run) |
| Suite passes but report artifacts missing | SC-1 fails the deliverable (artifacts are part of the criterion, not optional output) | SC-1 |
| gdUnit4 upstream releases a newer version | version is pinned at 6.2.0 here (matching the reviewed working setup); upgrades are deliberate, separately verified | R-1 pin |

## 10. Completion gate

Every success criterion (SC-1 … SC-4) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
