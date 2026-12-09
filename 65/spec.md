# BUG REPORT — the how-to-play screen plays scroll sounds when it should not

**Filed:** 2026-12-09 (the live dev-review session's findings, reported by the developer)
**Remote:** https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/65
**State:** filed — awaiting triage (triage owns the work-entry conversion or routing verdict)
**Observed on:** trunk `5d57014` (post-#52 presentation merge), the 2026-12-09 live-display dev-review session

## Problem

The developer: "the 'how to play' screen makes sounds for scrolling when it should not." The how-to-play screen's scroll interaction emits UI sounds the design does not call for.

## Scope

The how-to-play surface (`mukunum-akisuwok-mayuk/scenes/menus/how_to_play/`) and the scroll interaction path it renders; triage confirms whether the sound comes from the scene's own nodes or a shared scroll/focus sound handler.

## Requirements (as filed — conversion owns their spec form)

- R-1: The how-to-play screen SHALL stay silent on scroll — no UI sound effects fire from its scroll interactions.

## Impact

Player-facing noise defect on a documentation surface. The shared-cause check may cover the about surface (filed separately: mukunum-akisuwok-mayuk#66) and any other scrolling menu body.

## Evidence

- Observed live during the 2026-12-09 dev-review session.

## User Intent / Original Prompt

- "bug reports. they need to be filed for triage."
- "the 'how to play' screen makes sounds for scrolling when it should not."
