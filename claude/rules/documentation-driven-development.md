# Documentation

Documentation is part of the change, because a stale doc is worse than none.

**Before a non-trivial change**, read the README of the affected directory and search `docs/` and `docs/adr/` for the area's terms. Look for constraints and past decisions that shape the work.

**Before calling it done**, unless the change has no effect on public API, configuration, visible behavior or conventions:

- Search docs, READMEs and ADRs for what you changed (function names, config keys, feature terms). Fix or remove text that is no longer true.
- Add documentation only for what a reader can't get from the code and tests: a new concept or convention, a default others should follow, or a decision whose reasoning isn't visible. Put it close to the code it describes.
- List the docs you changed in the summary, or say in one line that nothing needed updating.

## Decision records

Write an ADR when a change picks between plausible alternatives, constrains future work or deliberately breaks an earlier pattern, and the code alone won't show why. ADRs live in `docs/adr/NNNN-kebab-case-title.md`, numbered in sequence, about one screen long, and follow `~/.claude/templates/adr.md`.

If the project has no `docs/adr/`, propose adopting ADRs before creating it. Until then, record the decision where the project already keeps such things, such as the README or the PR description.
