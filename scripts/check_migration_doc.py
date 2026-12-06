#!/usr/bin/env python3
"""Verification instruments for the #24 migration-roadmap deliverable.

Success-criteria instruments (spec: the P0 ticket's spec.md, store record):

  --sc1  content assertions on docs/migration/roadmap.md: the mandated design
         sections (target state; rolling workflow contract; P0-P5 phase graph
         with per-point scope/seams/exit-evidence; modernization mandate;
         template ownership map; trap table with the eight compiles-but-differs
         row classes; evergreen update contract).
  --sc2  derivation diff: the doc's progress markers against the issue store's
         ticket states (one issue.yaml per ticket record under the store root).
  --sc3  root ROADMAP.md carries the P0 ticket row + conversion staging line,
         cross-checked against the store record's number/title.

The store root and deliverable ticket number are flag parameters — tracked
content carries no numbered store-path literal (renumber-safe; the store mount
is a session-local worktree, so the SC-2/SC-3 derivations are session-bound
by design).

Runs all selected modes; exit 0 iff every selected mode passes. Root-agnostic:
paths resolve relative to this script's location (repo root = parent of
scripts/). Stdlib only.

Tier: regression (mark-on-creation); class: structural fact check.
"""
import argparse
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
DOC = REPO / "docs" / "migration" / "roadmap.md"
ROADMAP = REPO / "ROADMAP.md"

DEFAULT_TICKET = 24

# The eight compiles-but-differs trap classes the spec's SC-1 enumerates,
# asserted per row by a semantic marker each.
TRAP_CLASSES = [
    ("center-vs-corner map_to_local semantics", r"map_to_local.*[Cc]enter|[Cc]enter.*map_to_local"),
    ("collision-body identity (TileMap/TileMapLayer)", r"(body is TileMap|body-identity|reported (body|node).*[Tt]ileMap)"),
    ("shape-size semantics (extents half -> size full)", r"extents.*size|size.*extents"),
    ("angle direction flip (angle_to_point)", r"angle_to_point"),
    ("impulse argument-order swap", r"apply_impulse.*(order|swap|argument)|argument.*apply_impulse"),
    ("character-mode removal (MODE_CHARACTER)", r"MODE_CHARACTER"),
    ("collision layer/mask relocation to TileSet physics layers", r"[Tt]ileSet physics layer"),
    ("project-settings value/key traps", r"canvas_items"),
]


def failure_list(name, checks, header):
    fails = [n for n, ok in checks if not ok]
    print(header)
    for n, ok in checks:
        print(("  PASS  " if ok else "  FAIL  ") + n)
    print(f"{name}: {'exit 0' if not fails else f'{len(fails)} failing assertion(s)'}")
    return not fails


def sc1() -> bool:
    print("SC-1 content assertions on docs/migration/roadmap.md")
    if not DOC.is_file():
        print("  FAIL  doc exists at docs/migration/roadmap.md (missing)")
        print("SC-1: failing — 1 assertion")
        return False
    text = DOC.read_text(encoding="utf-8")
    checks = []
    add = lambda n, ok: checks.append((n, bool(ok)))
    add("file exists at docs/migration/roadmap.md", Path(DOC).is_file())
    add("target state section", re.search(r"\b[Tt]arget state\b", text))
    add("rolling workflow contract section", re.search(r"Workflow contract", text) and re.search(r"[Rr]olling", text))
    add("phase graph section", re.search(r"\b[Pp]hase graph\b|\b[Rr]oadmap points\b", text))
    add("per-point P0..P5 coverage", all(re.search(rf"\bP{i}\b", text) for i in range(6)))
    add("per-point Scope/Seams/Exit-evidence fields", all(re.search(r"\**" + k + r"\**:", text) for k in ("Scope", "Seams", "Exit evidence")))
    add("modernization mandate section", re.search(r"[Mm]odernization mandate", text))
    add("template ownership map section", re.search(r"[Tt]emplate[- ][oO]wnership", text))
    add("modernization mandate cites TileMapLayer headliner", "TileMapLayer" in text)
    add("mandate cites the witnessed encounter ticket", "#23" in text)
    for label, pat in TRAP_CLASSES:
        add(f"trap row class: {label}", re.search(pat, text) is not None)
    trap_rows = trap_table_rows(text)
    add(f"trap table has >= 8 data rows (found {trap_rows})", trap_rows >= 8)
    add("evergreen update contract section", re.search(r"^##\s+(Updating this roadmap|Evergreen update contract)\s*$", text, re.M) or re.search(r"evergreen update contract", text, re.I))
    add("store-first progress derivation contract stated", re.search(r"store first", text, re.I))
    add("in-place revision contract stated", re.search(r"in place", text, re.I))
    return failure_list("SC-1", checks, header="-" * 74)


