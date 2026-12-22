# Structure

The dotfiles support macOS and Windows (see [ADR-0002](adr/0002-support-macos-and-windows.md)).

Each tool gets a top-level directory. Files are symlinked to their target locations by the installer for the current OS: `install.sh` on macOS, `install.ps1` on Windows. Each directory belongs to one scope:

| Scope   | Directories                                               | Linked by       |
| ------- | --------------------------------------------------------- | --------------- |
| Shared  | `atuin/`, `claude/`, `git/`, `starship/`, `.editorconfig` | both installers |
| macOS   | `ghostty/`, `homebrew/`, `zsh/`                           | `install.sh`    |
| Windows | `powershell/`, `scoop/`, `windows-terminal/`, `winget/`   | `install.ps1`   |

When a shared config needs a value that differs per OS (an install path, a binary name), that value goes in a per-OS file next to it, named `<file>.macos` or `<file>.windows`, and each installer links only its own. The shared file stays free of OS-specific values. For example, `git/.gitconfig` includes `~/.gitconfig.os`, which `install.sh` links to `git/.gitconfig.macos` and `install.ps1` to `git/.gitconfig.windows`.

Single-file root configs live at the repo root (e.g. `.editorconfig` → `~/.editorconfig`).

User scripts live in `bin/`; the installer symlinks each entry into `~/.local/bin/`. POSIX scripts (no extension) are macOS-only; `.cmd` and `.ps1` scripts are Windows-only.

The `zsh/.zshenv` file is special: it symlinks to `~/.zshenv` (not `~/.config/zsh/`), because it's the bootstrap file that sets `ZDOTDIR`.

The `claude/` directory contains Claude Code configuration (global CLAUDE.md, settings, rules, skills, templates) symlinked to `~/.claude/`. [`claude/settings.md`](../claude/settings.md) explains the choices in `settings.json`, which can't hold comments; it isn't linked, so it never loads into a session.

`claude/skills/` tracks the skills written here, plus `rex`, a stub that `rex skill setup` generates and no repository publishes. Third-party skills aren't tracked: [`claude/skills-lock.json`](../claude/skills-lock.json), the lockfile of the [`skills` CLI](https://github.com/vercel-labs/skills), pins each one to a commit and a content hash, and the installers restore them into `~/.agents/skills/`, outside the repo.

The CLI only restores lockfiles for projects, not for global skills. The installers work around that by treating the home directory as a project: they link the lockfile to `~/skills-lock.json` and run `npx skills install` from `~`. A project's `.agents/skills/` and `.claude/skills/` are then the global directories.

Run the CLI from `~` with `-p` (project), not `-g`, so it writes to the tracked lockfile:

```sh
cd ~
npx skills add <owner>/<repo> -s <name> -p -a claude-code --symlink
npx skills update -p
```

- After adding a skill, add `claude/skills/<name>` to `.gitignore`, since the link to it is machine-local.
- Keep `--symlink`. For a single agent the CLI copies by default, and `~/.claude/skills` is a link to `claude/skills/`, so the files would end up in the repo.
- An update shows up as a new `commit` in the lockfile. Review the changes upstream before committing it.

The installers also link every other skill in `~/.agents/skills/` (from installers such as `npx modern-web-guidance install`) by absolute path, because the CLI's relative links can break when `~/.claude/skills` is itself a link. A skill tracked in `claude/skills/` under the same name is left alone. If a skill disappears after an install or update, rerun the installer.

## Windows

The Windows directories map to these targets:

- `powershell/profile.ps1` → `$PROFILE.CurrentUserAllHosts` (`Documents\PowerShell\profile.ps1`), so every PowerShell 7 host loads it, IDE terminals included. `powershell/aliases.ps1` is linked next to it, where the profile dot-sources it from. The profile exits early in non-interactive sessions, so its aliases never shadow built-ins in scripts.
- `windows-terminal/dotfiles.json` → `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\dotfiles\`. It's a [JSON fragment](https://learn.microsoft.com/en-us/windows/terminal/json-fragment-extensions) rather than a linked `settings.json`, because Windows Terminal rewrites its settings file whenever it's changed from the UI. A fragment can't set global settings, and `profiles.defaults` in `settings.json` overrides it, so keep `colorScheme` and `font` out of the defaults.
- `winget/packages.json` and `scoop/scoopfile.json` aren't linked: `winget import` and `scoop import` read them. They mirror `homebrew/Brewfile`, minus macOS-only entries and apps not used on Windows (Podman Desktop, DBeaver, Slack, Chrome). Scoop covers only what winget lacks.

## Line endings

`.gitattributes` checks every file out with LF on both OSes, overriding Git for Windows' system-wide `core.autocrlf=true`: the files are symlinked into place and read by bash, zsh and git, which break on CRLF. `.cmd` and `.bat` files are the exception and use CRLF, which `cmd.exe` needs.

## Adding a new config

1. Create a directory: `tool-name/`
2. Add the config file(s)
3. Decide its scope (shared, macOS or Windows) and add it to the table above
4. Add symlink entries to the installer of each OS it applies to
5. Update `CHANGELOG.md`
