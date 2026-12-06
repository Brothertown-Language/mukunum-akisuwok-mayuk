# SC-1 read evidence — per-topic substance-area comparison (2026-12-05)

The read instrument for SC-1's substance surface: each authored topic doc's
outline vs its reviewed counterpart's substance areas (the counterpart source:
the reviewed reference checkout `catacomb-paws/docs/engine-reference/`,
README + godot/ subtree, 4.6-era snapshot verified 2026-02-12 — read live
2026-12-05 in the authoring session). Adaptation latitude is the spec's own
(SC-1: "adaptation allowed, renaming allowed"); the comparison checks each
counterpart substance area is covered, with prose under every outlined area.
The mechanical part (links, presence, version statements, subtree-prose) ran
in `checker-green.txt` (exit 0).

| Deliverable doc | Counterpart substance areas | Verdict |
|---|---|---|
| README.md | rationale (training-cutoff), structure, how agents use (ordered consumption), maintenance (when/how to update + quality rules) | covered — opening rationale; ## Structure tree; ## How agents use these files (numbered 5-step order + live-verification note); ## Maintenance (### When to update incl. the KDD-2 sweep; ### How to update incl. re-run of the committed checker; ### Quality rules incl. 150-line budget, Last-verified dating, citation discipline, document-differences-only) |
| VERSION.md | version table, knowledge-gap warning, post-cutoff timeline, verified sources | covered — table carries the binary pin + pin provenance; ## Knowledge Gap Warning reworded for the agent-audience; timeline extended to 4.7 (release 2026-06-18) with point-release lineage; ## Verified Sources carries the canonical URL set incl. the 4.7 migration guide |
| breaking-changes.md | per-version-transition change tables at risk levels | covered — four transitions (4.6→4.7 HIGH from the live-fetched official migration guide; 4.5→4.6; 4.4→4.5; 4.3→4.4) + 4.7 changed-defaults note; GH-cited rows; the counterpart's 4.2→4.3 row set predates the training-cutoff floor and is not re-documented (the entrypoint's document-differences-only quality rule) |
| deprecated-apis.md | classes lookup, methods/properties lookup, patterns lookup | covered — three counterpart tables kept (Nodes & Classes; Methods & Properties; Patterns) + a GDExtension table added for the 4.7 API moves; the 4.7 upstream deprecation scan added (type_exists with its not-stated-upstream gap disclosed verbatim) |
| current-best-practices.md | version-tagged practice sections with code examples | covered — every counterpart practice section (GDScript, Physics, Rendering, Accessibility, Animation, Resources, Navigation, UI, Editor Workflow, Platform) present at its version tag and extended with 4.7 additions; code examples (variadic form, typed-return override) |
| modules/animation.md | what-changed (versioned), current API patterns (AnimationPlayer/base-class, IK setup, BoneConstraint3D, AnimationTree), common mistakes | covered — 4.7/4.6/4.3–4.5 change layers; patterns: IK setup (4.6 chain), AnimationPlayer/AnimationTree base-class handling, blend spaces (4.7 add — counterpart's four areas are all accounted for: AnimationPlayer+AnimationTree merged into the base-class pattern, IK and BoneConstraint carried, blend-space named points replaces the 4.7-absent delta); 5 mistakes |
| modules/audio.md | what-changed, patterns (playing, spatial, buses, pooling), mistakes | covered — 4.7 layer (area_mask default HIGH-risk + tap_back_pos removal); all four pattern areas verbatim-mapped; 4 mistakes |
| modules/input.md | what-changed, patterns (actions, events, focus, gamepad), mistakes | covered — 4.7 device-ID constants layer with citation; four pattern areas; 4 mistakes |
| modules/navigation.md | what-changed, patterns (NavigationAgent3D, NavigationAgent2D, low-level query, avoidance, layers), mistakes | covered — 4.5 dedicated-server layer + fix-only 4.7 disclosure; all five pattern areas; 4 mistakes |
| modules/networking.md | what-changed, patterns (high-level, RPCs, spawner/synchronizer, SceneMultiplayer), mistakes | covered — 4.7 no-breaking-change disclosure (the migration guide carries none; stated as fact with the changelog pointer); four pattern areas verbatim-mapped; 5 mistakes |
| modules/physics.md | what-changed, patterns (engine selection, setup, raycasting), mistakes | covered — 4.7 Jolt-corrections layer + directed one-way collisions add; three counterpart pattern areas + the 4.7 one-way pattern; 5 mistakes |
| modules/rendering.md | what-changed, patterns (post-processing, AA, backend selection), mistakes | covered — 4.7 HDR/LinearToSRGB/AreaLight3D layer over the 4.6/4.5/4.4 layers; three pattern areas + HDR pattern; 5 mistakes |
| modules/ui.md | what-changed, patterns (theme/style, focus, foldable, recursive disable, localization), mistakes | covered — 4.7 ImageUnit/AccessibilityServer/offset-transforms/VirtualJoystick layer; all five pattern areas verbatim-mapped; 5 mistakes |

## Adaptation decisions recorded (divergences from the counterpart, not gaps)

1. **Engine-directory collapse** — the counterpart nests per engine
   (`godot/…`); this repo targets one engine, so the godot topic set sits at
   `docs/engine-reference/` directly (spec KDD-1; SC-1's own file set).
2. **4.2→4.3 transition dropped** — the counterpart's oldest transition table
   postdates neither the training-cutoff floor nor the 4.7+ reference target;
   re-documenting it would violate the entrypoint's document-differences-only
   quality rule. Post-cutoff coverage (4.3→4.4 onward) is complete.
3. **Shader parameter `Texture2D`→`Texture` row kept with citation** — the
   research pass could not corroborate it from release notes or the shading
   language doc; the 4.4→4.5 migration-guide fetch (2026-12-05, in-session)
   confirms it exactly (`Shader.get_default_texture_parameter` return and
   `set_default_texture_parameter` param; GH-95126) plus the VisualShaderNode
   typed-property widening. Carried with its citation; recorded here because
   it was the one low-confidence research gap, closed in-session.
4. **New-practice additions (no counterpart row)** — 4.7 additions that are
   forward-relevant (HDR output, AccessibilityServer move, device-ID
   constants, one-way direction, offset transforms, tween_await) enter the
   docs' existing areas; the counterpart predates 4.7 and carries none of
   them. These are 4.7-delta facts the reference exists to carry, not scope
   additions.
