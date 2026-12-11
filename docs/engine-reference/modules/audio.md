# Godot Audio — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11

## What Changed Since ~4.3 (Agent Cutoff)

### 4.8 Changes
- **Audio-stream data accessors reworked** — the data-length accessors are
  removed in favor of vector size; `AudioStreamMP3.clear_data()` removed
  (GH-118870, GH-120944); `_get_stream_name` deprecated (GH-120242) —
  audio code reading buffered-data length reworks to the vector API
- **`Limiter` dropped from the effect list** (GH-120271) — effect-chain
  setups referencing it rework
- PulseAudio driver fixes: mutex unlock (GH-120352) and input-latency
  reduction (GH-125333); no CLI/audio-driver flag changes (the
  `--audio-driver PulseAudio` route is unchanged — verified against the
  migration guide + changelog, 2026-12-10)

### 4.7 Changes
- **`AudioStreamPlayer.area_mask` default 1 → 0** — the highest-impact silent
  behavior change of 4.7: with an area bus override in play and a
  default-area player, the override no longer applies (GH-107679)
- **`AudioEffectSpectrumAnalyzer.tap_back_pos` removed** (GH-114355);
  analyzer values stopped jittering
- Additive: `request_particles_process`-style residual seeking landed for
  particles, not audio — no other audio signature breaks

### 4.6 / 4.5 Changes
- No audio subsystem breaking entries in the 4.5→4.6 or 4.4→4.5 official
  migration guides — audio facts below are stability-level, not version-level

## Current API Patterns

### Playing Audio
```gdscript
# AudioStreamPlayer (2D/3D variants): .stream, .play(), .autoplay
# Bus assignment: .bus = &"Music"; bus overrides from areas rely on area_mask!
```

### 3D Spatial Audio
```gdscript
# AudioStreamPlayer3D: .unit_size / .max_db / attenuation model on the player;
# listener via Camera3D (AudioListener3D if camera is not the listener).
# Area3D.bus override + AudioStreamPlayer: set area_mask explicitly (4.7).
player.area_mask = 1  # keep areas overriding the bus audible
```

### Audio Buses
```gdscript
# Layout file: default_bus_layout.tres; runtime: AudioServer.get_bus_index(&"SFX")
# Effects per bus via AudioServer.add_bus_effect(idx, AudioEffectX.new())
# Spectrum: AudioEffectSpectrumAnalyzer — no tap_back_pos anymore (4.7).
```

### Object Pooling for SFX
```gdscript
# One-shot SFX: pool N AudioStreamPlayer nodes, cycle .stream + .play();
# polyphony via AudioStreamPolyphonic instead of spawning players per shot.
```

## Common Mistakes
- Leaving `area_mask` at its 4.7 default (0) while expecting area bus
  overrides to fire — set it to 1 (or a real mask) (GH-107679)
- Reading `tap_back_pos` off a spectrum analyzer — removed in 4.7
- `AudioServer` bus assumptions after adding buses at runtime — re-query
  with `get_bus_index` after layout changes rather than caching indices
  across scene changes
- Expecting Jolt-side physics changes to touch audio — they do not (2D audio
  unaffected; the 4.7 physics reworks are physics-only)

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
