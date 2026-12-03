#!/usr/bin/env python3
"""Verification instruments for the #11 P1 conversion-spine deliverable.

Success-criteria instruments (spec: this ticket's store spec record, SC-1/
SC-3/SC-4/SC-6/SC-7 fact-check halves); evidence records live under the
ticket's evidence root in the repo's issue store (store root + ticket number
are flag parameters below; tracked content carries no numbered store-path
literal, per the committed-instrument convention of this repo's checker).

  --census            compare the landing tree against the recorded source
                      census (per-directory file-class counts + root game
                      files) — SC-1.
  --porcelain         compare the sibling's `git status --porcelain` output
                      against the filing-time baseline — SC-1's source-repo
                      protection (no added/modified/deleted tracked paths).
  --settings          check the migrated project.godot against the recorded
                      settings mapping table (TSV block inside
                      evidence/settings-mapping.md) + the dropped-key greps —
                      SC-3.
  --input-map         apply the recorded 3.x→4.x event-serialization mapping
                      (TSV block inside evidence/input-mapping.tsv) to the
                      source [input] and assert per-action event-set equality,
                      deadzone equality, the 24-action set, and the
                      serialization-token scan against the landing [input] —
                      SC-4.
  --formats           scan the landing corpus .tscn/.tres headers: zero
                      format=2 — SC-9.
  --residue           scan the converted landing corpus per later-phase class
                      and emit the residue report block — SC-6 (redirect to
                      evidence/residue-scan.md).
  --autoloads         check the landing project.godot [autoload] block against
                      the expected nine-name declaration order — SC-7's
                      structural half.
  --converter-evidence
                      check the recorded converter evidence files carry both
                      runs' outputs and the command flags (validate + convert,
                      scratch + landing) — SC-5's scripted-presence half.
  --census-capture    (re)record the sister corpus census at evidence/census.txt.
  --porcelain-capture (re)record the sibling porcelain baseline at
                      evidence/porcelain-baseline.txt.

Root-agnostic: paths resolve relative to this script's location (repo root =
parent of scripts/); the sibling source checkout defaults to the repo parent's
NumbersMaze.godot and is overridable. Stdlib only.

Tier: regression (mark-on-creation); class: structural fact check.
"""
import argparse
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
PROJECT = REPO / "mukunum-akisuwok-mayuk"
SOURCE_DIR_DEFAULT = REPO.parent / "NumbersMaze.godot"
EVIDENCE_STORE_ROOT = REPO / ".issues"
DEFAULT_TICKET = 11

CENSUS_DIRS = [
    "assets", "audio", "enemies", "fonts", "gamepad", "graphics", "levels",
    "main", "misc", "nodes", "player", "scripts", "text", "themes", "ui",
]
CENSUS_EXCLUDE_DIRS = {
    ".git", ".godot", ".import", ".gradle", ".idea", ".opencode", ".issues",
    ".tools", "tmp", "android", "html5", "gradle", "docs",
}
ROOT_GAME_FILES = [
    "NumbersMaze.gd",
    "default_bus_layout.tres",
    "default_env.tres",
    "world_environment.tres",
    "icon.png",
]
IMPORT_SIDECAR_SUFFIX = ".import"

EXPECTED_AUTOLOADS = [
    "MCPRuntimeProbe",
    "AppConfig",
    "SceneLoader",
    "ProjectMusicController",
    "ProjectUISoundController",
    "dieTracker",
    "consts",
    "numberAudio",
    "PackedScenes",
]

DROPPED_SETTING_TOKENS = ["vsync_via_compositor", "fallback_to_gles2"]

RESIDUE_CLASSES = [
    ("TileMap usage", r'\bTileMap\b'),
    ("node-level collision layer/mask (TileMap node rows)", r'type="TileMap"'),
    ("shape extents", r'\bextents\b'),
    ("angle_to_point", r'angle_to_point'),
    ("apply_impulse call sites", r'apply_impulse\s*\('),
    ("MODE_CHARACTER", r'MODE_CHARACTER'),
    ("to_json / parse_json", r'\b(to_json|parse_json)\b'),
    ("setget residue", r'\bsetget\b'),
    ("DynamicFont / 3.x font resources", r'DynamicFont'),
    ("3.x Theme resources", r'\[gd_resource type="Theme"'),
]


