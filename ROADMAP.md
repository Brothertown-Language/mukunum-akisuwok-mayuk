# Mukunum Akisuwok Mayuk — project roadmap

The Modern Mohegan numbers maze. This document is the standing view of the project's staged work, derived from the repository's issue store (`.issues/`): every ticket's number, work, state, and ordering ground below is extracted from its store record. Sequencing is dependency-informed — the grounds cite the records that state them. Delivered tickets (closed state) are listed first because their work no longer gates anything; pending tickets follow in dependency order; #2 is the environment umbrella, open until its last part (#9) closes.

| # | Work | State | Ordering ground |
|---|---|---|---|
| 1 | Project identity and language-content governance — the Modern Mohegan numbers maze (mukunum-akisuwok-mayuk) | closed | prerequisite for #4, #11, #12 — cited by their §5 tables (delivered: closed) |
| 6 | Game-studio agent scaffolding (.agents/) | closed | no recorded prerequisite (delivered: closed) |
| 8 | Godot 4.7-stable binary + gdmcp CLI provisioning (part of #2) | closed (none) | prerequisite #4, #9, #11 — cited by #4 §5, #9 §5, #11 §5 (delivered: closed) |
| 2 | Godot 4.7-stable dev environment — vendored binary, engine-lifecycle launcher, gdmcp agent control path | open (needs-approval) | prerequisite for #3 — cited by #3 §5 (umbrella over parts #8, #9; closes when both close, per its own record) |
| 4 | Godot 4.7+ project baseline — my-game/ skeleton + maaacks template scaffold | open (needs-approval) | prerequisite #8, #1 — own §5 table; prerequisite for #3, #9, #11, #12 — cited by their §5 tables |
| 9 | Godot engine launcher + godot_mcp plugin integration (part of #2) | open (needs-approval) | depends on #4, #8 — own §5 table |
| 3 | gdUnit4 headless test harness | open (needs-approval) | depends on #2, #4 — own §5 table |
| 11 | Cherokee Numbers Maze — Godot 3.x→4.7+ code port | open (needs-approval) | depends on #4, #3, #8, #1 — own §5 table |
| 5 | Engine reference and asset acquisition plumbing | open (needs-approval) | no recorded prerequisite (its own record marks the #4 row not needed for this deliverable) |
| 12 | Project ROADMAP.md — evergreen staged-work sequence document | open (needs-approval, documentation) | this document's spec — depends on #1, #4, #11 — cited by its own §5 content-source rows |

## Not yet spec'd

Deliberate deferrals, recorded in the store but not yet spec'd — never tickets here:

- Mohegan language-content replacement (word/audio) — gated by the entry-canon rule, the consultation register, and the tribal-property gate (cites: #1 gates R-5/R-7/R-8)
- The audio-pipeline workstream (cites: #1 §2 staging sentence)
- Export presets (android/html5/tv) (cites: #4/#11 exclusion records)
- itch publishing (cites: #4/#11 exclusion records)

## Updating this roadmap

This document must stay current, and it is designed to:

- The local issue store is the source of truth. This document is its derived view — every number, work line, state, ordering ground, and staging line above is extracted from it.
- Any workflow that changes a ticket's state (filing, split, approval, closure) updates the affected rows in the same flow.
- Adding a ticket, changing a state, converting a staging line into a spec, or closing work: change the store first, then change the matching row here in the same change — re-running the extraction is the update mechanic, not a separate audit.

Nothing here authorizes the sequenced work's implementation; the tickets and the pipeline own that.


