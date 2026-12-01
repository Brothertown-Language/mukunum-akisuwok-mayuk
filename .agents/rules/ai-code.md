---
name: ai-code
description: Rules for AI/behavior code — performance budgets, debuggability
---

# AI Code Rules

## Performance Budgets
- AI update frequency MUST be throttled — not every entity needs to think every frame
- Pathfinding queries MUST use a maximum distance or node limit
- State machine transitions MUST be O(1) — no linear scans of all states
- Sensor/vision cone checks MUST use spatial partitioning, not brute-force distance checks

## Debuggability
- AI state machines MUST expose current state name via `@export` or a debug property
- Decision traces MUST be loggable via a debug toggle (not always-on)
- AI debug visualization (paths, vision cones, target indicators) MUST be toggleable as a group
- Use `push_warning()` for unexpected AI state transitions during development
