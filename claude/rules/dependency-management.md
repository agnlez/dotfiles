# Dependency management

When changing dependencies (adding, bumping, migrating), follow these defaults beyond the general verification expected by `knowledge-freshness.md`.

## Migrations

Look for the official migration guide and codemod first (e.g. `@next/codemod`, `react-codemod`, `@biomejs/biome migrate`), and hand-write only the steps the codemod doesn't cover. Codemods handle edge cases that a manual rewrite misses.

## Peer dependency compatibility

Before bumping a major or minor version, verify peer dep requirements are satisfied by the rest of the tree. Use `pnpm info <pkg> peerDependencies` or `pnpm why <pkg>` rather than guessing from changelog summaries.
