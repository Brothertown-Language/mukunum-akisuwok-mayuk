---
name: shader-code
description: Rules for shader code — naming conventions, performance targets
---

# Shader Code Rules

## Naming Conventions
- Shader files use `snake_case` with `.gdshader` extension
- Uniform names use `snake_case` — no Hungarian notation
- Varying names use `v_` prefix (e.g., `v_uv`, `v_normal`)
- Constants use `UPPER_SNAKE_CASE`

## Performance Targets
- Fragment shaders MUST target ≤ 50 instructions on mobile-class GPUs
- Texture samples in fragment shaders MUST be minimized — prefer vertex-shader sampling
- Conditional branches in fragment shaders MUST be avoided — use `mix()` and `step()` instead
- Compute shaders MUST declare a fixed workgroup size