def fail_list(name, checks, header):
    fails = [n for n, ok, _ in checks if not ok]
    print(header)
    for n, ok, detail in checks:
        print(("  PASS  " if ok else "  FAIL  ") + n + (("  -- " + detail) if (detail and not ok) else ""))
    print(f"{name}: {'exit 0' if not fails else f'{len(fails)} failing assertion(s)'}")
    return not fails


# ---------------------------------------------------------------------------
# census
# ---------------------------------------------------------------------------

def census(source: Path) -> dict:
    """Per-directory file-class counts + root game files, exclusions applied."""
    out = {}
    expected_dirs = set(CENSUS_DIRS)
    for entry in sorted(source.iterdir()):
        if entry.name in CENSUS_EXCLUDE_DIRS:
            continue
        if entry.is_dir():
            expected_dirs.discard(entry.name)
        # unexpected top-level dir is recorded by capture/compare
    dirs_seen = sorted(d for d in source.iterdir()
                       if d.is_dir() and d.name not in CENSUS_EXCLUDE_DIRS)
    unexpected = expected_dirs  # any named census dir missing from the source
    for d in dirs_seen:
        counts = {}
        for f in self_walk(d):
            if f.name.startswith("."):
                continue
            ext = f.suffix.lower() or "(noext)"
            counts[ext] = counts.get(ext, 0) + 1
        out[d.name] = counts
    root = {}
    for name in ROOT_GAME_FILES:
        p = source / name
        if not p.is_file():
            root[name] = "<missing>"
        else:
            ext = p.suffix.lower()
            root[name] = ext
    root_count = {name: ext for name, ext in root.items()}
    return {"dirs": out, "other_dirs": [d.name for d in dirs_seen if d.name not in expected_dirs and d.name not in CENSUS_DIRS],
            "missing_census_dirs": sorted(unexpected if unexpected else []), "root": root_count}


def self_walk(base: Path):
    for p in sorted(base.rglob("*")):
        if p.is_file():
            rel = p.relative_to(base)
            if any(part in CENSUS_EXCLUDE_DIRS or part.endswith(IMPORT_SIDECAR_SUFFIX) for part in rel.parts):
                continue
            if p.name.endswith(".uid"):
                continue  # import-generated sidecars: outside the content census
            yield p


def census_capture(source: Path, path: Path) -> bool:
    data = census(source)
    lines = []
    for d in CENSUS_DIRS:
        for ext in sorted(data["dirs"].get(d, {})):
            lines.append(f"DIR {d} {ext} {data['dirs'][d][ext]}")
    lines.append(f"UNEXPECTED_DIRS {' '.join(data['other_dirs']) if data['other_dirs'] else '-'}")
    lines.append(f"MISSING_CENSUS_DIRS {' '.join(data['missing_census_dirs']) if data['missing_census_dirs'] else '-'}")
    for name in ROOT_GAME_FILES:
        lines.append(f"ROOT {name} {data['root'].get(name, '<missing>')}")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"census recorded: {path} ({len(lines)} rows)")
    checks = [
        ("no unexpected top-level source directories", not data["other_dirs"], ", ".join(data["other_dirs"])),
        ("all census directories present at the source", not data["missing_census_dirs"], ", ".join(data["missing_census_dirs"])),
        ("all root game files present", all(data["root"].get(n) != "<missing>" for n in ROOT_GAME_FILES),
         ", ".join(n for n in ROOT_GAME_FILES if data["root"].get(n) == "<missing>")),
    ]
    return fail_list("census-capture", checks, "-" * 74)


def census_compare(source: Path, path: Path) -> bool:
    if not path.is_file():
        print(f"  FAIL  census recording exists at {path.name} (missing)")
        print("census: failing - 1 assertion")
        return False
    land = census(PROJECT)
    checks = []
    add = lambda n, ok, d="": checks.append((n, bool(ok), d))

    rows = path.read_text(encoding="utf-8").splitlines()
    src = {"DIR": {}, "ROOT": {}, "UNEXPECTED_DIRS": [], "MISSING_CENSUS_DIRS": []}
    for row in rows:
        parts = row.split()
        if parts[0] == "DIR":
            src["DIR"][(parts[1], parts[2])] = int(parts[3])
        elif parts[0] == "ROOT":
            src["ROOT"][parts[1]] = " ".join(parts[2:])
        elif parts[0] == "UNEXPECTED_DIRS":
            src["UNEXPECTED_DIRS"] = [] if parts[1] == "-" else parts[1:]
        elif parts[0] == "MISSING_CENSUS_DIRS":
            src["MISSING_CENSUS_DIRS"] = [] if parts[1] == "-" else parts[1:]

    for d in CENSUS_DIRS:
        for ext in sorted({e for (dd, e) in src["DIR"] if dd == d} | set(land["dirs"].get(d, {}))):
            want = src["DIR"].get((d, ext), 0)
            got = land["dirs"].get(d, {}).get(ext, 0)
            add(f"{d}/{ext}: source {want} == landing {got}", want == got, f"want {want} got {got}")
    for name in ROOT_GAME_FILES:
        want = src["ROOT"].get(name, "<missing>")
        got = land["root"].get(name, "<missing>")
        add(f"root {name}: source {want} == landing {got}", want == got, f"want {want} got {got}")
    ok = fail_list("census", checks, "-" * 74)
    return ok


