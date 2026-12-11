# Godot Rendering — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11

## What Changed Since ~4.3 (Agent Cutoff)

### 4.8 Changes
- **Depth buffer resolves after the transparent pass only when
  `access_resolved_depth` is true** (GH-124378) — depth-read effect chains
  re-check the access flag
- New-project-only defaults (no impact on this repo's stored settings):
  multi-bounce-occlusion rendering enabled (the migration guide states
  changed defaults apply to newly created projects only, verified
  2026-12-10)

### 4.7 Changes
- **HDR output**: `display/window/hdr/request_hdr_output` (+
  `window_is_hdr_output_supported()`); HDR screenshots via
  `Image.save_exr(..., color_image, max_linear_value)` (GH-118355/117800)
- **`LinearToSRGB` no longer clamps** to [0,1] in Mobile/Forward+ — pre-clamp
  in the graph where the old behavior is needed (GH-113956)
- **`AreaLight3D`** real-time rectangular lights (GH-108219);
  **`DrawableTexture2D`** direct texture drawing (GH-105701)
- `get_format()` hoisted from ImageTexture/PortableCompressedTexture2D to
  `Texture2D` (GH-109004); `sky_reflections/roughness_layers` default 7 → 8
- Viewport Scaling 3D `nearest` sampling option (GH-79731)

### 4.6 Changes
- **D3D12 default on Windows** for new projects (was Vulkan); existing
  projects unchanged
- **Glow processes before tonemapping** (screen blending) — old glow setups
  look different (GH-110671)
- **AgX tonemapper** white point/contrast controls; **SSR overhauled**

### 4.5 Changes (in training data — verify)
- **Shader Baker** (precompiled shaders, startup fix), SMAA 1x, stencil
  buffer, bent normal maps, specular occlusion

### 4.4 Changes (near cutoff — verify)
- `RenderingDevice.draw_list_begin` parameter cull + `breadcrumb` add
  (GH-98670)
- Shader texture parameter types `Texture2D` → `Texture` (GH-95126)
- `Particles.restart(keep_seed)` optional (GH-92089)
- 4.3: `Compositor` + `CompositorEffect` for post-processing

## Current API Patterns

### Post-Processing (4.3+)
```gdscript
# Compositor as child of WorldEnvironment/Camera3D; CompositorEffect
# resources per post-process step — NOT manual viewport shader chains.
```

### Anti-Aliasing Options (4.6+)
```gdscript
# Project Settings → Rendering → Anti Aliasing:
#   MSAA 2D/3D (hardware, costly) | Screen Space AA: FXAA / SMAA (4.5+)
#   TAA: best quality, motion ghosting
```

### Backend Selection (4.6+)
```gdscript
# Forward+ (desktop default), Mobile, Compatibility (GL 3.3 / WebGL 2).
# Windows default backend: D3D12 since 4.6 — new projects only.
```

### HDR Output (4.7)
```gdscript
# Set display/window/hdr/request_hdr_output; gate on
# window_is_hdr_output_supported(); screenshots: Image.save_exr().
# LinearToSRGB no longer clamps — clamp yourself for LDR-safe graphs.
```

## Common Mistakes
- Assuming Vulkan is the Windows default (D3D12 since 4.6, new projects)
- Using manual viewport chains instead of Compositor post-processing
- Passing `Texture2D`-typed expectations into shader default-parameter
  access — the base type is `Texture` since 4.4 (GH-95126)
- Assuming glow sits after tonemapping (4.6+ ordering)
- Skipping the HDR-capability check before enabling HDR output (4.7)

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
