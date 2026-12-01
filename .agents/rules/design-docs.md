---
name: design-docs
description: Rules for design documents — required 8 sections, formula format
---

# Design Document Rules

## Required Sections
Every design document MUST include these 8 sections:

1. **Title and Metadata** — name, author, date, status, subsystem
2. **Intent and Executive Summary** — problem statement, root cause, approach chosen
3. **Success Criteria** — measurable, testable outcomes with evidence types
4. **File List** — all files affected, created, or modified
5. **Phases** — implementation phases with SC mappings
6. **Dependencies** — what this depends on and what depends on it
7. **Edge Cases** — failure modes, boundary conditions, error states
8. **Verification Plan** — how each SC is verified

## Formula Format
- Use `**bold**` for key terms on first reference
- Use `code` for file paths, function names, and variable names
- Use `---` horizontal rules between major sections
- Tables MUST have header rows with `|---|` separator
