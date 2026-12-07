# SC-1 instrument run — parallel-level-state render diff (2026-12-07)

- 3.x side: Godot 3.6.2-stable vendored fixture (.tools/godot-3x), project `/home/muksihs/git/NumbersMaze.godot`, fresh Xvfb :77 drive (StartMenu -> space -> Play -> space -> slot 1), frame `/tmp/3x-l1-fresh_000.png` (3.x level 1: `Start Level: 1, 1, 0`, `Challenge: <S-li-du> [1]`), stored as `3x-level1-render.png`.
- Port side: vendored 4.7 editor MCP session (`run_project` scene_path=template menu -> real-input drive: btn_a Play -> new_game -> btn_a slot 1), frame `port-level1-render-postfix.jpg` (1854x1043, letterbox-content region).
- Normalization: port frame resized to 1920x1080 (design space), grayscale abs diff.

| metric | pre-fix (recorded 2026-12-07) | post-fix |
|---|---|---|
| mean-abs-gray (full scale) | 151.47 | **19.40** |
| 32x18 normalized grid mean-abs | 149.55 | **16.92** |
| brightness thirds (3x / port) | 179-193 / 32-39 | 179.7-192.7 / 183.4-192.4 |

Verdict: SC-1 passes at the recorded tolerance (grid 16.92 <= 40; the pre-fix values set the bound's ground). The remaining delta: renderer-generation text/anti-alias differences + JPEG capture codec — within the recorded tolerances; no structural mismatch (the same cells, walls, dice, player, HUD composition in both frames).
