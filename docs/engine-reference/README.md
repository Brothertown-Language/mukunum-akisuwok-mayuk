# Godot Engine Reference

Curated, version-pinned Godot facts for this repository, last verified
2026-12-11 against current official documentation (the 4.8-stable source set). This reference exists
because **agent/LLM knowledge has a training-data cutoff** and Godot ships
updates that introduce breaking API changes, new features, and deprecated
patterns. Without these files, agents working in this repository will suggest
outdated code from memory.

This documentation is **original curation citing upstream sources** — every
topic's facts name the official page or changelog they were verified against
(KDD-3 in issue #15's spec). It is not a copy of vendor documentation.

This repository targets **one engine only**:

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.8+ |
| **Binary pin** | `4.8-stable` (`official.6b1d9928d` — see `../docs/godotengine-directory.md`) |
| **Docs version statement** | every topic file states the version it documents at its top |
| **Reference target** | what changed since model training data (~Godot 4.3), through 4.8 |

## Structure

```
docs/engine-reference/
├── README.md                    # this entrypoint — rationale, structure, use, maintenance
├── VERSION.md                   # pinned version, release lineage, knowledge-gap window, sources
├── breaking-changes.md          # API changes between versions, organized by transition risk
├── deprecated-apis.md           # "Don't use X → Use Y" lookup tables
├── current-best-practices.md    # new/changed practices not in model training data
└── modules/                     # per-subsystem quick references (each ≤150 lines)
    ├── animation.md             # IK, SkeletonModifier3D, blend spaces
    ├── audio.md                 # playback, spatial audio, buses, the 4.7 area_mask default
    ├── input.md                 # actions, events, device IDs, focus, gamepad
    ├── navigation.md            # NavigationAgent2D/3D, the dedicated 2D server
    ├── networking.md            # high-level multiplayer, RPCs, spawner/synchronizer
    ├── physics.md               # Jolt 3D, bodies, raycasting, one-way collisions
    ├── rendering.md             # backends, HDR, post-processing, anti-aliasing
    └── ui.md                    # Control, focus, accessibility RTL, containers
```

## How agents use these files

1. Read [VERSION.md](VERSION.md) to confirm the engine version this
   repository pins and which versions lie outside agent training data.
2. Check [deprecated-apis.md](deprecated-apis.md) before suggesting any
   engine API — if the old form is listed, use the replacement column.
3. Consult [breaking-changes.md](breaking-changes.md) for version-transition
   concerns (per-version tables, risk-ordered).
4. Read [current-best-practices.md](current-best-practices.md) for the
   practices agents otherwise do not know.
5. Read the relevant [modules/](modules/rendering.md) file for
   subsystem-specific work.

Beyond this reference: **live verification** — training data is never
verification. For any fact this directory does not carry, consult the
official documentation listed in
[VERSION.md's verified sources](VERSION.md#verified-sources) before writing
engine-API code.

## Maintenance

### When to update

- After the environment's engine version changes (see the tri-point rule in
  `../docs/godotengine-directory.md`) — this **sweeps every topic file's
  version statement** (spec KDD-2: a version bump triggers a reference
  sweep; the sweep interval is the disclosed staleness window).
- When a session discovers an API an agent gets wrong — record it in the
  relevant topic file in the same session, with its source.
- When the repo adopts a new engine major/minor line.

### How to update

1. Update `VERSION.md` with the new engine version and dates.
2. Add entries to `breaking-changes.md` for the version transition.
3. Move newly deprecated APIs into `deprecated-apis.md`.
4. Update `current-best-practices.md` and the affected `modules/*.md`.
5. Set the "Last verified" date on every modified file.
6. Re-run the structural check: `python3 scripts/check_engine_reference.py`
   (link resolution, topic presence, version statements, prose coverage).

### Quality rules

- Every file carries a "Last verified: YYYY-MM-DD" date.
- Every topic file states the engine version it documents (per the spec's
  KDD-2) at the top of the file.
- `modules/*.md` files stay under 150 lines (context budget).
- Include code examples showing the correct pattern over the incorrect one.
- Cite the official documentation URL for anything an agent should be able
  to re-verify (original curation carries upstream citations — spec KDD-3).
- Only document what differs from (or is easily wrong in) agent training
  data — common stable knowledge is not re-documented here.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