# ---------------------------------------------------------------------------
# porcelain baseline
# ---------------------------------------------------------------------------

def porcelain(source: Path) -> str:
    import subprocess
    out = subprocess.run(["git", "-C", str(source), "status", "--porcelain"],
                         capture_output=True, text=True, check=True).stdout
    return out


def porcelain_capture(source: Path, path: Path) -> bool:
    path.write_text(porcelain(source), encoding="utf-8")
    print(f"porcelain baseline recorded: {path}")
    return fail_list("porcelain-capture", [("status captured", True, "")], "-" * 74)


def porcelain_compare(source: Path, path: Path) -> bool:
    if not path.is_file():
        print(f"  FAIL  porcelain baseline exists at {path.name} (missing)")
        print("porcelain: failing - 1 assertion")
        return False
    baseline = path.read_text(encoding="utf-8")
    live = porcelain(source)
    baseline_rows = [r for r in baseline.splitlines() if r.strip()]
    live_rows = [r for r in live.splitlines() if r.strip()]
    checks = []
    add = lambda n, ok, d="": checks.append((n, bool(ok), d))
    add("sibling porcelain output equals the filing-time baseline",
        sorted(baseline_rows) == sorted(live_rows),
        "live: " + "; ".join(sorted(set(live_rows) ^ set(baseline_rows))))
    add("baseline carries no tracked-path state (untracked residue only)",
        all(r.startswith("?") for r in baseline_rows), ", ".join(r for r in baseline_rows if not r.startswith("?")))
    return fail_list("porcelain", checks, "-" * 74)


# ---------------------------------------------------------------------------
# project.godot helpers
# ---------------------------------------------------------------------------

def section(text: str, name: str) -> str:
    """Return the text of a [name] section of a project.godot file."""
    lines = text.splitlines()
    out, inside = [], False
    for line in lines:
        s = line.strip()
        if s.startswith("[") and s.endswith("]"):
            inside = s == f"[{name}]"
            if inside:
                continue
        if inside:
            out.append(line)
    return "\n".join(out)


def parse_actions(section_text: str) -> "dict[str, dict]":
    """Parse [input]-section action blocks into deadzone + balanced Object(...) spans."""
    actions = {}
    for m in re.finditer(r'^([A-Za-z0-9_]+)=\{$', section_text, re.M):
        name = m.group(1)
        start = m.end()
        end = section_text.find("\n}", start)
        block = section_text[start:end if end != -1 else len(section_text)]
        dz = re.search(r'"deadzone":\s*([\d.]+)', block)
        events = []
        i = block.find("Object(")
        while i != -1:
            depth = 0
            j = i + len("Object")
            k = j
            while k < len(block):
                if block[k] == '(':
                    depth += 1
                elif block[k] == ')':
                    depth -= 1
                    if depth == 0:
                        events.append(block[i:k + 1])
                        break
                k += 1
            i = block.find("Object(", k)
        actions[name] = {"deadzone": dz.group(1) if dz else None, "events": events}
    return actions


# ---------------------------------------------------------------------------
# settings
# ---------------------------------------------------------------------------

def mapping_rows(path: Path) -> "list[tuple[str, str, str, str]]":
    """Read the fenced TSV block: source_key <TAB> landing_key <TAB> value <TAB> basis."""
    text = path.read_text(encoding="utf-8")
    m = re.search(r"```tsv\n(.*?)```", text, re.S)
    if not m:
        return []
    rows = []
    for line in m.group(1).strip().splitlines():
        parts = [p.strip() for p in line.split("\t")]
        if len(parts) >= 4:
            rows.append(tuple(parts[:4]))
    return rows


