# BUG REPORT — the settings page's row line height is inconsistent between the active and inactive rows

**Filed:** 2026-12-09 (the live dev-review session's findings, reported by the developer)
**Remote:** https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/64
**State:** filed — awaiting triage (triage owns the work-entry conversion or routing verdict)
**Observed on:** trunk `5d57014` (post-#52 presentation merge), the 2026-12-09 live-display dev-review session

## Problem

The developer: "the line height on the settings page is inconsistent between active line and inactive lines" — the focused (active) volume row renders a different vertical line height than the unfocused rows on the Options page.

## Scope

The options menu surface's row rendering (`mukunum-akisuwok-mayuk/scenes/menus/options/`) — a focus-state-dependent line-height/spacing divergence in row layout or theme values; triage confirms the exact node/theme source.

## Requirements (as filed — conversion owns their spec form)

- R-1: The options page's rows SHALL render a consistent vertical line height across the active and inactive states — focus changes do not shift the row's line spacing.

## Impact

Player-facing visual polish defect on a core menu surface, visible every Settings visit. The same focus-state row-rendering class may touch other menu lists (the slot-select divergence is filed separately: mukunum-akisuwok-mayuk#67).

## Evidence

- Observed live during the 2026-12-09 dev-review session.

## User Intent / Original Prompt

- "bug reports. they need to be filed for triage."
- "the line height on the settings page is inconsistent between active line and inactive lines"