def trap_table_rows(text: str) -> int:
    """Count data rows of the trap-table markdown block (>= 8 required)."""
    m = re.search(r"^#+\s*.*[Tt]rap table.*$", text, re.M)
    if not m:
        return 0
    rows = 0
    for line in text[m.start():].splitlines()[1:]:
        if line.startswith("#"):
            break
        stripped = line.strip()
        if stripped.startswith("|") and not re.match(r"^\|[\s\-|:]+\|$", stripped):
            rows += 1
    return max(rows - 1, 0)  # minus the header row


def parse_markers(text: str):
    """Rows shaped: | P<n> | <marker> | <ticket '#N' or '-'/'—'> | <date> |"""
    pattern = re.compile(r"\|\s*P(\d)\s*\|\s*([a-zA-Z][a-zA-Z ]*?)\s*\|\s*(#(\d+)|[—\-])\s*\|\s*(\d{4}-\d{2}-\d{2})\s*\|")
    return {int(p): (marker.strip().lower(), (int(t) if t else None), date) for p, marker, _, t, date in pattern.findall(text)}


def parse_phase_graph_cells(text: str):
    """Phase-graph table Ticket cells shaped: | P<n> | work | #N (state ...) |

    Returns {point: (ticket, state_claim)} for annotated cells; unannotated
    cells ('none yet') carry no state claim and are skipped."""
    m = re.search(r"^#+\s*Phase graph\s*$", text, re.M)
    if not m:
        return {}
    cells = {}
    for line in text[m.end():].splitlines():
        if line.startswith("#"):
            break
        row = re.match(r"\|\s*P(\d)\s*\|.*?\|\s*#(\d+)\s*\((selected|delivered)", line)
        if row:
            cells[int(row.group(1))] = (int(row.group(2)), row.group(3))
    return cells


def store_state(issues_root: Path, number: int):
    """(status, title) for a store record, or None."""
    path = issues_root / str(number) / "issue.yaml"
    if not path.is_file():
        return None
    body = path.read_text(encoding="utf-8")
    m_status = re.search(r"^status:\s*(\S+)\s*$", body, re.M)
    m_title = re.search(r"^title:\s*['\"]?(.*?)['\"]?\s*$", body, re.M)
    return (m_status.group(1) if m_status else None, m_title.group(1) if m_title else None)


