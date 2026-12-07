# [SPEC] Render-parity amendment landing — every player-visible surface renders as the 3.x app; the menu behavior replicates under the maaack framework

**Problem Statement.** PR #45 merged the review unit with the startup screen and menu still template-styled: the app's main menu rendered on an empty black background with no backdrop art, carrying the template's literal "Subtitle" placeholder and a "v0.0.0" version label, wearing the in-game theme where the 3.x menus wore their own menu theme, rendering the theme-default-sized text at the engine's ~16px default (the 3.x DynamicFont resources bake their size; the converted FontFile carriers lost it — at the 4K capture conditions the whole menu measured a 123x143 px patch, unreadable), and with instant menu swaps where the 3.x application faded between menus; additionally the port's borderless fullscreen rendered the design at the monitor's native resolution with center-crop behavior at wide displays, where the 3.x's fullscreen switches the video mode to the design resolution. The rendered amendment that answers the developer's app review is implemented, gate-green, and verify-PASS on the working chain and not on trunk.

**Root Cause / Motivation.** The port's maaack-takeover flow passed its takeover-scoped criteria, and the developer's same-day app review then surfaced the layers the takeover's instruments had not observed: the template's own surface shell, the theme-carrier difference, the cross-generation font-model shift (the 3.x resource-baked font sizes versus the 4.x theme-level sizing), the display-mode semantics, and the absent fade behavior. The amendment implemented exactly those layers; the landing of already-verified content onto the post-merge trunk is this record's deliverable.

**Approach Chosen.** The verified amendment content lands: the main-menu override's composition keys (the delivered menu theme carrier `themes/menu-theme.tres` with the source default font sizing; the washed background art behind the menu content; the source title text "Cherokee Numbers Maze" with the template's runtime auto-fill neutralized; the Subtitle/Version chrome hidden), the menu family's carrier re-point with the backdrop restored to full-rect anchors, the game-owned `MenuSwapFade` (serialized swaps, wired across the flow edges), the start menu's music player streaming the ported source menu track, and the display-window settings replicating the 3.x's exclusive-fullscreen mode switch to the design resolution.

