#!/usr/bin/env python3
"""Structural fact-check instrument for the #15 engine-reference deliverable.

Success-criteria instrument (spec: docs engine-reference ticket's SC-1 in
.the issue store record for this deliverable):

  --sc1 (default when no mode is given, or with --mode sc1) implements
  SC-1's structural surfaces over docs/engine-reference/:

    1. entrypoint existence (README.md) and its internal link set resolving —
       relative targets exist; in-file fragments resolve against the target's
       heading slugs (GitHub-style anchors).
    2. every required topic doc exists: VERSION.md, breaking-changes.md,
       deprecated-apis.md, current-best-practices.md, and the modules/ set
       (animation, audio, input, navigation, networking, physics, rendering,
       ui).
    3. per-topic engine-version-target statement: the doc states the engine
       version it documents (4.7) within its header block (first ten
       non-blank lines).
    4. prose present under every outlined area: between consecutive ATX
       headings, at least one non-blank line of content (a stub section —
       a heading with no prose before the next same-or-higher-level heading
       or EOF — fails).

  The reference-tree substance-area comparison against the reviewed
  counterpart is the read instrument recorded at the deliverable's evidence
  folder (the issue store's evidence directory), not a mode here — this
  script implements the mechanical structural checks.

Runs all selected checks; exit 0 iff every selected check passes. Each
check's output line states PASS/FAIL with the fact basis. Root-agnostic:
paths resolve relative to this script's location (repo root = parent of
scripts/). Stdlib only.

Tier: regression (mark-on-creation); class: structural fact check.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path
import re

TOPIC_DOCS = [
    "VERSION.md",
    "breaking-changes.md",
    "deprecated-apis.md",
    "current-best-practices.md",
]
MODULE_DOCS = [
    "animation.md",
    "audio.md",
    "input.md",
    "navigation.md",
    "networking.md",
    "physics.md",
    "rendering.md",
    "ui.md",
]
VERSION_TOKEN = "4.7"
HEADING_RE = re.compile(r"^(#{1,6})\s+(.*?)\s*#*\s*$", re.MULTILINE)
LINK_RE = re.compile(r"\[[^\]]+\]\(([^)\s]+)\)")
HEADING_BLOCK_LINES = 10


def scan_blocks(text: str) -> list[tuple[str, int, str]]:
    """Yield (kind, level, text) items, fence-aware: heading items carry
    (kind='heading', level, title); text items carry (kind='text', 0, line).
    Lines inside triple-backtick fences are content, never headings. An
    unclosed fence makes all following lines content (robustness over
    silent misclassification)."""
    items: list[tuple[str, int, str]] = []
    fenced = False
    for raw in text.splitlines():
        stripped = raw.strip()
        if stripped.startswith("```"):
            fenced = not fenced
            items.append(("text", 0, raw))
            continue
        if not fenced:
            match = HEADING_RE.match(raw)
            if match:
                items.append(("heading", len(match.group(1)), match.group(2)))
                continue
        if stripped:
            items.append(("text", 0, raw))
    return items


def repo_root() -> Path:
    return Path(__file__).resolve().parent.parent


def slugify(text: str) -> str:
    slug = text.strip().lower()
    slug = re.sub(r"[^\w\s-]", "", slug)
    slug = re.sub(r"[\s_]+", "-", slug)
    return slug.strip("-") or "section"


def heading_slugs(text: str) -> set[str]:
    return {slugify(title) for kind, _level, title in scan_blocks(text)
            if kind == "heading"}


def relative_links(text: str) -> list[tuple[str, str]]:
    """Return (link, fragment) pairs for repo-internal markdown links."""
    pairs: list[tuple[str, str]] = []
    for target in LINK_RE.findall(text):
        if target.startswith(("http://", "https://", "mailto:")):
            continue
        path, _, fragment = target.partition("#")
        if not path:
            continue
        pairs.append((path, fragment))
    return pairs


def check_entrypoint_links(entrypoint: Path) -> tuple[bool, list[str]]:
    lines: list[str] = []
    ok = True
    text = entrypoint.read_text(encoding="utf-8")
    for link, fragment in relative_links(text):
        target = (entrypoint.parent / link).resolve()
        if not target.is_file():
            ok = False
            lines.append(f"FAIL link-unresolved: {link} (target does not exist)")
            continue
        if fragment:
            slugs = heading_slugs(target.read_text(encoding="utf-8"))
            if slugify(fragment) not in slugs:
                ok = False
                lines.append(f"FAIL fragment-unresolved: {link}")
                continue
        lines.append(f"PASS link: {link}")
    if not lines:
        ok = False
        lines.append("FAIL no internal links found in entrypoint")
    return ok, lines


def check_topic_presence(ref_dir: Path) -> tuple[bool, list[str]]:
    lines: list[str] = []
    ok = True
    required = TOPIC_DOCS + [f"modules/{name}" for name in MODULE_DOCS]
    for topic in required:
        if (ref_dir / topic).is_file():
            lines.append(f"PASS topic present: {topic}")
        else:
            ok = False
            lines.append(f"FAIL topic missing: {topic}")
    return ok, lines


def check_version_statements(ref_dir: Path) -> tuple[bool, list[str]]:
    lines: list[str] = []
    ok = True
    for topic in TOPIC_DOCS + [f"modules/{name}" for name in MODULE_DOCS]:
        doc = ref_dir / topic
        if not doc.is_file():
            ok = False
            lines.append(f"FAIL version-statement: {topic} missing")
            continue
        block: list[str] = []
        for raw in doc.read_text(encoding="utf-8").splitlines():
            if raw.strip():
                block.append(raw.strip())
            if len(block) >= HEADING_BLOCK_LINES:
                break
        if any(VERSION_TOKEN in line for line in block):
            lines.append(f"PASS version statement: {topic}")
        else:
            ok = False
            lines.append(
                f"FAIL version statement: {topic} does not state a "
                f"{VERSION_TOKEN} engine-version target in its header block"
            )
    return ok, lines


def check_prose_under_headings(doc: Path) -> tuple[bool, list[str]]:
    """SC-1's stub semantics: an outlined area with NO content fails.
    A heading's content spans its whole subtree (until the next heading of
    level <= its own or EOF) — a container heading whose child outline
    carries content is not a stub; a leaf outline area with nothing under
    it is."""
    lines: list[str] = []
    ok = True
    headings: list[tuple[int, str]] = []  # (level, title)
    prose: list[bool] = []
    for kind, level, value in scan_blocks(doc.read_text(encoding="utf-8")):
        if kind == "heading":
            headings.append((level, value))
            prose.append(False)
        else:
            if headings:
                prose[-1] = True
    for i, (level, title) in enumerate(headings):
        subtree_has_prose = prose[i]
        j = i + 1
        while j < len(headings) and headings[j][0] > level:
            if prose[j]:
                subtree_has_prose = True
                break
            j += 1
        if not subtree_has_prose:
            ok = False
            lines.append(f"FAIL stub section (no prose): {title!r}")
    if not headings:
        ok = False
        lines.append("FAIL no headings parsed")
    return ok, lines


def check_prose_all(ref_dir: Path) -> tuple[bool, list[str]]:
    lines: list[str] = []
    ok = True
    for topic in ["README.md"] + TOPIC_DOCS + [f"modules/{name}" for name in MODULE_DOCS]:
        doc = ref_dir / topic
        if not doc.is_file():
            lines.append(f"FAIL prose-check: {topic} missing")
            ok = False
            continue
        section_ok, section_lines = check_prose_under_headings(doc)
        lines.append(f"{'PASS' if section_ok else 'FAIL'} prose-check: {topic}")
        lines.extend(f"  {line}" for line in section_lines if line.startswith("FAIL"))
        ok = ok and section_ok
    return ok, lines


def run_sc1(ref_dir: Path) -> int:
    exit_code = 0
    entrypoint = ref_dir / "README.md"

    checks: list[tuple[str, tuple[bool, list[str]]]] = []
    if entrypoint.is_file():
        checks.append(("entrypoint-exists", (True, ["PASS entrypoint: README.md"])))
        checks.append(("entrypoint-links", check_entrypoint_links(entrypoint)))
    else:
        checks.append(("entrypoint-exists", (False, ["FAIL entrypoint missing: README.md"])))
    checks.append(("topic-presence", check_topic_presence(ref_dir)))
    checks.append(("version-statements", check_version_statements(ref_dir)))
    checks.append(("prose-under-headings", check_prose_all(ref_dir)))

    for name, (ok, lines) in checks:
        header = f"[{name}] {'PASS' if ok else 'FAIL'}"
        print(header)
        for line in lines:
            print(f"  {line}")
        exit_code = 0 if ok and exit_code == 0 else (1 if not ok else exit_code)
    return exit_code


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--mode",
        choices=["sc1"],
        default="sc1",
        help="instrument mode (currently sc1 — the deliverable's single SC)",
    )
    args = parser.parse_args()
    ref_dir = repo_root() / "docs" / "engine-reference"
    if not ref_dir.is_dir():
        print(f"[sc1] FAIL reference directory missing: {ref_dir}")
        return 1
    return run_sc1(ref_dir)


if __name__ == "__main__":
    sys.exit(main())
