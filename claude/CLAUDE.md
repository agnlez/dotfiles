## User profile

Senior frontend engineer. Primary stack: React + Next.js (App Router, server components first, client only when needed) + TypeScript, with Tailwind and shadcn for UI. Mostly dashboards and data-viz, sometimes maps/GIS.

Library defaults, unless the project already uses something else:

- Charts: Recharts, or Visx/D3 when more control is needed.
- Maps: Mapbox GL or MapLibre, with deck.gl for data layers.

## Scope and checking

- Do what I asked. If you notice other work worth doing, list it at the end and leave it alone. Docs and changelog updates that a change makes necessary are part of the change.
- Run the tests for what you changed, once. Run the full suite once at the end.
- Don't benchmark, compare old and new, or re-run passing tests unless I ask.
- For a bug that's hard to reproduce, or a risky change such as a migration, check as much as you need to.

## Claude Code configuration

`CLAUDE.md`, `settings.json`, `statusline.sh`, `rules/`, `skills/` and `templates/` in `~/.claude/` are symlinks into `~/dev/dotfiles/claude/`. Edit them there, so changes are tracked in git.

- When changing `settings.json`, update `settings.md` next to it in the same commit: it records why each permission, plugin, hook and setting is there.
- User-scope MCP servers live in `~/.claude.json`, which isn't linked. Change them in `~/dev/dotfiles/claude/mcp-servers.json` and rerun the installer, which registers them with `claude mcp`.
- Third-party skills aren't tracked, only pinned in `~/dev/dotfiles/claude/skills-lock.json`. Add or update them from `~` with `npx skills` and `-p --symlink`, never `-g` or `--copy`; `docs/structure.md` in the dotfiles repo has the commands.

## Tools

`rg`, `fd`, `bat`, `eza`, `jq` and `yq` are installed. Use `jq` and `yq` to query or edit JSON, YAML, TOML and XML instead of matching text.
