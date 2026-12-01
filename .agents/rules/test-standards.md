---
name: test-standards
description: Rules for test code — test naming, coverage requirements
---

# Test Standards Rules

## Test Naming
- Test function names MUST follow: `test_<unit>_<scenario>_<expected_result>`
- Test file names MUST follow: `test_<module_name>.gd`
- Test suite names MUST match the module they test

## Coverage Requirements
- All public functions MUST have at least one test
- Edge cases (empty input, null values, boundary conditions) MUST have dedicated tests
- Error paths MUST be tested — not just the happy path
- Integration tests MUST cover the primary user flow end-to-end
- Test coverage MUST be verified before marking a spec as complete
