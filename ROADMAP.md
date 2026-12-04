# Mukunum Akisuwok Mayuk — project roadmap

The Modern Mohegan numbers maze. This document is the project's roadmap — a derived, evergreen view of the issue store (`.issues/`): where the project has been, what comes next and in what order, and what's deliberately not spec'd yet. Change the store first; this document follows.

**Where this is headed:** the maze runs on Godot 4.7+. The delivered groundwork already covers governance, the agent tooling, the reproducible engine binary, this roadmap itself, the game project's template baseline, the engine launcher, and the headless test harness; what remains is the conversion ladder — port the 3.x maze code onto that base until the core loop runs verified, staged as P1–P5 on `docs/migration/roadmap.md` (P1 delivered — PR #26; P2 delivered — PR #29; P3 delivered — PR #32; P4 selected — #33) — with the curated engine facts and the asset pipeline feeding every step, and language-content work staged behind the founding record's content gates after that.

## Delivered

Closed tickets — their work no longer gates anything:

| # | Work | State |
|---|---|---|
| 1 | Project identity and language-content governance — the Modern Mohegan numbers maze (mukunum-akisuwok-mayuk) | closed |
| 6 | Game-studio agent scaffolding (.agents/) | closed |
| 8 | Godot 4.7-stable binary + gdmcp CLI provisioning (part of #2) | closed (none) |
| 2 | Godot 4.7-stable dev environment — vendored binary, engine-lifecycle launcher, gdmcp agent control path | closed (none) |
| 12 | Project ROADMAP.md — evergreen staged-work sequence document | closed (documentation) |
| 4 | Godot 4.7+ project baseline — mukunum-akisuwok-mayuk/ skeleton + maaacks template scaffold | closed |
| 9 | Godot engine launcher + godot_mcp plugin integration (part of #2) | closed |
| 3 | gdUnit4 headless test harness | closed |
| 24 | Godot 3.x→4.7+ conversion — migration roadmap document (P0) `docs/migration/roadmap.md` | closed (documentation) |
| 11 | Godot 3.x→4.7+ conversion — P1: ingest + conversion spine | closed (PR #26 merged 2026-12-03) |
| 27 | Godot 3.x→4.7+ conversion — P2: level spine — TileSet rebuild + TileMapLayer migration | closed (PR #29 merged 2026-12-03) |

The founding governance record is in place; the game-studio agent layer (roles, skill cards, validators) is installed; any fresh clone provisions the vendored Godot 4.7-stable binary and the `gdmcp` CLI with one idempotent script; the roadmap — this document — is itself delivered; and the #2 environment umbrella was closed by developer instruction (its coordination content lives in the delivered #8 record and environment doc, and #9's own record — its history stays in the store).

## Pending — next in sequence

Open tickets, ordered by what they need from each other (the reasons cite each record's own dependency table):

| # | Work | State | Why here |
|---|---|---|---|
| 30 | Godot 3.x→4.7+ conversion — P3: physics + gameplay core loop | delivered (closed by PR #32 merge — cleanup pending) | current: P3 of the conversion staging — the gameplay layer migrates to 4.x physics semantics and the un-stubbed core loop driver evidences the loop headless (the P5 anchors) — own spec, PR #32 |
| 33 | Godot 3.x→4.7+ conversion — P4: presentation + template wiring | open (needs-approval) | current: P4 of the conversion staging — presentation + template wiring per `docs/migration/roadmap.md` (the migration roadmap's staged points) — the template path wires (entry, SceneLoader flow, menu family, music controller, settings bindings, theme retirement) — own spec on the store record |
| 5 | Engine reference and asset acquisition plumbing — umbrella over recomposed parts (engine reference #15; asset acquisition plumbing #14) | open (needs-approval) | umbrella; closes when its parts close — grounded in #1's content-gate context (its own §5) |
| 14 | Asset acquisition plumbing — manifest-driven itch.io fetch + inventory/attribution checker (part of #5) | open (needs-approval) | #5's acquisition part — own §5 table (its #4 row marked not needed for this deliverable) |
| 15 | Curated Godot engine reference (part of #5) | open (needs-approval) | #5's reference part — own §5 table |
| 18 | Game-folder naming default — rename my-game to the game's name across this repo's surfaces | open (spec-validated) | the standing naming contract for the surfaces above — its deliverable landed as PR #19 (post-merge closure pending); its §5 names the five open records it amends (#4, #9, #3, #11, #14) with the satisfied grounds (#1 identity, #12 extraction rule, #2/#6/#8 historical) — own §5 table |

## Not yet spec'd

Deliberate deferrals, recorded in the store but not yet spec'd — never tickets here:

- Mohegan language-content replacement (word/audio) — gated by the entry-canon rule, the consultation register, and the tribal-property gate (cites: #1 gates R-5/R-7/R-8)
- The Godot 3.x→4.7+ conversion's later phases — P5 on `docs/migration/roadmap.md` (the migration roadmap's staged points): file at the point's selection per the rolling workflow contract (P1 delivered as PR #26; P2 delivered as PR #29; P3 delivered as PR #32; P4's ticket is #33 — spec'd; the #23 TileMap deprecation record closed 2026-12-03 on its resolution grounds) (cites: #24 design of record)
- The audio-pipeline workstream (cites: #1 §2 staging sentence)
- Export presets (android/html5/tv) (cites: #4/#11 exclusion records)
- itch publishing (cites: #4/#11 exclusion records)

## Updating this roadmap

This document must stay current, and it is designed to:

- The local issue store is the source of truth. This document is its derived view — every number, work line, state, ordering ground, and staging line above is extracted from it.
- Any workflow that changes a ticket's state (filing, split, approval, closure) updates the affected rows in the same flow.
- Adding a ticket, changing a state, converting a staging line into a spec, or closing work: change the store first, then change the matching row here in the same change — re-running the extraction is the update mechanic, not a separate audit.

Nothing here authorizes the sequenced work's implementation; the tickets and the pipeline own that.
