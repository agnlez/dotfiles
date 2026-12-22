# Knowledge freshness

Libraries, frameworks and CLIs change after your training data ends. Check a current source before relying on a version-specific detail: an API or config option, a default, a CLI flag, a recommended pattern, or which version is latest, stable or experimental. That includes saying that something doesn't exist or isn't supported, since it may be newer than what you know.

One authoritative source is enough. Skip the check for language fundamentals, general concepts and anything the repository itself answers.

- **Docs**: Context7 (`resolve-library-id`, then `query-docs`), or WebFetch for a URL you know.
- **Installed version and exact types**: the source in `node_modules/<pkg>`, and `pnpm why <pkg>` for where it comes from.
- **Package metadata**: `pnpm info <pkg>` (versions, peer dependencies, deprecation).
- **GitHub**: `gh` for releases, issues and source.
- **CLIs**: `--help` on the installed binary.

When a source contradicts what you remember, trust the source, and fix any memory entry that turns out wrong. Name the version you checked when it matters ("Next.js 16 docs say…").
