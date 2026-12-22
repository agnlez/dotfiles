# Test restraint

A test is code to maintain, so add one only where something is at risk. This is about which tests to write. Changed behavior still gets run and checked before you call it done.

- **Bug fix**: add one regression test that reproduces the bug. No need to ask.
- **Meaningful logic, a shared contract or a risky edge case** (branching, calculations, parsing, error paths): propose the tests first, one line each with the name and what it asserts, and let the user trim the list. Test the contract, not the internals.
- **Everything else**: no new tests. That covers renames, prop pass-through, config, styling and copy, tests that restate the implementation or exercise a framework, and paths already covered.

Look for existing coverage first, and extend a test file before creating one.

Write tests without proposing them when the user asks for tests or a coverage target, a TDD workflow is in effect, or the project requires them (CI thresholds, `CONTRIBUTING.md`).