**Alternatives Considered & Why Discarded.**
- *Amend the closed #43 record in place* — discarded: the record was delivered and closed at revision time; the delivered-record gate routes unnamed requirements to a new record, which this is.
- *Re-derive the landing from scratch* — discarded: the content is implemented and verified (the pre-split loops' receipts bind); re-derivation would discard executed verification of the same criteria.
- *Carry font sizes as per-control overrides instead of the theme default* — discarded: the 3.x's own model sizes the start-menu surface through the theme default (its `default_font` = the 96-scaled resource); the carrier's `default_font_size` is the faithful 4.x idiom, and the per-control overrides that the sub-menu surfaces already carry ride unchanged.

**Key Design Decisions.**
1. The criteria set carries invariant from the validated amendment (the store's #43 record rounds: spec rounds 5–7, the plan amendment rounds, and the round-4 verify PASS all executed against this content pre-split; the receipts bind there); this record's own additions (the display and font-model criteria from the 4K dev-review triage) join it as recorded below.
2. The landing rides one PR onto the post-merge trunk; the branch's tree is content-identical to the verified state by construction and by diff.
3. The delivered title text is the 3.x render's text ("Cherokee Numbers Maze"); the record states the criterion, and the divergent pre-fix title is the state this change replaces.

**User Intent / Original Prompt.**
- 2026-12-07 (chat): "the startup screen/menu is not the same as the ported original's startup screen/menu" — the app-review observed failure.
- 2026-12-07 (chat): "all scenes need to render the same as the 3.x app; but the new maack framework is to be used; behavior is to be replicated; code is *NOT* to be cargo-culted."
- 2026-12-07 (chat): "the display is NOT the same as the 3.x version; all the scaling is wrong and nothing can be read on the main menu." — the 4K-display observed failure (the font-model and display-mode layers).
- 2026-12-07 (chat): "compare component dimensions not just full screen stretch" — the comparison instrument's component-level bar.
- 2026-12-07 (chat): "run the app for dev review" → the 4K Xvfb testing directive: "test both 3.x and the 4.x in 4k xvfb (make this xvfb resolution default per sop)".
- 2026-12-07 (chat): "you wouldn't have these issues if you did a compare check with 3.x screen shot vs 4.x screen shot in a sub-agent" — the directed verification instrument: every view-class verdict = a numeric 3.x-vs-4.x compare in a sub-agent, never an eye-read pass.
- 2026-12-07 (chat): "the menu move audio has stopped working; is the options screen properly sync'ed with the stored settings? are the stored settings properly applied on app startup?" — the dev-review observed failure and questions (the audio/behavior amendment).
- 2026-12-07 (chat): "remediate and revise spec and update PR" — the remediation, spec-revision, and PR-update authorization.
- 2026-12-07 (chat): "the player icon appears to be scaled incorrectly" (+ the in-game screenshot; then) "or b) the physics box is the wrong size" — the dev-review observed failure with its two-candidate framing (the screenshot ground).
- 2026-12-07 (chat): "there is a weird vertical defect/line" (+ the screenshot; then) "the line does not move with the char" — the dev-review observed failure: a thin dark vertical line through the level view, screen-anchored.
- 2026-12-07 (chat): "file spec and stack fix into PR" — the spec-amendment and stack-into-PR authorization for the vertical-line fix.
- 2026-12-07 (chat): "the challenge at the bottom of the screen on the HUG is not readable" (+ the screenshot: white Cherokee syllabary over the light floor) — the dev-review observed failure: the HUD's bottom-center challenge label renders without its outline.

## Not Included

- Anything beyond the amendment's own content: no rework of the delivered #43/#44 surface (the merge's recorded content stands; this record's landing adds the amendment delta only).
- The loop history's relocation: the pre-split rounds' receipts stay on the #43 record (the record rule); this record's validation record carries its own post-split rounds.
- Per-control font-size re-authoring on the sub-menu surfaces: their delivered override-carried sizes passed their recorded pairs and are not re-touched.
- The framework music controller's stream-player clone-swap defect (`add_child()` during setup — the running session's recorded error): an upstream template bug, reported to the developer, remediated in neither this record nor this PR.

## Requirements

- **R-1.** Every player-visible surface SHALL render as the 3.x application renders it under identical capture conditions (fresh Xvfb virtual displays on both sides, identical pinned resolution — the 4K server per the directive): the start menu, slot-select, Options, How to Play, About, and the pause menu each carry the source surface's visual composition — the source menu backdrop (the washed background art) behind the menu content on every menu surface, the source menus' theme carrier (`themes/menu-theme.tres`, the carrier of the source default font sizing), the source title text, and no template-look chrome (the Subtitle placeholder and version label absent from the render). The level surface's render parity is #44's standing criterion. (Trace: the developer's 2026-12-07 directives; the app-review rendered delta.)
- **R-2.** The app's menu-swap edges SHALL replicate the source's fade-out-in behavior as the source presented menu screens (the boot menu presentation, menu↔slot-select, sub-menu open/close, game→menu): a game-owned fade (4.x Tween idiom, not the source code carried) fades the outgoing surface out and the incoming surface in, serialized when swaps overlap. (Trace: "behavior is to be replicated"; the 3.x `show_ui` FadeOutIn.)
- **R-3.** The start-menu surface SHALL carry the source's menu-audio behavior: it plays the source menu-music track (the ported `audio/music-startmenu` asset) while presented, and control activation carries the framework's UI sound feedback. (Trace: "behavior is to be replicated"; the source `_Music`/`_SoundFx` arrangement.)
- **R-4.** The app's display behavior SHALL replicate the 3.x application's: the window mode switches the display to the design resolution (1920x1080; `window/size/mode = 4`, the 4.x equivalent of the source `fullscreen = true`), so the presented content fills the display through the display's own mode. (Trace: the 4K-display observed failure; the 3.x/4.x display-config comparison.)
- **R-5.** The menu surfaces' theme carrier SHALL carry the source fonts' sizing (the theme's `default_font_size = 96`, the 4.x carrier of the 3.x resource-baked font size), so the theme-default-sized controls render at the source's component dimensions. (Trace: the 4K-display observed failure; the cross-generation font-model comparison.)
- **R-6.** The app's menus SHALL carry the source's menu navigation-audio behavior: every menu selection move plays the source move effect (`box_moved`, the source `Consts.fx.box_moved`) audibly — on the source-mechanism menus through the ported `update_buttons()` cycle, and on the framework's focus-navigated main menu through a delivered move hook; the SoundFx chain resolves with the in-tree 2D listener the source's app root provided (its `Main.tscn` Camera2D), so the positional `AudioStreamPlayer2D` nodes are audible at every presented menu. (Trace: the developer's 2026-12-07 report "the menu move audio has stopped working"; the 3.x-vs-port menu-side scene comparison — the app-root camera present in the source, absent in the port's menu layer.)
- **R-7.** The app SHALL apply the stored settings to the audio buses at application startup, before any playback: the boot path reads the stored `global-settings.json` and drives Master/Music/Fx with the same setters the source's application entry called at boot (`Utils.setMasterVolume/setMusicVolume/setFxVolume`), so the presented menus play at the stored levels without requiring a level visit. (Trace: the developer's 2026-12-07 question "are the stored settings properly applied on app startup?"; the source `Main.gd:53-55` boot-apply comparison — in the port the applying script is the game host, reached only after a level starts.)
- **R-8.** The player's physical body SHALL carry the source capsule's dimensions: the source `CapsuleShape2D` (radius 34.0, mid-section 26.0 — a 68-wide, 94-tall total box against the 96px sprite frame) ports as `radius = 34.0` + `height = 94.0` under the 4.7 semantics (the height is total-inclusive; the source mid-section value is the conversion's 13-radius carrier's defect). (Trace: the developer's 2026-12-07 report "the player icon appears to be scaled incorrectly" / "or b) the physics box is the wrong size"; the 3.x-vs-port `Player.tscn` comparison — the only conversion-touched value was the radius, untouched since `038ca42`.)
- **R-9.** The in-level HUD SHALL render no visible vertical separator line: the source's stretched `VSeparator` carriers drew nothing (the 3.x default theme produced no visible separator line for them — the 3.x fixture's screen-center column is flat), and the port's 4.7 default-theme fallback (`StyleBoxLine color=(0.5,0.5,0.5,1.0) thickness=1 vertical=true`) draws a gray 1px line through each stretched separator's horizontal center (the half-width column). The delivered HUD overrides the visible HUD separators' `separator` stylebox with an empty StyleBox, replicating the source's effective appearance. (Trace: the developer's 2026-12-07 report "there is a weird vertical defect/line" / "the line does not move with the char"; the theme-liveness probe — `game-theme.tres` carries no `VSeparator`/`separator` row, so the HUD fell back to the engine default.)
- **R-10.** The HUD's outlined-font text SHALL carry its source outline rendering: the source's outline lived on the font resources (`CherokeeHandone-64-outlined`: size 3 / 96-outlined: size 4, black) and moved to per-control overrides in 4.7, where the converter's resave dropped it — the delivered HUD sets `font_outline_color` black + `outline_size` on the TL (10), Score (12), and Challenge (10) labels, values chosen by the engine outline-probe instrument (the 4.x stroke ≈ half the requested size; the 8/12 values land the source's ~3px/~4px solid rings). (Trace: the developer's 2026-12-07 report "the challenge at the bottom of the screen on the HUG is not readable" (+ the screenshot: white syllabary over the light floor); the 3.x's font .tres rows vs the port's.)

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The start menu renders as the 3.x start menu under identical Xvfb capture conditions: the mean-abs pixel diff within the recorded bound (the recorded post-fix pair: 12.31/11.05, from the pre-fix ground 173.96/173.65; bound 40) | behavioral | dual Xvfb captures (the fixture frame vs the port capture) through the delivered metric; frames + metrics bind from the #43 record's evidence (`43/evidence/render-parity-triage-20261207.md`) |
| SC-2 | Slot-select, Options, How to Play, About, and the pause menu each render as their 3.x counterparts within the recorded bounds (the recorded post-fix pairs: 6.50, 18.72, 12.78, 6.53, 17.98) | behavioral | the same dual-capture instrument per surface; the executed pair table + frames bind from the #43 record's evidence |
| SC-3 | The menu-swap edges carry the fade: each edge class (boot presentation, menu→slot-select, sub-menu open/close, game→menu) shows the fade window, serialized on overlap | behavioral | at each driven edge, the overlay's tween running + its overlay alpha sequence sampled at two instants recorded to trace evidence (the receipt-bound sample: the 0.799 mid-swap live sample recorded at the #43 record's evidence; the multi-edge classes' drives recorded in the verify narrative) |
| SC-4 | The presented start menu plays the ported source menu track (the stream resource + playing state) and a driven control activation carries the framework's UI sound feedback | behavioral | runtime audio reads (the streamed resource path + the playing state at the presented menu) + the UI-sound state sampled at a driven button activation |
| SC-5 | The theme carrier's composition resolves structurally: the backdrop behind the content on the main menu and every framework sub-menu; no Subtitle/Version chrome on any player-visible surface; the runtime title text "Cherokee Numbers Maze" | structural | tscn inspection + the in-trace reads (the chrome nodes' hidden states, the backdrop instance per surface, the presented title text) |
| SC-6 | The app's presented content's component dimensions match the 3.x comparison's recorded fractions at the 4K Xvfb capture conditions (the button stack 39.9% of the frame height vs the 3.x's 40.0%; the content extents per the recorded table) under the 3.x's display behavior (the exclusive-fullscreen mode switch to the design resolution) | behavioral | the chained reads: the project-settings mode check (`display/window/size/mode` = 4) + the 4K dual-capture component-dimension comparison (the recorded table under `46/evidence/4k-component-comparison.md`) |
| SC-7 | The menu surfaces' theme carrier carries the source default font sizing: `default_font_size = 96`, and the presented start menu's title/button text renders at the source's component scale (the recorded extents) | structural | the theme resource's read (the property) + the component-dimension instrument on the captured frame |
| SC-8 | The committed default-gate suite passes with the probe's fade-spanned return-edge settle (its observable unchanged) | behavioral | `bash scripts/run-tests.sh` from the repo root — exit 0 (the executed receipts: 32/32 at the spec's revision; the amended suite records its own fresh receipt in this record's rounds) |
| SC-9 | A driven menu selection move plays the source move effect audibly: the driven move's Fx-bus peak samples above the audibility bound (−40 dB) at the presented menu, the in-tree `AudioListener2D` resolves on the shared menu base, and the framework main menu's focus moves carry the same hook (the `_SoundFx` instance + the driven focus change's play) | behavioral + structural | the driven-move runtime probe (the play + Fx-bus peak sample through the delivered chain, both a source-mechanism menu and the main menu) + the tscn structural rows (the listener on `BaseMenu.tscn`, the `_SoundFx` instance on the main menu) |
| SC-10 | The stored settings apply to the buses at application startup, before any playback: the boot receipt records Master/Music/Fx resolved from the stored `global-settings.json`, emitted from the delivered bootstrap before the menus' own audio starts, in a run that never visits a level | behavioral | the bootstrap's logged applied-values receipt at boot (the executed log output, grep-verified) + the startup-session's boot-order evidence (the autoload `_ready` precedes the menu scene entry) |
| SC-11 | The player's capsule carries the source dimensions under the 4.7 semantics: the on-disk rows `radius = 34.0` / `height = 94.0`, the engine's `get_rect()` returning the 68×94 total box, and the level-1 placement comparing to the 3.x's fixture within the recorded bounds (the sprite-to-tile ratio and the ground placement) | structural + behavioral | the tscn rows' read + the engine's `get_rect()` receipt (the executed probe output) + the directed compare instrument (the 3.x's level-1 fixture vs the port's played capture) |
| SC-12 | The in-level screen shows no vertical separator line: the screen-center column's mean luminance matches its neighborhood band and carries no >60-px dark run, the frame being otherwise identical to the pre-fix capture (the whole-frame diff confined to the erased column) | behavioral + structural | the center-column probe on the played captures (pre: 159 against band 192 with the 108..569 run; post: 193 against band 194, none) + the on-disk `theme_override_styles/separator` rows' read + the whole-frame diff bbox |
| SC-13 | The HUD's score and challenge text carry the source's outline rendering: the on-disk `theme_override_colors/font_outline_color` (black) + `theme_override_constants/outline_size` (TL 10 / Score 12 / Challenge 10) rows, and the played captures' pinned-shell ring measurements matching the 3.x fixture's (the score shells 1–3 within a 20 percent band: 127/121, 50/51, 36/31; the challenge's ring solid min-0 through shell 3 with the depth within the 1.5-shell band; the documented residual = the outer AA fringe shell) | behavioral + structural | the pinned-crop multi-shell instrument (the same fixed crops + shells across the 3.x fixture, the pre-fix and post-fix captures) + the engine outline-probe table (the 16-row size-to-ring mapping) + the on-disk rows' read |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| The #43 record's executed amendment rounds (the spec/plan validation + the round-4 verify PASS receipts, with the pre-split store `43/evidence/` captures) | The criteria set's grounding and the work's executed verification this record binds | satisfied |
| The trunk state (84c7121, the #45 merge) | The landing's base; the delta applies as the diff from the verified chain | satisfied |
| #31 (the gdmcp mandate), the delivered launcher Xvfb default (now the 4K server) | The authoring/runtime method already delivered | satisfied |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1, SC-2, SC-5 |
| R-2 | SC-3, SC-8 |
| R-3 | SC-4 |
| R-4 | SC-6 |
| R-5 | SC-7 (with SC-1's rendered corroboration) |
| R-6 | SC-9 |
| R-7 | SC-10 |
| R-8 | SC-11 |
| R-9 | SC-12 |
| R-10 | SC-13 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| The pre-split loops' receipts (the spec rounds 5–7, the plan amendment rounds, the verify round 4 PASS; the executed captures + the post-fix tables) | record + executed evidence | the #43 record's audit/validation.yaml + its evidence/render-parity-triage-20261207.md (+ the frame set) | read 2026-12-07 (the receipts bind per the recomposition's split note) |
| The delivered diff (the amendment's commits, tree-verified) | code | the working chain (the PR's head) | diff + the reviewer's verification 2026-12-07 |
| The post-merge trunk state | code | `origin/main` @ `84c7121` | fetch + read 2026-12-07 |
| The 4K dev-review triage (the font-model + display-mode findings, the component-dimension tables) | rendered evidence + executed numbers | `.issues/46/evidence/4k-component-comparison.md` | executed 2026-12-07 (both sides at the 4K Xvfb; the zero-writes discipline for the 3.x side) |
| The cross-generation font resources | code | the 3.x `fonts/CherokeeHandone-96.tres` (DynamicFont, size baked) vs the port's FontFile carrier stubs (the `cache/0/16/` scale rows) | read 2026-12-07 |

## Cost Frame

- **Per behavioral SC:** the Xvfb dual-captures + the runtime reads cost minutes each and are executed at the recorded conditions; re-running costs the same minutes; the criteria set is the instrument class already validated, re-runnable per its recorded method. Skipping a re-run leaves the receipts' currency resting on the recorded tables — the component-dimension additions re-ran this cycle.
- **SC-8's economics:** the committed suite's gate cost is the standing run.

## Edge Cases

- **Condition:** a swap is initiated while a fade runs. **Expected behavior:** the game-owned helper serializes (one transition completes before the next; no half-faded terminal state). **Resolution:** the recorded serialized mid-fade press.
- **Condition:** captures at mismatched resolutions/displays. **Expected behavior:** only same-resolution fresh-Xvfb captures compute the metric; a mismatch invalidates the capture. **Resolution:** the instruments' pinned-resolution records (now the 4K server).
- **Condition:** a display whose native resolution differs from the design's. **Expected behavior:** the display behavior replicates the source's (the mode switch to the design resolution), the content's components presenting at the design's proportions through the display's own mode. **Resolution:** SC-6's instrument class; the recorded 4K comparison.

## Completion gate

Every success criterion above passes before this deliverable is complete — an all-or-nothing bar; partial implementation is not permitted. The issue's validation record owns the loop history.

🤖 Generated with OpenCode (ollama-cloud/glm-5.3-flash)
