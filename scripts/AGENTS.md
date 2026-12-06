# AGENTS.md — repo-root `scripts/`

The repo's committed check-instrument and provisioning scripts. Each file
documents itself in its docstring/banner — read it before relying on any
flag; this file orients the set and the conventions.

## The set

| Script | What it checks/does |
|---|---|
| `check_engine_reference.py` | SC instruments for the `docs/engine-reference/` deliverable — entrypoint links (incl. fragments), topic-doc presence, per-doc 4.7+ version statements, prose-under-outline (fence-aware, subtree-scoped stub detection) |
| `check_migration_doc.py` | SC instruments for the conversion roadmap deliverable (`docs/migration/roadmap.md` + root ROADMAP cross-check) |
| `check_p1_spine.py` | SC instruments for the P1 conversion spine (census compare, porcelain baseline, settings/input-map/format/residue/autoload modes) |
| `check_p4_presentation.py` | SC instruments for the P4 presentation point |
| `provision-godot.sh` | idempotent provisioning of the vendored 4.7-stable binary (`.godotengine/`) and the `gdmcp` CLI (`.tools/gdmcp/`) |
| `run-tests.sh` | the committed headless gdUnit4 runner — isolated-copy import + suite, reports to `mukunum-akisuwok-mayuk/reports/report_N/` |

## Conventions (keep them on new instruments)

- Python instruments: stdlib only, root-agnostic (paths resolve from this
  script's location — repo root = parent of `scripts/`), runnable from any
  working directory, exit 0 iff every selected check passes, per-check
  PASS/FAIL lines that state their fact basis.
- Every instrument's docstring carries its tier mark (`Tier: regression`
  etc. — mark-on-creation); instruments run on demand (cycle time, PR
  check, sweeps) — they are not a default-run test suite.
- Names state the deliverable (`check_<deliverable>.py`); flags state the
  mode; a new deliverable's SC instruments join here rather than live as
  one-off scratch files.

## When agents run these

- Cycle time: the owning item's instrument (its plan names which), before
  any completion claim — output captured at the issue's `evidence/` folder.
- PR-check time: the branch's structural instruments re-run over the
  branch state.
- After reference/docs edits: `check_engine_reference.py` (see
  [../docs/AGENTS.md](../docs/AGENTS.md) for the working rules).

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
