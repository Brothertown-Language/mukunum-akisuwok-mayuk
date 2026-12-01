---
name: prototype-code
description: Rules for prototype code — relaxed standards, README required
---

# Prototype Code Rules

## Relaxed Standards
- Prototype code is exempt from performance budget requirements
- Hardcoded values are acceptable for quick iteration
- Error handling MAY be minimal — focus on proving the concept
- Tests are NOT required for prototype code

## README Required
- Every prototype MUST have a README.md explaining: purpose, how to run, known limitations
- The README MUST state whether the prototype is active, archived, or abandoned
- Prototypes MUST be in the `experiments/` directory — not in ``
- When a prototype graduates to production code, ALL standard rules apply retroactively
