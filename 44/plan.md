# [PLAN] Level floor render parity — the Backdrop stretch-mode mapping

## 1. Goal

This plan implements the #44 spec ([`44/spec.md`](44/spec.md)): the level Backdrop's cross-generation stretch-mode defect — 3.x `TILE` (index 2) carried verbatim onto 4.7 where index 2 = `KEEP` — corrected to the 4.7 `STRETCH_TILE` (index 1), restoring the tiled floor across the map. Change surface: `mukunum-akisuwok-mayuk/levels/LevelMap.tscn` (one scene property; the editor-resave uid payload the edit triggers rides the commit per the store's sidecar rule).

## 2. Execution surface

- Repo root: this repository (session `project_root`). Branch: `feature/43-menu-maaack-takeover` (the open scope's branch — the developer's in-scope discovery during #43's appearance-parity verification; shares one branch per the branch card's scope rule).
- Engine authoring: the gdmcp-only mandate — the `.tscn` property edit runs through the `gdmcp` scene tools against the live editor (already executed in the working tree as the instrument drive required the corrected render).
- Instruments: the SC-1 render-parity records (already executed under `.issues/44/evidence/render-parity.md` with the pre- and post-fix frames), the SC-2 grep, and the default gate (`scripts/run-tests.sh`).

## 3. Items — one item per success criterion

**Item 1 — the Backdrop value maps to the 4.7 tile semantic (SC-1, SC-2).**
- **Deliverable**: `mukunum-akisuwok-mayuk/levels/LevelMap.tscn` — Backdrop `stretch_mode = 1` (4.7 `STRETCH_TILE`).
- **RED**: HEAD carries the 3.x-verbatim value (`stretch_mode = 2` = 4.7 `KEEP`); the rendered side-by-side carried the divergence metrics (mean-abs 151.47 / grid 149.55 — recorded in `.issues/44/evidence/render-parity.md`).
- **GREEN**: the property edit (executed through the scene tools in the working tree during the instrument drive); the render parity re-measured at the recorded post-fix values (mean-abs 19.40 / grid 16.92 ≤ 40).
- **Tier marks**: instruments are the recorded capture+diff (executed evidence under the ticket's evidence root) and fact checks; no test authored.
- **Instrument**: SC-2 = grep of the scene file (`stretch_mode = 1`), exit 0; SC-1 = the recorded parallel-state diff at the bound; the default gate re-run at the commit.

## 4. Dependency order

Item 1's render-parity measurement required the corrected value in the live tree before capture (the instrument observes runtime pixels, not a file) — the edit and the capture compose one cycle; the commit lands after both the grep and the gate are green. No cycles.

## 5. Traceability

| Item | SC(s) implemented |
|---|---|
| Item 1 | SC-1, SC-2 |

## 6. Verification summary

- **Runtime instruments** (Item 1's SC-1): the parallel-state captures + diff — executed, recorded under `.issues/44/evidence/` (frames + metrics table).
- **Fact checks** (Item 1's SC-2): grep.
- **Authored tests**: none (no new test files; the change is one scene property whose behavioral surface is the record's own captures).
- **Cycle-time runs**: `bash scripts/run-tests.sh` at the commit. **PR-check runs**: the same default-gate suite.

## 7. Status boundary

No STATUS fields in this body — implementation state lives in the pipeline; loop history in `.issues/44/audit/validation.yaml`.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
