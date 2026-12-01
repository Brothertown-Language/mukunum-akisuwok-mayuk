<!-- SPDX-FileCopyrightText: 2026 michael-conrad -->
<!-- SPDX-License-Identifier: MIT -->
<!-- Provenance: AI-generated -->
---
name: godot-audit-project-health
description: Known limitations and false-positive behavior of the godot_mcp audit_project_health / _tool_detect_broken_scripts method — treat its verdict as advisory, never as a project-health gate
---

# godot_mcp `audit_project_health` — Method Limitations & False-Positive Behavior

## Context

The godot_mcp `audit_project_health` tool (and its underlying `_tool_detect_broken_scripts`
method) reports valid gdUnit4 scripts as "broken" due to two false-positive mechanisms in its
isolated-reload diagnostic harness. Treat the `broken_scripts` output as **advisory**, not as a
hard project-health gate. This document grounds every claim in the verified code of
`addons/godot_mcp/tools/project_tools_native.gd` (read-only; do not modify) and the
gdUnit4 addon (valid and functional; do not patch).

## Method Mechanism (SC-1)

`audit_project_health` composes its status from three diagnostics (`_tool_audit_project_health`,
line 2553):

- `broken_scripts` — produced by `_tool_detect_broken_scripts` (line 2435), which calls
  `_analyze_script_diagnostics` (line 2605) on every `.gd` script.
- `missing_dependencies` — from `_tool_scan_missing_resource_dependencies`.
- `cyclic_dependencies` — from `_tool_scan_cyclic_resource_dependencies`.

`_analyze_script_diagnostics` (line 2605) reloads each `.gd` script **in isolation**:

1. It reads the file (`FileAccess.open`, line 2606) and gets its text.
2. It strips `class_name` declarations via `_strip_class_names` (line 2612), producing
   `validation_content`.
3. It creates a fresh `GDScript.new()`, assigns `validation_content` to `source_code`, and calls
   `reload()` (lines 2613-2615). The isolated reload has **no project global-class registry** —
   it sees only the stripped source of the single script, plus optional autoload/global-class
   `var` declarations injected by `_build_autoload_declarations` (line 2687) on a retry.

`_strip_class_names` (line 2676) replaces only lines whose stripped text **begins with**
`class_name ` (line 2681) with an empty line; all other lines are passed through unchanged
(lines 2679-2684).

## False-Positive Mechanism A — Annotation-Prefixed `class_name` Not Stripped (SC-2)

`_strip_class_names` (line 2681) matches on `stripped.begins_with("class_name ")`. Because the
line is `strip_edges()`-ed first (line 2680), leading whitespace is normalized — but a line whose
first token is an annotation is **not** a line beginning with `class_name `.

gdUnit4 uses valid Godot 4.x syntax `@abstract class_name GdUnitXxx`. This was verified: **23
files** under `addons/gdUnit4/` contain `@abstract class_name` (e.g.
`src/GdUnitAssert.gd`, `src/core/GdUnitResultAssert.gd`, `src/doubler/GdFunctionDoubler.gd`).
Those annotation-prefixed lines are **not** stripped by `_strip_class_names`, so the reloaded
GDScript still declares the global class, and Godot emits **parse error 43** ("Class hides a
global script class") on the isolated reload. The original script is valid — the false positive
is an artifact of the strip predicate, not a defect in the script.

**Input boundary:** a line with leading whitespace before the annotation (e.g. `  @abstract
class_name Foo`) is still normalized by `strip_edges()` and still fails the `begins_with("class_name ")`
check, so it is also not stripped. Any annotation-prefixed `class_name` declaration — including
multiple annotations such as `@tool @icon class_name Foo` — produces the false positive.

## False-Positive Mechanism B — Self-Reference of Own Class Name Unresolvable (SC-3)

When `_strip_class_names` removes a script's own `class_name` declaration, any self-reference to
that class name later in the same script becomes unresolvable in the isolated reload, because the
isolated reload has no global-class registry.

Verified in `addons/gdUnit4/src/core/GdUnitResult.gd`:

- Line 1: `class_name GdUnitResult` — stripped by `_strip_class_names`.
- Self-references in the same file become unresolvable after the strip, including
  `GdUnitResult.new()` (lines 18, 25, 33, 42, 103), `GdUnitResult.serialize(self)` (line 88),
  and the `serialize`/`deserialize` signatures typed `GdUnitResult` (lines 91, 102).

The original script is valid; the failure is an artifact of reloading the stripped source without
the global-class registry.

## gdUnit4 Is Valid and Functional — Not Defective (SC-4)

gdUnit4 is **valid and functional**, not defective. The "not defective" claim is sourced from
issue **#78** (`[SPEC-FIX] Resolve gdUnit4 addon broken scripts`, now closed), which ran the
gdUnit4 test suite and confirmed the addon works. The scripts flagged as "broken" are false
positives from the two mechanisms above. Do not attempt to replace or patch the gdUnit4 addon
based on `audit_project_health` output. A code fix to `_strip_class_names` itself is out of scope
for this documentation (tracked separately); this document describes the tool's behavior as of
writing.

## Non-Proxy Verdict Semantics — Advisory, Not a Gate (SC-5)

`_tool_audit_project_health` computes (line 2588):

```gdscript
var hard_failures: int = summary["broken_scripts"] + summary["missing_dependencies"] + summary["cyclic_dependencies"]
```

and sets the verdict (lines 2589-2593):

```gdscript
var status: String = "healthy"
if hard_failures > 0:
    status = "failing"
elif summary["script_warnings"] > 0:
    status = "warning"
```

Because `broken_scripts` includes both false-positive mechanisms (A and B), a `status: "failing"`
verdict **is NOT a reliable proxy for runnability**. Do not treat it as a hard gate, and do not
"fix" code based solely on it.

**Required — verify actual project validity separately.** To confirm a project actually runs:

- Run the project (e.g. `godot_project_run`, or launch the game), and/or
- Use Godot headless parse check: `godot --headless --path <project> --check-only`.

Only the outcome of such a run — never the `broken_scripts` count or the `status: failing`
verdict alone — determines whether the project is genuinely broken.
