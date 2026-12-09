#!/usr/bin/env python3
"""#33 P4 structural scan (SC-2/SC-4 class instruments).

Exit 0 = the gated surface is clean; nonzero (with a FAIL line) = violation.

SC-4 gate (--sc4): menu/HUD surfaces carry no menu-theme.tres ext_resource
edge and no DynamicFont/DynamicFontData tokens; the game theme file exists,
is a 4.x Theme resource, and carries the delivered FontFile fonts.
SC-2 gate (--sc2): game-side FadeOutIn references are confined to the R-2
in-game site set; menu navigation paths route SceneLoader.load_scene.
"""
import argparse
import re
import sys
from pathlib import Path

PROJECT = Path(__file__).resolve().parent.parent / "mukunum-akisuwok-mayuk"

MENU_HUD_SURFACES = [
    # batch lives at the post-#50 layout (scenes/menus/<role>/), the HUD at
    # scenes/hud/ (#51); the forms read the live trees
    "scenes/menus/menu_shell/menu_shell.gd",
    "scenes/menus/menu_shell/menu_shell.tscn",
    "scenes/menus/menu_shell/backdrop.tscn",
    "scenes/menus/options/options_menu.gd",
    "scenes/menus/options/options_menu.tscn",
    "scenes/menus/about/about_menu.gd",
    "scenes/menus/about/about_menu.tscn",
    "scenes/menus/how_to_play/how_to_play.gd",
    "scenes/menus/how_to_play/how_to_play.tscn",
    "scenes/menus/slot_select/slot_select.gd",
    "scenes/menus/slot_select/slot_select.tscn",
    "scenes/menus/slot_select/game_slot_button.gd",
    "scenes/menus/slot_select/game_slot_button.tscn",
    "scenes/menus/main_menu/main_menu.tscn",
    "scenes/menus/main_menu/main_menu_game_flow.gd",
    "scenes/menus/menu_swap_fade.gd",
    "scenes/menus/menu_swap_fade.tscn",
    "scenes/hud/player_hud.gd",
    "scenes/hud/player_hud.tscn",
]

IN_GAME_FADER_SITES = ["world/World.gd", "main/Music.gd"]


def scan_sc4():
    fails = []
    game_theme = PROJECT / "themes" / "game_theme.tres"
    if not game_theme.exists():
        fails.append("FAIL sc4: themes/game_theme.tres missing")
    else:
        head = game_theme.read_text().splitlines()
        if not any('type="Theme"' and "format=3" in ln for ln in head[:1]):
            fails.append("FAIL sc4: game-theme.tres is not a 4.x Theme resource")
        if "FontFile" not in game_theme.read_text():
            fails.append("FAIL sc4: game-theme.tres carries no FontFile fonts")
    for rel in MENU_HUD_SURFACES:
        p = PROJECT / rel
        text = p.read_text()
        if "menu-theme.tres" in text:
            fails.append(f"FAIL sc4: {rel} still references the editor-icon menu-theme.tres")
        for tok in ("DynamicFont ", "DynamicFontData", "DynamicFont ="):
            if tok in text:
                fails.append(f"FAIL sc4: {rel} carries a 3.x font token: {tok!r}")
    # the corpus must carry zero 3.x font tokens on the gated surfaces;
    # the retired theme file itself stays in tree (unreferenced)
    return fails


def scan_sc8():
    fails = []
    # the HUD carries no 3.x-era member forms: no string-signature connect()
    # calls and no removed-API 3.x members on the HUD carrier (post-#51 path)
    hud = (PROJECT / "scenes" / "hud" / "player_hud.gd").read_text()
    for pat in [r'connect\("[^"]*",\s*[A-Za-z_][A-Za-z0-9_]*\s*,\s*"', r"yield\(", r"instance\(\)"]:
        import re as _re
        if _re.search(pat, hud):
            fails.append(f"FAIL sc8: scenes/hud/player_hud.gd carries a 3.x-era member form: {pat}")
    return fails


def scan_sc2():
    fails = []
    # every menu/HUD surface must be fader-free on the menu navigation path
    for rel in MENU_HUD_SURFACES:
        text = (PROJECT / rel).read_text()
        if "FadeOutIn" in text:
            fails.append(f"FAIL sc2: {rel} references the menu-path fader FadeOutIn")
    # menu↔game edges route the loader (post-#50 layout)
    router_needed = {
        "scenes/menus/slot_select/slot_select.gd": "SceneLoader.load_scene",
        "main/Main.gd": "SceneLoader.load_scene",
    }
    for rel, needle in router_needed.items():
        text = (PROJECT / rel).read_text()
        if needle not in text:
            fails.append(f"FAIL sc2: {rel} does not route {needle} (menu↔game edge)")
    return fails


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sc4", action="store_true")
    ap.add_argument("--sc2", action="store_true")
    ap.add_argument("--sc8", action="store_true")
    args = ap.parse_args()
    if not (args.sc4 or args.sc2 or args.sc8):
        ap.error("select at least one gate: --sc4 or --sc2 or --sc8")
    fails = []
    if args.sc4:
        fails += scan_sc4()
    if args.sc2:
        fails += scan_sc2()
    if args.sc8:
        fails += scan_sc8()
    if fails:
        print("\n".join(fails))
        return 1
    print("OK: selected P4 structural gates pass")
    return 0


if __name__ == "__main__":
    sys.exit(main())
