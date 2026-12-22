# Structure

Each tool gets a top-level directory. `install.sh` symlinks its files to their target locations, except `homebrew/`, which `brew bundle` reads.

Single-file root configs live at the repo root (e.g. `.editorconfig` → `~/.editorconfig`).

User scripts live in `bin/`; the installer symlinks each entry into `~/.local/bin/`.

The `zsh/.zshenv` file is special: it symlinks to `~/.zshenv` (not `~/.config/zsh/`), because it's the bootstrap file that sets `ZDOTDIR`.

The `claude/` directory contains Claude Code configuration (global CLAUDE.md, settings, rules, skills, templates) symlinked to `~/.claude/`. [`claude/settings.md`](../claude/settings.md) explains the choices in `settings.json`, which can't hold comments; it isn't linked, so it never loads into a session.

`claude/skills/` tracks the skills written here, plus `rex`, a stub that `rex skill setup` generates and no repository publishes. Third-party skills aren't tracked: [`claude/skills-lock.json`](../claude/skills-lock.json), the lockfile of the [`skills` CLI](https://github.com/vercel-labs/skills), pins each one to a commit and a content hash, and `install.sh` restores them into `~/.agents/skills/`, outside the repo.

The CLI only restores lockfiles for projects, not for global skills. `install.sh` works around that by treating the home directory as a project: it links the lockfile to `~/skills-lock.json` and runs `npx skills install` from `~`. A project's `.agents/skills/` and `.claude/skills/` are then the global directories.

Run the CLI from `~` with `-p` (project), not `-g`, so it writes to the tracked lockfile:

```sh
cd ~
npx skills add <owner>/<repo> -s <name> -p -a claude-code --symlink
npx skills update -p
```

- After adding a skill, add `claude/skills/<name>` to `.gitignore`, since the link to it is machine-local.
- Keep `--symlink`. For a single agent the CLI copies by default, and `~/.claude/skills` is a link to `claude/skills/`, so the files would end up in the repo.
- An update shows up as a new `commit` in the lockfile. Review the changes upstream before committing it.

`install.sh` also links every other skill in `~/.agents/skills/` (from installers such as `npx modern-web-guidance install`) by absolute path, because the CLI's relative links can break when `~/.claude/skills` is itself a link. A skill tracked in `claude/skills/` under the same name is left alone. If a skill disappears after an install or update, rerun the installer.

## Adding a new config

1. Create a directory: `tool-name/`
2. Add the config file(s)
3. Add symlink entries to `install.sh`
4. Update `CHANGELOG.md`
