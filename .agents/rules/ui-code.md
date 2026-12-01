---
name: ui-code
description: Rules for UI code — no game state ownership, localization-ready
---

# UI Code Rules

## No Game State Ownership
- UI nodes MUST NOT store or own gameplay state (health, score, inventory data)
- UI reads state from signals or an event bus — it does not hold the source of truth
- UI MUST NOT modify gameplay state directly — emit signals for the gameplay layer to handle
- UI code MUST NOT contain gameplay logic (damage calculations, AI decisions, etc.)

## Localization-Ready
- All user-facing strings MUST use `tr()` — no hardcoded display strings
- String formatting MUST use placeholders (`{0}`, `{1}`) not concatenation
- Text length assumptions MUST NOT be hardcoded — translated strings vary in length
- Use `autowrap` and `expand` flags on text containers to handle variable-length text
