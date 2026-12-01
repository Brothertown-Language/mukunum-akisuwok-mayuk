---
name: gameplay-code
description: Rules for gameplay code — data-driven values, delta time, no UI references
---

# Gameplay Code Rules

## Data-Driven Values
- All tunable gameplay values (damage, speed, cooldown, etc.) MUST be defined in resource files, not hardcoded
- Use `@export` variables on nodes for per-instance overrides
- Constants are acceptable for mathematical/derived values (e.g., `PI`, `GRAVITY * 2`)

## Delta Time
- All per-frame movement, interpolation, and timer logic MUST use `delta`
- `process(delta)` and `physics_process(delta)` signatures must consume the parameter
- Do NOT cache `delta` in member variables — pass it through the call chain

## No UI References
- Gameplay code MUST NOT import or reference UI scene paths, Control nodes, or UI signals
- Use signals or an event bus to communicate state changes to the UI layer
- UI-specific logic belongs in `ui-code.md` domain
