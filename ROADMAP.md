# Mukunum Akisuwok Mayuk — project roadmap

The Modern Mohegan numbers maze. This document is the project's roadmap — a derived, evergreen view of the issue store (`.issues/`): where the project has been, what comes next and in what order, and what's deliberately not spec'd yet. Change the store first; this document follows.

**Where this is headed:** the maze runs on Godot 4.7+. The delivered groundwork already covers governance, the agent tooling, the reproducible engine binary, and this roadmap itself; what remains is a short, dependency-ordered ladder — stand up the game project on the template scaffold, wire the loader and test harness around it, port the 3.x maze code onto that base until the core loop runs verified — with the curated engine facts and the asset pipeline feeding every step, and language-content work staged behind the founding record's content gates after that.

## Delivered

Closed tickets — their work no longer gates anything:

| # | Work | State |
|---|---|---|
| 1 | Project identity and language-content governance — the Modern Mohegan numbers maze (mukunum-akisuwok-mayuk) | closed |
| 6 | Game-studio agent scaffolding (.agents/) | closed |
| 8 | Godot 4.7-stable binary + gdmcp CLI provisioning (part of #2) | closed (none) |
| 2 | Godot 4.7-stable dev environment — vendored binary, engine-lifecycle launcher, gdmcp agent control path | closed (none) |
| 12 | Project ROADMAP.md — evergreen staged-work sequence document | closed (documentation) |

The founding governance record is in place; the game-studio agent layer (roles, skill cards, validators) is installed; any fresh clone provisions the vendored Godot 4.7-stable binary and the `gdmcp` CLI with one idempotent script; the roadmap — this document — is itself delivered; and the #2 environment umbrella was closed by developer instruction (its coordination content lives in the delivered #8 record and environment doc, and #9's own record — its history stays in the store).

## Pending — next in sequence

Open tickets, ordered by what they need from each other (the reasons cite each record's own dependency table):

| # | Work | State | Why here |
|---|---|---|---|
| 24 | Godot 3.x→4.7+ conversion — migration roadmap document (P0) `docs/migration/roadmap.md` | open | current: P0 of the conversion staging below; its delivery starts the roadmap's selection flow — its own §5 |
| 4 | Godot 4.7+ project baseline — mukunum-akisuwok-mayuk/ skeleton + maaacks template scaffold | open (needs-approval) | first needed: grounds in its own §5 — the delivered binary (#8) and the founding record (#1); everything game-facing stages from it — #9, #3, #11 (their §5 tables) |
| 9 | Godot engine launcher + godot_mcp plugin integration (part of #2) | open (needs-approval) | targets #4's `mukunum-akisuwok-mayuk/` and drives #8's binary — own §5 table |
| 3 | gdUnit4 headless test harness | open (needs-approval) | drives #8's binary inside #4's project — own §5 table |
| 11 | Cherokee Numbers Maze — Godot 3.x→4.7+ code port | open (needs-approval) | lands into #4's baseline, verified by #3's harness, runs on #8's binary — own §5 table |
| 5 | Engine reference and asset acquisition plumbing — umbrella over recomposed parts (engine reference #15; asset acquisition plumbing #14) | open (needs-approval) | umbrella; closes when its parts close — grounded in #1's content-gate context (its own §5) |
| 14 | Asset acquisition plumbing — manifest-driven itch.io fetch + inventory/attribution checker (part of #5) | open (needs-approval) | #5's acquisition part — own §5 table (its #4 row marked not needed for this deliverable) |
| 15 | Curated Godot engine reference (part of #5) | open (needs-approval) | #5's reference part — own §5 table |
| 18 | Game-folder naming default — rename my-game to the game's name across this repo's surfaces | open (needs-approval) | the standing naming contract for the surfaces above — its §5 names the five open records it amends (#4, #9, #3, #11, #14) with the satisfied grounds (#1 identity, #12 extraction rule, #2/#6/#8 historical) — own §5 table |

## Not yet spec'd

Deliberate deferrals, recorded in the store but not yet spec'd — never tickets here:

- Mohegan language-content replacement (word/audio) — gated by the entry-canon rule, the consultation register, and the tribal-property gate (cites: #1 gates R-5/R-7/R-8)
- The Godot 3.x→4.7+ conversion's later phases — P1–P5 on `docs/migration/roadmap.md` (the migration roadmap's staged points): file at their point selection per the rolling workflow contract (#11 revises into P1's ticket; #23's TileMap deprecation encounter closes via the spec'd migration) (cites: #24 design of record)
- The audio-pipeline workstream (cites: #1 §2 staging sentence)
- Export presets (android/html5/tv) (cites: #4/#11 exclusion records)
- itch publishing (cites: #4/#11 exclusion records)

## Updating this roadmap

This document must stay current, and it is designed to:

- The local issue store is the source of truth. This document is its derived view — every number, work line, state, ordering ground, and staging line above is extracted from it.
- Any workflow that changes a ticket's state (filing, split, approval, closure) updates the affected rows in the same flow.
- Adding a ticket, changing a state, converting a staging line into a spec, or closing work: change the store first, then change the matching row here in the same change — re-running the extraction is the update mechanic, not a separate audit.

Nothing here authorizes the sequenced work's implementation; the tickets and the pipeline own that.
