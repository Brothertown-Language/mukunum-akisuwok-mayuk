---
name: engine-code
description: Rules for engine-level code — zero allocs in hot paths, thread safety
---

# Engine Code Rules

## Zero Allocations in Hot Paths
- `_process(delta)` and `_physics_process(delta)` MUST NOT allocate memory
- Preallocate arrays, dictionaries, and objects in `_ready()` or `_init()`
- Use object pooling for frequently spawned/despawned entities
- Avoid string concatenation in hot paths — use `StringBuilder` equivalents or preformatted strings

## Thread Safety
- All code running in worker threads MUST use `Mutex` or `Semaphore` for shared state
- Use `call_deferred()` to communicate from threads back to the main thread
- Do NOT access scene tree nodes from worker threads
- Worker thread pools MUST be initialized at startup and reused — no thread creation per-frame
