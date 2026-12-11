# Godot Networking — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11 — no 4.8 delta items named for this surface (the stated facts are 4.8-stable currency; the sweep's check instrument confirms)

## What Changed Since ~4.3 (Agent Cutoff)

### 4.7 Changes
- No networking breaking entries in the 4.6→4.7 official migration guide;
  the curated 4.7 changelog's multiplayer section carries hardening fixes rather
  than API changes. Treat existing 4.5/4.6-era facts as current; consult the
  live changelog (VERSION.md source list) when touching multiplayer code.

### 4.5 / 4.6 Changes
- 4.6: no multiplayer breaking entries (UI dual-focus and rendering dominate)
- 4.5: scene-replication-era API was already stable; `MultiplayerSpawner` /
  `MultiplayerSynchronizer` contracts unchanged since their introduction

## Current API Patterns

### High-Level Multiplayer
```gdscript
# MultiplayerAPI default peer: multiplayer.multiplayer_peer = peer
# ENetMultiplayerPeer for server/client; .create_server(port, max_clients)
# or .create_client(addr, port); errors surface from the create itself.
```

### RPCs
```gdscript
@rpc("any_peer", "call_local", "reliable")
func do_hit(point: Vector3) -> void: ...

# Call shape: do_hit.rpc(pos) or do_hit.rpc_id(peer_id, pos).
# Authority filtering: multiplayer.get_remote_sender_id() inside handlers.
```

### MultiplayerSpawner and MultiplayerSynchronizer
```gdscript
# Spawner: .spawn_path + auto-spawn list or a spawn_function override.
# Synchronizer: .replication_config (SceneReplicationConfig) — set
# properties to sync; authority property gates writes.
```

### SceneMultiplayer Configuration
```gdscript
# Auth + peer polling on SceneMultiplayer; custom authenticators for
# session-side identity; server_relay toggles direct peer relays.
```

## Common Mistakes
- Registering RPCs after the node leaves the tree — RPC config is
  tree-scoped; keep `@rpc` methods on nodes that exist on both ends
- Trusting remote input without `get_remote_sender_id()` authority checks —
  `any_peer` means any peer by design
- Spawning under paths that differ between peers — the spawner's
  `spawn_path` must resolve identically on every peer
- Assuming RPC channel ordering guarantees across unreliable configs — pick
  `"reliable"` when order matters; mixed-channel ordering is not guaranteed
- Forgetting `call_local` when the server itself needs to run the handler

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