def sc2(issues_root: Path, ticket: int) -> bool:
    print("SC-2 derivation diff: doc progress markers vs issue store")
    checks, divergences = [], []
    def check(n, ok):
        checks.append((n, bool(ok)))
        if not ok:
            divergences.append(n)
    if not DOC.is_file():
        print("  FAIL  doc exists at docs/migration/roadmap.md (missing)")
        print("SC-2: failing — 1 divergence")
        return False
    text = DOC.read_text(encoding="utf-8")
    markers = parse_markers(text)
    check("marker table present in the doc (>= 6 point rows)", len(markers) >= 6)
    # P0 points at the deliverable ticket; its marker must match the ticket's
    # live store state under the evergreen marker vocabulary
    # (selected<->open, delivered<->closed) — the doc's update contract
    # re-derives the table at every loop transition, so the clause is
    # delivery-state agnostic (recorded amendment, ticket #11's cycle).
    p0 = markers.get(0)
    check(f"P0 references store ticket #{ticket}", p0 is not None and p0[1] == ticket)
    st0 = store_state(issues_root, ticket)
    ok0 = st0 is not None and p0 is not None and (
        (p0[0] == "selected" and st0[0] == "open") or
        (p0[0] == "delivered" and st0[0] == "closed"))
    check("P0 marker consistent with the deliverable ticket's store state (selected<->open, delivered<->closed)", ok0)
    # every selection/delivery marker must point to an existing ticket in a
    # consistent state; 'not selected' rows must claim no ticket.
    inconsistent = 0
    for point, (marker, ticket_ref, _date) in sorted(markers.items()):
        if point == 0:
            continue
        if marker == "not selected":
            if ticket_ref is not None:
                inconsistent += 1
                divergences.append(f"P{point}: 'not selected' claims ticket #{ticket_ref}")
            continue
        if ticket_ref is None:
            inconsistent += 1
            divergences.append(f"P{point}: marker '{marker}' carries no ticket ref")
            continue
        state = store_state(issues_root, ticket_ref)
        ok = state is not None and ((marker == "selected" and state[0] == "open") or (marker == "delivered" and state[0] == "closed"))
        if not ok:
            inconsistent += 1
            divergences.append(f"P{point}: marker '{marker}' contradicts store state of #{ticket_ref} ({state[0] if state else 'missing'})")
    check("no other marker contradicts the store", inconsistent == 0)
    # the phase-graph table's Ticket cells carry state claims too — the
    # marker-parse row grammar skips those cells, so they are parsed here
    # (#40's extension: the P4 cell's 'selected' claim vs the closed record
    # was exactly the observable the progress-table parse could not fail on)
    cells = parse_phase_graph_cells(text)
    check("phase-graph carries annotated ticket cells (>= 1)", len(cells) >= 1)
    cell_divergences = 0
    for point, (cell_ticket, cell_state) in sorted(cells.items()):
        state = store_state(issues_root, cell_ticket)
        ok = state is not None and ((cell_state == "selected" and state[0] == "open") or (cell_state == "delivered" and state[0] == "closed"))
        if not ok:
            cell_divergences += 1
            divergences.append(f"phase-graph cell P{point}: '{cell_state}' contradicts store state of #{cell_ticket} ({state[0] if state else 'missing'})")
    check("no phase-graph ticket cell contradicts the store", cell_divergences == 0)
    ok = failure_list("SC-2", checks, header="-" * 74)
    if divergences:
        for d in divergences:
            print(f"  divergence: {d}")
    return ok


def sc3(issues_root: Path, ticket: int) -> bool:
    print("SC-3 root ROADMAP.md derived rows vs the store")
    checks = []
    add = lambda n, ok: checks.append((n, bool(ok)))
    if not ROADMAP.is_file():
        add("root ROADMAP.md exists", False)
        return failure_list("SC-3", checks, header="-" * 74)
    text = ROADMAP.read_text(encoding="utf-8")
    add("ROADMAP.md carries a #" + str(ticket) + " row", f"#{ticket}" in text)
    row = re.search(rf"^\|\s*{ticket}\s*\|.*$", text, re.M)
    add("row appears in a derived table", row is not None)
    add("row names the migration roadmap work", row is not None and re.search(r"migration roadmap", row.group(0), re.I) is not None)
    st = store_state(issues_root, ticket)
    add(f"store cross-check: store record #{ticket} numbering matches the row", st is not None)
    add("store cross-check: record title names the migration roadmap document", st is not None and "migration roadmap document" in (st[1] or "").lower())
    add("conversion staging line present (converted design staged for P1+ selection)", re.search(r"[Cc]onversion.{0,40}staging|staging.{0,40}[Cc]onversion|P1", text) is not None)
    return failure_list("SC-3", checks, header="-" * 74)


