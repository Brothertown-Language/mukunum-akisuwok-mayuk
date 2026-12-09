# BUG REPORT — the about screen plays scroll sounds when it should not

**Filed:** 2026-12-09 (the live dev-review session's findings, reported by the developer)
**Remote:** https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/66
**State:** filed — awaiting triage (triage owns the work-entry conversion or routing verdict)
**Observed on:** trunk `5d57014` (post-#52 presentation merge), the 2026-12-09 live-display dev-review session

## Problem

The developer: "the 'about' screen makes sounds for scrolling when it should not." The about screen's scroll interaction emits UI sounds the design does not call for.

## Scope

The about surface (`mukunum-akisuwok-mayuk/scenes/menus/about/`) and the scroll interaction path it renders; triage confirms whether the sound source is shared with the how-to-play surface's scroll sound (filed separately: mukunum-akisuwok-mayuk#65).

## Requirements (as filed — conversion owns their spec form)

- R-1: The about screen SHALL stay silent on scroll — no UI sound effects fire from its scroll interactions.

## Impact

Player-facing noise defect on a credits/documentation surface; possibly one root cause shared with the how-to-play scroll sound.

## Evidence

- Observed live during the 2026-12-09 dev-review session.

## User Intent / Original Prompt

- "bug reports. they need to be filed for triage."
- "the 'about' screen makes sounds for scrolling when it should not."
