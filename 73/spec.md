# [SPEC] mukunum-akisuwok-mayuk#73 — The app typeface: Shantell Sans primary + Andika fallback companion

**Problem Statement.** The app's single typeface, CherokeeHandone (`mukunum-akisuwok-mayuk/mukunum-akisuwok-mayuk/fonts/cherokee_handone.ttf`), carries printable ASCII plus 85 Cherokee syllabary glyphs (U+13A0–13DB) and nothing else — no Latin-Extended, no IPA Extensions, no combining diacritics, no GSUB/GPOS tables. With the app's language content transitioning from Cherokee to SNEA, the contracted in-app title `Mukunumsh Akisuwôkansh Máyuk` (mukunum-akisuwok-mayuk#1 R-3) cannot render in the app's own typeface: á, ô, â, š, č are tofu in the font itself, and such text survives on screen only through `allow_system_fallback=true` OS font substitution at uncontrolled style (`cherokee_handone.ttf.import` — `fallbacks=[]`).

**Root Cause / Motivation.** The font file was carried from the 3.x donor project during the engine conversion (mukunum-akisuwok-mayuk#11) for Cherokee-era content, and no ticket ever selected a typeface for the language-content contract that followed — #1's R-2/R-3/R-4 bound the app to Costa-orthography romanization, and #49 consolidated the font resource into the theme of record without re-selecting the face. The developer directed the switch (2026-12-17, verbatim in User Intent below): Shantell Sans becomes the app font; bundled files replace package dependencies.

**Approach Chosen.** Bundle Shantell Sans 1.011 (static instance files, OFL) as the app's font resource and bind it in `themes/game_theme.tres` (default_font + RichTextLabel row + existing role variations); bundle SIL Andika 7.000 Medium (OFL) and wire it as the Shantell FontFile's `fallbacks` companion; keep CherokeeHandone as a second fallback while Cherokee syllabary content remains in the app; verify glyph coverage, shaping, and layout at the engine tier — a committed gdUnit4 fixture test plus Xvfb-hosted captures at the repo's SOP display sizes — because the research cycle's evidence is Pillow/harfbuzz and Godot's own import and shaping were never run against these faces.

**Alternatives Considered & Why Discarded** — the research-adequacy record; grounds per the store research card `research-cards/font-costipa-candidates-20261217.yaml` (cmap-verified against downloaded files, 2026-12-17):

1. *Andika alone as the app font* — the only zero-gap face (IPA Extensions 96/96, modifier letters 47/47, GPOS mark arrays), but a tidy literacy-print voice rather than handwritten; discarded on the developer's stated aesthetic requirement (the app font stays handwritten-style).
2. *Mali / Itim / Sriracha as a single handwritten face* — the closest single-face transcription coverage (ə + ˈ ˌ, GPOS marks present), but thin-monoline register and still missing ɛ ɔ ɡ ɚ ʃ ː ʰ ʷ ˀ; discarded: no single face in the handwritten class covers IPA, and Andika serves the companion role better.
3. *Comic Neue via the apt package* — a gate-passer (Costa-complete) and the only apt-packaged one (`fonts-comic-neue` 2.51-4build1), but typeset-not-handwritten with the weakest combining behavior of the tested class; discarded on aesthetic and shaping grounds.
4. *TeX-family handwriting faces* (augie, aurical, brushscr, calligra, miama, schulschriften — verified present in `texlive-fonts-extra`) — 8-bit LaTeX/T1-era or narrow-coverage faces, not Unicode-cmap files Godot imports; discarded as unusable for this deliverable.
5. *Keep CherokeeHandone with OS substitution* — the status quo; discarded: uncontrolled style, tofu for the Costa á/ô/â/š/č inventory and the transcription set, and the contracted title fails outright.

**Key Design Decisions.**

- *Static instance over variable-font file* for the bundled Shantell Sans: theme- and import-determinism wins over weight-tuning convenience; a weight re-pick re-stamps the pinned file (tradeoff recorded).
- *Fallback chain = [CherokeeHandone, Andika] behind the Shantell primary*: the two fallbacks' coverage is disjoint in practice (syllabary vs Latin/IPA), so order is neutral; deleting CherokeeHandone later is a content-migration act, out of this spec's scope.
- *Files bundled tracked in-repo with OFL license texts and explicit provenance*; no runtime dependency on system-installed or package-manager-acquired fonts (developer sourcing ruling, 2026-12-17).
- *Engine-tier verification regardless of upstream evidence*: the research evidence (Pillow + harfbuzz) cannot stand in for Godot's import, shaping, and layout behavior — the SCs instrument the engine.

**User Intent / Original Prompt** — verbatim, dated:

- "Are there any fonts that are styled like the current font used by this app (handwritten) that would fit the Costa and IPA orthographies better?" (2026-12-16)
- "the app is being transitioned from Cherokee to SNEA usage." (2026-12-16)
- "would not fonts via the latex apt packages or other apt packages be preferred?" (2026-12-17)
- "not rely on apt installed fonts, import the files from apt installed fonts or apt packages that aren't installed" — the sourcing ruling: files bundled, packages at most a download channel (2026-12-17)
- "if the costa alphabet is fully composable in a font, even if other IPA values are not, it is a candidate" (2026-12-17)
- "include č and š as Costa/Goddard letters." (2026-12-17)
- "this does not tell me which font to switch to" (2026-12-17) — the decision demand answered: Shantell Sans primary + Andika companion
- "proceed to full spec" (2026-12-17) — the spec-stage authorization for the switch just recommended

## Not Included

- The Cherokee syllabary content migration itself — the numeral/card content re-key to SNEA text is its own work; this spec carries only CherokeeHandone's fallback slot within the font chain. Ground: the font swap must not gate on content work, and the fallback keeps Cherokee rendering intact meanwhile.
- Deleting or retiring `cherokee_handone.ttf` and its slot — that deletion rides the content migration; removing it while syllabary content exists would regress Cherokee rendering.
- In-app IPA surface content design — which IPA characters the app actually displays is undecided content work; this spec pins the chain's coverage, not the displays.
- The spoken-numeral audio pipeline (`NumberAudio.gd`, `audio/numbers/*.ogg`) — a content change, not a font one; untouched by this deliverable (R-9 forbids touching it).
- The `main_menu` title-string content change (implementing #1 R-3's three-word form in the scene) — #1's own surface; this spec verifies font rendering through its own test fixture instead.
- `snea-phonetics`' print/corpus surfaces — governed by that repo's own #274 record; untouched here.
- Engine version work and post-pin upstream font upgrades — maintenance, not this deliverable.

## Requirements

Behavior-space negation enumeration: must-not-happen rows are R-8 (no tofu on the fixture strings), R-9 (no OS-substitution reliance), R-10 (no overflow/clipping, no gameplay/layout/audio-path edits); preservation rows are R-5 (Cherokee syllabary rendering preserved through the chain while its content exists), R-6 (the #49 role vocabulary preserved), R-7 (gameplay scripts, scenes, and the spoken-audio pipeline preserved untouched), and SC-6 (existing suite behavior preserved).

- **R-1** — The theme of record (`themes/game_theme.tres`) SHALL bind the bundled Shantell Sans 1.011 font resource as the app default font (`default_font`) and in the RichTextLabel `normal_font` role row, replacing CherokeeHandone in those two bindings. No other font binding exists in the project to change.
- **R-2** — The Shantell Sans font resource SHALL carry Andika 7.000 Medium as its FontFile `fallbacks` companion, so glyphs absent from the primary resolve through the chain at engine shaping time.
- **R-3** — The primary font resource plus its fallback chain SHALL resolve at engine runtime every member of the literal character set: the pinned Costa alphabet members `a i o u c h k m n p q s t w y`, `á` U+00E1, `ô` U+00F4, `â` U+00E2, `š` U+0161, `č` U+010D, `’` U+2019, `'` U+0027, `-` U+002D — each via the primary face — and the transcription-set members U+0259, U+025B, U+02D0, U+02C8, U+02CC, U+02B0, U+02B7, U+0301, U+0302, U+030C, U+0330 — resolved through the primary+fallbacks chain — plus one decomposed combining sequence per row class (base + U+0301, base + U+0302, base + U+030C) shaped without notdef. Costa members resolving via the chain rather than the primary, or transcription members resolving via OS system fonts rather than the bundled chain, both violate this requirement.
- **R-4** — The bundled files SHALL ship tracked in-repo with their OFL license texts and a provenance record naming each file's upstream origin and version; the deliverable SHALL NOT introduce a runtime dependency on system-installed fonts or package-manager-acquired files.
- **R-5** — CherokeeHandone SHALL remain bound within the fallback chain while Cherokee syllabary content exists in the app (the numeral/card content in `Main.gd`, `ChallengeAudioText.gd`, `player_hud.tscn`).
- **R-6** — The theme's role variations (Title, SlotButton, Prompt, Body, HudHeader, HudScore, HudOverlay, and the RichTextLabel row) SHALL remain present under the #49 role vocabulary, rendering the new font resource.
- **R-7** — The deliverable SHALL NOT modify any gameplay script, scene content, or the spoken-numeral audio pipeline: its tracked-file surface is exactly the theme file, the fonts directory (font files, `.import`/`.uid` sidecars, license texts, provenance record), and the verification test fixture/tests.
- **R-8** — The app SHALL NOT render tofu/notdef for the on-record SNEA strings at any theme role size: the fixture strings `Mukunumsh Akisuwôkansh Máyuk` and `náyuwáyu tátupi kusawasu- kipunumuwôk` render glyph-complete under the theme font.
- **R-9** — The deliverable SHALL NOT rely on OS font substitution for the R-3 enumerated sets: the resolution those tests assert uses only the bundled faces.
- **R-10** — The deliverable SHALL NOT introduce text overflow, clipping, or line-wrap loss of the on-record SNEA strings at the theme's existing role sizes on the SOP display set (4K, 1080p, 720p), and SHALL NOT alter gameplay code paths, scene layouts, or the spoken-audio pipeline beyond the font-resource swap R-1 carries.

## Success criteria

| ID | Criterion | Class | Instrument |
|----|-----------|-------|------------|
| SC-1 | `game_theme.tres` carries the Shantell Sans FontFile as `default_font` and in the RichTextLabel `normal_font` row; every #49 role variation row (Title, SlotButton, Prompt, Body, HudHeader, HudScore, HudOverlay, RichTextLabel row) is present and references the new resource | structural | grep/assert over `game_theme.tres` for the recorded ext_resource and each role row |
| SC-2 | `fonts/` carries the Shantell static-instance files, Andika 7.000 Medium, and CherokeeHandone — each tracked with `.import`/`.uid` sidecars — the Shantell `.import` file's `fallbacks` array carries both companions, each bundled family ships its OFL license text, and the provenance record names upstream origin + version for both | structural | file-inventory assert (`fonts/` listing + git tracked check) + grep/assert over the `.import` fallbacks array and the provenance record's content |
| SC-3 | The committed fixture test asserts: every literal Costa member of the R-3 set has a glyph in the primary face; every transcription-set member resolves through the primary+fallbacks chain; the three decomposed sequences shape without notdef; failures list the missing codepoints | behavioral | the test executed by `scripts/run-tests.sh` (the committed headless runner); the run report is green |
| SC-4 | The fixture label carrying `Mukunumsh Akisuwôkansh Máyuk` and `náyuwáyu tátupi kusawasu- kipunumuwôk` reports zero notdef under the theme font at each of the eight role sizes of the #49 vocabulary (Title, SlotButton, Prompt, Body, HudHeader, HudScore, HudOverlay, RichTextLabel row) | behavioral | the fixture scene's TextServer glyph-index/notdef query, looping every role size, inside the same test run; report green |
| SC-5 | Xvfb-hosted captures of the fixture across the SOP display set (4K, 1080p, 720p) — one capture per distinct font-size/outline combination in the role vocabulary (128 Title/HudOverlay, 96 HudScore, 64 SlotButton/Prompt/HudHeader, 48 Body) — show no tofu, clipping, or overflow of the SNEA strings | behavioral | the `./launch.sh` Xvfb capture run per the repo display discipline, capture files reviewed (image-QA routed per the deck's multimodal dispatch rule) |
| SC-6 | The default gdUnit4 suite runs green post-change | behavioral | `scripts/run-tests.sh` report over the delivered state |
| SC-7 | The delivered diff touches exactly the R-7 named surface — theme file, fonts directory, and the verification fixture/tests — and no other `.gd`/`.tscn` game-content file | structural | per-commit git diff path-filter assert over the delivered branch |
| SC-8 | The engine's headless import produces no font-load or import ERROR for the bundled fonts | behavioral | `godot --headless --import` against the delivered tree + error-log grep for font import failures |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Store research card `research-cards/font-costipa-candidates-20261217.yaml` | the pinned Costa inventory, gate results, and candidate files this spec's requirements cite | satisfied (2026-12-17) |
| mukunum-akisuwok-mayuk#49 (closed, PR #54) | the one-font-resource theme design and role vocabulary the swap preserves | satisfied (2026-12-08) |
| mukunum-akisuwok-mayuk#1 (R-3, R-2) | the contracted in-app title form and the Costa-orthography content contract | satisfied as the requirement source; #1's own implementation pending |
| Upstream release files: Shantell Sans 1.011 (Google Fonts upstream), Andika 7.000 (SIL release) | the files to bundle; download at implementation, version-pinned | pending (acquisition is an implementation-time act under R-4) |
| `scripts/run-tests.sh` (committed gdUnit4 rig, audio-routed per #60) | the behavioral-SC runner | satisfied |
| `./launch.sh` + Xvfb rig (4K/1080p/720p SOP sizes; audio-capture mandate) | the visual-SC capture route | satisfied |

## Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 (chain content), SC-3 (chain resolution), SC-4 (chain shaping) |
| R-3 | SC-3, SC-4 |
| R-4 | SC-2 |
| R-5 | SC-2 (CherokeeHandone in the fallbacks array), SC-3 (chain resolution) |
| R-6 | SC-1 |
| R-7 | SC-7, SC-6 |
| R-8 | SC-4, SC-5 |
| R-9 | SC-3 (per-face chain resolution), SC-8 (import runs from bundled files only) |
| R-10 | SC-5 (overflow/clipping at the SOP sizes), SC-7 (the gameplay/layout/audio-path clauses) |

Every requirement traces to at least one SC; every SC names the requirement(s) it verifies. No orphan rows.

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Research card (Costa inventory + gate + candidates) | store research artifact | `.issues/research-cards/font-costipa-candidates-20261217.yaml` | authored this cycle from executed cmap/hb/visual evidence (2026-12-17) |
| mukunum-akisuwok-mayuk#49 spec | store spec | `.issues/49/spec.md` | read in the codebase sweep (2026-12-16); closed 2026-12-08 |
| mukunum-akisuwok-mayuk#1 spec, R-2/R-3/R-4 | store spec | `.issues/1/spec.md` lines 121–137 | read in the codebase sweep (2026-12-16) |
| Current font state (theme bindings, import options, cmap) | project files | `themes/game_theme.tres:573-696`; `fonts/cherokee_handone.ttf.import`; cmap analysis | sweep + per-file cmap read (2026-12-16/17) |
| Fielding & Costa 2006 Modern Mohegan Dictionary | language source PDF | algonquian-library @6f4e10a `docs/research/sources/mohegan-dictionary.pdf` | downloaded + codepoint census + Pronunciation Guide read (2026-12-17) |
| Shantell Sans 1.011 upstream release | font file | Google Fonts upstream release files | downloaded, cmap-verified (2026-12-17) |
| Andika 7.000 upstream release | font file | SIL release files | downloaded, cmap-verified (2026-12-17) |
| snea-phonetics#274 (typeface of record) | remote issue, other repo | Brothertown-Language/snea-phonetics#274 | fetched live via gh (2026-12-16); context for why the print faces diverge from the app aesthetic |

## Cost Frame

- SC-3/SC-4/SC-6: one gdUnit4 suite run on the committed rig — minutes of machine time; skipping it costs field-discovering tofu at runtime, the exact current failure mode R-3 exists to remove.
- SC-5: one launcher session with three display sizes and capture review — a single Xvfb session plus review; skipping it costs undetected layout regressions from the new face's wider advances (the one measured risk of the chosen face).
- SC-1/SC-2/SC-7/SC-8: grep/assert-class checks against the delivered tree — negligible; skipping them costs silent drift between the theme of record and the bundled set (the #49-era state this spec replaces).

## Edge Cases

- Both apostrophe forms: the corpus mixes `’` (U+2019) and `'` (U+0027); both are in the R-3 set so either form in game strings resolves via the primary.
- Decomposed input: a future data path could feed base+combining sequences; the R-3 decomposed-sequence rows and SC-3 keep shaping (GPOS mark positioning) verified, not just precomposed cmap presence.
- Mixed-language lines: a label combining syllabary and SNEA text resolves syllabary through CherokeeHandone and the rest through the primary — the fallback order is coverage-disjoint, so no ordering hazard exists; if a future content change breaks that disjointness, SC-3's per-face assertions detect it.
- Glyph missing from both bundled faces: renders notdef; SC-3/SC-4 observe it — the failure mode is test-visible, never a silent OS substitution (R-9).
- Line-height/wrap shifts at fixed role sizes: Shantell's measured width makes this the one live layout risk; SC-5 exercises it at all three SOP sizes. The #64 standing accepted-delta classes govern any residual spacing deltas; a new delta class there is a plan-stage finding, not a silent acceptance.
- Weight mismatch: the static instance's weight class differs from CherokeeHandone Medium's metrics; the capture row of SC-5 surfaces visual drift; a weight re-pick re-stamps the pinned file per the design decision.

## Completion gate

Every success criterion (SC-1 through SC-8) passes before this deliverable is complete; partial implementation is not permitted. A criterion without executed instrument output is not a passed criterion.