def roadmap_store(issues_root: Path) -> bool:
    """#40's root ROADMAP.md extraction mode: the derived tables (Delivered /
    Pending) and the narrative state claims (staging line, Not-yet-spec'd
    P5 line) parsed against the store — every enumerated element observable."""
    print("ROADMAP-STORE root ROADMAP.md derived view vs the issue store")
    checks = []
    add = lambda n, ok: checks.append((n, bool(ok)))
    divergences = []
    if not ROADMAP.is_file():
        add("root ROADMAP.md exists", False)
        return failure_list("roadmap-store", checks, header="-" * 74)
    text = ROADMAP.read_text(encoding="utf-8")

    def table_rows(section_title: str):
        m = re.search(rf"^#+\s*{re.escape(section_title)}.*$", text, re.M)
        rows, section = {}, ""
        if not m:
            return rows
        tail = text[m.end():]
        end = re.search(r"^#+\s", tail, re.M)
        section = tail[:end.start()] if end else tail
        for line in section.splitlines():
            row = re.match(r"\|\s*(\d+)\s*\|(.*)", line)
            if row and not re.match(r"^\|[\s\-|:]+\|$", line.strip()):
                rows[int(row.group(1))] = line
        return rows

    delivered_rows = table_rows("Delivered")
    pending_rows = table_rows("Pending")
    add("Delivered table carries rows (>= 5)", len(delivered_rows) >= 5)
    add("Pending table carries rows (>= 1)", len(pending_rows) >= 1)
    for number, _line in sorted(delivered_rows.items()):
        st = store_state(issues_root, number)
        ok = st is not None and st[0] == "closed"
        if not ok:
            divergences.append(f"Delivered row #{number} vs store state '{st[0] if st else 'missing'}'")
    add("every Delivered-table row's ticket is closed in the store",
        all((store_state(issues_root, n) or (None,))[0] == "closed" for n in delivered_rows))
    for number, _line in sorted(pending_rows.items()):
        st = store_state(issues_root, number)
        ok = st is not None and st[0] == "open"
        if not ok:
            divergences.append(f"Pending row #{number} vs store state '{st[0] if st else 'missing'}'")
    add("every Pending-table row's ticket is open in the store",
        all((store_state(issues_root, n) or (None,))[0] == "open" for n in pending_rows))
    # the conversion ladder's delivered tickets must surface in the Delivered
    # table (the spec-enumerated set — a closed record pending here is a stale
    # derived row)
    ladder = [30, 33, 15, 18, 11, 27]
    missing = [n for n in ladder if (store_state(issues_root, n) or (None,))[0] == "closed" and n not in delivered_rows]
    add("the delivered conversion-ladder tickets all appear in the Delivered table", not missing)
    if missing:
        divergences.append(f"closed ladder tickets missing from Delivered: {missing}")
    # narrative staging claims: `P<n> delivered — PR #M` / `P<n> selected — #k`
    phase_ticket = {1: 11, 2: 27, 3: 30, 4: 33, 5: 40}
    claim_bad = []
    for m2 in re.finditer(r"P([0-9])\s+(selected|delivered)\b", text):
        point, marker = int(m2.group(1)), m2.group(2)
        want = phase_ticket.get(point)
        if want is None:
            continue
        st = store_state(issues_root, want)
        ok = (marker == "selected" and st is not None and st[0] == "open") or (marker == "delivered" and st is not None and st[0] == "closed")
        checks.append((f"narrative 'P{point} {marker}' vs store #{want} '{st[0] if st else 'missing'}'", bool(ok)))
        if not ok:
            claim_bad.append(f"P{point} {marker}")
    add("no narrative staging claim contradicts the store", not claim_bad)
    if claim_bad:
        divergences.append(f"staging claims: {claim_bad}")
    # the Not-yet-spec'd section carries no P5 line (the ladder is delivered)
    m3 = re.search(r"^##\s+Not yet spec'd\s*$", text, re.M)
    add("Not-yet-spec'd section present", m3 is not None)
    if m3:
        tail = text[m3.end():]
        end = re.search(r"^#+\s", tail, re.M)
        section = tail[:end.start()] if end else tail
        bad_p5 = re.search(r"P5", section) is not None
        add("the Not-yet-spec'd section carries no P5 deferral line", not bad_p5)
        if bad_p5:
            divergences.append("Not-yet-spec'd still lists P5")
    ok = failure_list("roadmap-store", checks, header="-" * 74)
    if divergences:
        for d in divergences:
            print(f"  divergence: {d}")
    return ok