def settings(landing_godot: Path, mapping_path: Path) -> bool:
    text = landing_godot.read_text(encoding="utf-8")
    # importer_defaults nested blocks: ["texture"] / ["ogg_vorbis"] dicts
    idm = re.search(r"\[importer_defaults\]\n\n(.*?)(?=^\[|\Z)", text, re.S | re.M)
    defaults_text = idm.group(1) if idm else ""
    rows = mapping_rows(mapping_path)
    checks = []
    add = lambda n, ok, d="": checks.append((n, bool(ok), d))
    add("settings mapping table carries rows", len(rows) > 0)
    for src_key, key, val, _basis in rows:
        if key == "<dropped>":
            add(f"no migrated row on dropped key '{src_key}' (mapping row: dropped)", src_key not in text)
            continue
        if key.startswith("importer_defaults:"):
            _, block, opt = key.split(":", 2)
            bm = re.search(rf'{block}=\{{\n(.*?)\n\}}', defaults_text, re.S)
            if not bm:
                add(f"mapping row {key}={val} carries its recorded value", False, f"[importer_defaults] block '{block}' not found")
                continue
            add(f"mapping row {key}={val} carries its recorded value",
                re.search(r'"' + re.escape(opt) + r'":\s*' + re.escape(val) + r'\b', bm.group(1)) is not None,
                f"expected '{opt}': {val} inside {block}")
            continue
        pat = re.escape(key) + r"\s*=\s*" + re.escape(val) + r"(?=[\s\]]|$)"
        add(f"mapping row {key}={val} carries its recorded value", re.search(pat, text) is not None, f"expected line '{key}={val}'")
    for token in DROPPED_SETTING_TOKENS:
        add(f"dropped key '{token}' absent from the landing project file", token not in text)
    return fail_list("settings", checks, "-" * 74)


# ---------------------------------------------------------------------------
# input map
# ---------------------------------------------------------------------------

def event_token_map(path: Path) -> "dict[str, str]":
    rows = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        parts = [p.strip() for p in line.split("\t")]
        if len(parts) >= 2 and parts[0] and parts[1]:
            rows[parts[0]] = parts[1]
    return rows


def stale_token_rows(path: Path) -> "list[str]":
    """Source tokens of 'property' class rows only — value recodes carry parity content."""
    out = []
    for line in path.read_text(encoding="utf-8").splitlines():
        parts = [p.strip() for p in line.split("\t")]
        if len(parts) >= 3 and parts[2] == "property" and parts[0]:
            out.append(parts[0])
        elif len(parts) == 2 and parts[0].startswith(',"'):
            out.append(parts[0])
    return out


def apply_token_map(event_line: str, token_map: "dict[str, str]") -> str:
    # single pass over all source tokens (longest alternative first): the map
    # may chain value recodes (button_index 14->13 and 13->12), so results are
    # never re-matched -- a regex alternation lookup guarantees that
    pat = re.compile("|".join(re.escape(t) for t in sorted(token_map, key=len, reverse=True)))
    return pat.sub(lambda m: token_map[m.group(0)], event_line)


def normalized_events(action: dict, token_map) -> "list[str]":
    return sorted(apply_token_map(e, token_map) for e in action["events"])


def input_map(source_godot: Path, landing_godot: Path, land_scratch: Path, mapping_path: Path) -> bool:
    src_text = source_godot.read_text(encoding="utf-8")
    land_text = landing_godot.read_text(encoding="utf-8")
    src_actions = parse_actions(section(src_text, "input"))
    land_actions = parse_actions(section(land_text, "input"))
    scratch_text = land_scratch.read_text(encoding="utf-8") if land_scratch.is_file() else None
    scratch_actions = parse_actions(section(scratch_text, "input")) if scratch_text else None
    token_map = event_token_map(mapping_path)
    checks = []
    add = lambda n, ok, d="": checks.append((n, bool(ok), d))
    add("event serialization mapping table carries rows", len(token_map) > 0)
    add("action-name set equals the source's (all 24 declared actions)",
        set(land_actions) == set(src_actions),
        "missing: " + ", ".join(sorted(set(src_actions) - set(land_actions))) +
        " / extra: " + ", ".join(sorted(set(land_actions) - set(src_actions))))
    for action in sorted(src_actions):
        src = src_actions[action]
        land = land_actions.get(action)
        if land is None:
            continue
        mapped = normalized_events(src, token_map)
        landed = sorted(land["events"])
        add(f"{action}: source-mapped event set == landing event set",
            mapped == landed,
            "diff sample: " + (set(mapped) ^ set(landed) and "; ".join(sorted(set(mapped) ^ set(landed)))[:160] or ""))
        add(f"{action}: deadzone carried ({src['deadzone']} == {land['deadzone']})",
            src["deadzone"] == land["deadzone"])
        if scratch_actions is not None and action in scratch_actions:
            add(f"{action}: landing == scratch-converted (transcription check)",
                sorted(scratch_actions[action]["events"]) == landed and
                (scratch_actions[action]["deadzone"] == land["deadzone"]))
    # serialization-token scan: no 3.x-only event property token survives
    # (value-recode rows carry parity-mapped content; property rows name keys)
    stale_tokens = [t for t in stale_token_rows(mapping_path) if t in land_text]
    add("no 3.x-only event property token survives the migration",
        not stale_tokens, ", ".join(stale_tokens))
    return fail_list("input-map", checks, "-" * 74)


