---
name: data-files
description: Rules for data files — JSON validity, naming conventions
---

# Data File Rules

## JSON Validity
- All JSON data files MUST be valid per the JSON specification
- Trailing commas are FORBIDDEN
- Comments are FORBIDDEN in JSON files (use a separate `.md` documentation file)
- Files MUST use UTF-8 encoding without BOM

## Naming Conventions
- Data files use `kebab-case` — lowercase letters and hyphens only
- Scene files (`.tscn`) use `PascalCase` matching their root node name
- Resource files (`.tres`, `.res`) use `snake_case`
- Test data files use the prefix `test_` followed by the data domain name