def agents_surface() -> bool:
    """SC-9 (#27): root AGENTS.md names the engine-tooling routes."""
    import re as _re
    agents = REPO / "AGENTS.md"
    checks, adds = [], []
    if not agents.is_file():
        print("  FAIL  root AGENTS.md exists (missing)")
        return failure_list("agents-surface", [("root AGENTS.md exists", False)], header="-" * 74)
    text = agents.read_text(encoding="utf-8")
    routes = [
        ("provision engine tooling route", r"scripts/provision-godot\.sh"),
        ("engine launcher route", r"\./launch\.sh|\blaunch\.sh"),
        ("headless test harness route", r"scripts/run-tests\.sh"),
        ("gdmcp CLI route", r"\.tools/gdmcp/bin/gdmcp"),
    ]
    for n, pat in routes:
        add = _re.search(pat, text) is not None
        adds.append(add)
        checks.append((n, add))
    primary = _re.search(r"gdmcp-primary|[Pp]rimary.*gdmcp|gdmcp.*[Pp]rimary|primary interaction path", text) is not None
    checks.append(("gdmcp-primary ruling stated (the agent's primary engine interaction path)", primary))
    return failure_list("agents-surface", checks, header="-" * 74)


def prose_state(issues_root: Path) -> bool:
    """SC-8's derived-state-claims scan: root ROADMAP.md's narrative state
    phrases match the store (no stale `P1 selected` against the closed #11)."""
    import re as _re
    print("PROSE root ROADMAP.md derived state claims vs the store")
    checks = []
    if not ROADMAP.is_file():
        checks.append(("root ROADMAP.md exists", False))
        return failure_list("prose", checks, header="-" * 74)
    text = ROADMAP.read_text(encoding="utf-8")

    def state(number: int) -> str:
        s = store_state(issues_root, number)
        return (s[0] if s else "missing")

    # narrative selection phrase: `(P<N> selected ...)` claims against store
    stale = []
    for m in _re.finditer(r"P([0-9])\s+(selected|delivered)", text):
        point, marker = int(m.group(1)), m.group(2)
        # phase markers on the migration doc name points not tickets; the
        # narrative claims checked here are the P1/P2 conversion states
        want_ticket = {1: 11, 2: 27}.get(point)
        if want_ticket is None:
            continue
        st = state(want_ticket)
        ok = (marker == "selected" and st == "open") or (marker == "delivered" and st == "closed")
        checks.append((f"narrative 'P{point} {marker}' vs store #{want_ticket} state '{st}'",
                       bool(ok)))
        if not ok:
            stale.append(f"P{point} {marker}")
    # the staging line's phase range: P1 delivered claims leave P3-P5 staged
    m = _re.search(r"staged as P([0-9])\D*P([0-9])", text)
    checks.append(("staging line present with a phase range (P1-P5 family)",
                   m is not None and (m.group(1), m.group(2)) == ("1", "5")))
    ok = failure_list("prose", checks, header="-" * 74)
    return ok




def main() -> int:
    parser = argparse.ArgumentParser(description="#24 migration-roadmap verification instruments")
    parser.add_argument("--sc1", action="store_true", help="SC-1 content assertions")
    parser.add_argument("--sc2", action="store_true", help="SC-2 store-derivation diff")
    parser.add_argument("--sc3", action="store_true", help="SC-3 ROADMAP.md derived rows")
    parser.add_argument("--prose", action="store_true",
                        help="SC-8 (#27): root ROADMAP.md derived state claims vs the store")
    parser.add_argument("--roadmap-store", action="store_true",
                        help="#40: root ROADMAP.md derived tables + narrative claims vs the store")
    parser.add_argument("--agents-surface", action="store_true",
                        help="SC-9 (#27): root AGENTS.md names the four engine-tooling routes")
    parser.add_argument("--issues", type=Path, default=REPO / ".issues", help="issue-store root (session-local mount; default: the repo-root store)")
    parser.add_argument("--ticket", type=int, default=DEFAULT_TICKET, help="deliverable ticket number (default 24)")
    args = parser.parse_args()
    selected = [fn for fn, requested in (
        (lambda: sc1(), args.sc1),
        (lambda: sc2(args.issues, args.ticket), args.sc2),
        (lambda: sc3(args.issues, args.ticket), args.sc3),
        (agents_surface, args.agents_surface),
        (lambda: prose_state(args.issues), args.prose),
        (lambda: roadmap_store(args.issues), args.roadmap_store),
    ) if requested]
    if not selected:
        selected = [sc1, lambda: sc2(args.issues, args.ticket), lambda: sc3(args.issues, args.ticket)]
    results = [fn() for fn in selected]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