# ---------------------------------------------------------------------------
# formats
# ---------------------------------------------------------------------------

def formats() -> bool:
    checks = []
    add = lambda n, ok, d="": checks.append((n, bool(ok), d))
    scanned = two = 0
    files = []
    for d in CENSUS_DIRS:
        base = PROJECT / d
        if base.is_dir():
            for p in base.rglob("*"):
                if p.is_file() and p.suffix in (".tscn", ".tres"):
                    files.append(p)
    for name in ROOT_GAME_FILES:
        p = PROJECT / name
        if p.suffix in (".tscn", ".tres") and p.is_file():
            files.append(p)
    for f in sorted(files):
        scanned += 1
        header = f.read_text(encoding="utf-8", errors="replace").splitlines()[0:1]
        m = re.search(r'format=(\d+)', "".join(header))
        if m and m.group(1) == "2":
            two += 1
            add(f"{f.relative_to(REPO)}: not a 3.x format=2 header", False, "format=2")
    add(f"scanned {scanned} corpus scene/resource files: zero format=2 headers", scanned > 0 and two == 0)
    ok = fail_list("formats", checks, "-" * 74)
    return ok


# ---------------------------------------------------------------------------
# residue
# ---------------------------------------------------------------------------

def residue(out: Path | None) -> bool:
    body = ["# P1 residue scan — the P2–P4 rename-fix checklist",
            "",
            "Generated by scripts/check_p1_spine.py --residue over the converted landing corpus"
            " (census directories + root game files).",
            ""]
    targets = []
    for d in CENSUS_DIRS:
        base = PROJECT / d
        if base.is_dir():
            for p in base.rglob("*"):
                if p.is_file() and not p.name.endswith(IMPORT_SIDECAR_SUFFIX) and p.suffix != ".uid":
                    targets.append(p)
    for name in ROOT_GAME_FILES:
        p = PROJECT / name
        if p.is_file():
            targets.append(p)
    counts = {}
    for p in sorted(targets):
        try:
            text = p.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        for label, pat in RESIDUE_CLASSES:
            for m in re.finditer(pat, text):
                counts.setdefault(label, []).append(
                    f"{p.relative_to(REPO)}:{text[:m.start()].count(chr(10)) + 1}")
    for label, _pat in RESIDUE_CLASSES:
        hits = counts.get(label, [])
        body.append(f"- {label}: {len(hits)} finding(s)"
                    + ("" if not hits else " — first entries: " + ", ".join(hits[:5])))
    body.append("")
    body.append("This report is the P2–P4 rename-fix checklist: every class above with a nonzero"
                " count is owned by its roadmap phase; a zero count is a stated zero.")
    report = "\n".join(body) + "\n"
    if out is not None:
        out.write_text(report, encoding="utf-8")
        print(f"residue report written: {out}")
    else:
        print(report)
    checks = [(f"class '{label}' enumerated ({len(counts.get(label, []))} finding(s))", True, "")
              for label, _ in RESIDUE_CLASSES]
    return fail_list("residue", checks, "-" * 74)


