# BUG REPORT — the slot-select page's line height is inconsistent between active and inactive slots

**Filed:** 2026-12-09 (the live dev-review session's findings, reported by the developer)
**Remote:** https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/67
**State:** filed — awaiting triage (triage owns the work-entry conversion or routing verdict)
**Observed on:** trunk `5d57014` (post-#52 presentation merge), the 2026-12-09 live-display dev-review session

## Problem

The developer: "the line height on the select game slot page is inconsistent between active slots and inactive slots" — focused (active) slots render a different vertical line height than unfocused ones on the slot-select page.

## Scope

The slot-select surface's slot-row rendering (`mukunum-akisuwok-mayuk/scenes/menus/slot_select/`) — the same focus-state line-height divergence class as the options page's rows (filed separately: mukunum-akisuwok-mayuk#64); triage confirms whether one root cause covers both.

## Requirements (as filed — conversion owns their spec form)

- R-1: The slot-select page's slots SHALL render a consistent vertical line height across the active and inactive states — focus changes do not shift the slot's line spacing.

## Impact

Player-facing visual polish defect on the page every game start passes through; possibly one root cause shared with the options-page row divergence.

## Evidence

- Observed live during the 2026-12-09 dev-review session.

## User Intent / Original Prompt

- "bug reports. they need to be filed for triage."
- "the line height on the select game slot page is inconsistent between active slots and inactive slots"