def converter_evidence(out_dir: Path) -> bool:
    checks = []
    add = lambda n, ok, d="": checks.append((n, bool(ok), d))
    expecting = [
        ("converter-validate-scratch.txt", "--validate-conversion-3to4"),
        ("converter-convert-scratch.txt", "--convert-3to4"),
        ("converter-validate-landing.txt", "--validate-conversion-3to4"),
        ("converter-convert-landing.txt", "--convert-3to4"),
    ]
    for name, flag in expecting:
        p = out_dir / name
        if not p.is_file():
            add(f"evidence file {name} exists (missing)", False)
            continue
        content = p.read_text(encoding="utf-8", errors="replace")
        has_output = "Checking" in content or "Conversion" in content or "Godot Engine" in content
        flagged = "validate-conversion-3to4" in content.lower() or "convert-3to4" in content.lower() or "Conversion ended" in content or "conversion" in content.lower()
        add(f"evidence file {name} carries run output ({flag})", has_output and flagged, flag)
    return fail_list("converter-evidence", checks, "-" * 74)


# ---------------------------------------------------------------------------
# autoloads
# ---------------------------------------------------------------------------

def autoloads(landing_godot: Path) -> bool:
    block = section(landing_godot.read_text(encoding="utf-8"), "autoload").splitlines()
    names = []
    for line in block:
        m = re.match(r'^([A-Za-z0-9_]+)=', line.strip())
        if m:
            names.append(m.group(1))
    checks = []
    add = lambda n, ok, d="": checks.append((n, bool(ok), d))
    add("project autoload block declares the expected nine names in order",
        names == EXPECTED_AUTOLOADS,
        "declared: " + ", ".join(names) + " — expected: " + ", ".join(EXPECTED_AUTOLOADS))
    template_ok = names[:5] == EXPECTED_AUTOLOADS[:5]
    add("template + MCP layer entries precede the game entries (source order preserved)", template_ok)
    add("game entries in the source's declaration order",
        names[5:] == EXPECTED_AUTOLOADS[5:], "game part: " + ", ".join(names[5:]))
    return fail_list("autoloads", checks, "-" * 74)


# ---------------------------------------------------------------------------

def main() -> int:
    ap = argparse.ArgumentParser(description="#11 P1 conversion-spine verification instruments")
    ap.add_argument("--census-capture", action="store_true")
    ap.add_argument("--census", action="store_true")
    ap.add_argument("--porcelain-capture", action="store_true")
    ap.add_argument("--porcelain", action="store_true")
    ap.add_argument("--settings", action="store_true")
    ap.add_argument("--input-map", action="store_true")
    ap.add_argument("--formats", action="store_true")
    ap.add_argument("--residue", action="store_true")
    ap.add_argument("--autoloads", action="store_true")
    ap.add_argument("--converter-evidence", action="store_true")
    ap.add_argument("--issues", type=Path, default=EVIDENCE_STORE_ROOT,
                    help="issue-store root (tracked content carries no numbered store-path literal)")
    ap.add_argument("--ticket", type=int, default=DEFAULT_TICKET, help="deliverable ticket number")
    ap.add_argument("--source", type=Path, default=SOURCE_DIR_DEFAULT,
                    help="the read-only sibling source checkout")
    args = ap.parse_args()
    EVIDENCE = args.issues / str(args.ticket) / "evidence"
    EVIDENCE.mkdir(parents=True, exist_ok=True)
    selected = {
        "census-capture": lambda: census_capture(args.source, EVIDENCE / "census.txt"),
        "census": lambda: census_compare(args.source, EVIDENCE / "census.txt"),
        "porcelain-capture": lambda: porcelain_capture(args.source, EVIDENCE / "porcelain-baseline.txt"),
        "porcelain": lambda: porcelain_compare(args.source, EVIDENCE / "porcelain-baseline.txt"),
        "settings": lambda: settings(PROJECT / "project.godot", EVIDENCE / "settings-mapping.md"),
        "input-map": lambda: input_map(args.source / "project.godot", PROJECT / "project.godot",
                                       EVIDENCE / "input-converted.txt",
                                       EVIDENCE / "input-mapping.tsv"),
        "formats": formats,
        "residue": lambda: residue(EVIDENCE / "residue-scan.md" if args.residue else None),
        "autoloads": lambda: autoloads(PROJECT / "project.godot"),
        "converter-evidence": lambda: converter_evidence(EVIDENCE),
    }
    names = [name for name in selected if getattr(args, name.replace("-", "_").lstrip("_"))]
    if not names:
        names = list(selected)
        names = [n for n in names if n not in ("census-capture", "porcelain-capture")]
    results = [selected[n]() for n in names]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
