# Dotfiles

Personal dotfiles for macOS (Apple Silicon), set up by `install.sh`. See [docs/structure.md](docs/structure.md) for how the repo is organized.

## What's included

| Directory   | Contents                                                                   |
| ----------- | -------------------------------------------------------------------------- |
| `zsh/`      | Zsh config with zinit, fzf (with `fd`), zoxide, atuin history              |
| `git/`      | Git config with SSH signing (1Password), delta pager, trunk-based defaults |
| `starship/` | Custom two-line prompt (directory, git, nodejs, docker, duration)          |
| `ghostty/`  | Terminal config in Ghostty format, read by cmux (Monaspice Nerd Font)      |
| `atuin/`    | Atuin shell history config (daemon, directory-scoped up-arrow)             |
| `claude/`   | Claude Code global settings, rules, skills, and templates                  |
| `homebrew/` | Brewfile with formulas, casks, and fonts                                   |
| `bin/`      | User scripts symlinked into `~/.local/bin`                                 |

## Before wiping a machine

These live outside the repo, and nothing recreates them. Copy them somewhere safe, then put them back at the same paths after running the installer:

- `~/.gitconfig.local` and `~/.config/git/allowed_signers`: git identity and signature verification
- `~/.ssh/config`: SSH host aliases
- Uncommitted changes in this repo (`git status`)

## Install

The installer can be rerun safely: installed packages are skipped and correct links are left alone. Rerun it after pulling changes too, since new links only appear when it runs.

On a fresh Mac, the first `git` call prompts to install the Xcode Command Line Tools. Accept, and run the command again once they're installed.

```sh
mkdir -p ~/dev
git clone https://github.com/agnlez/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
./install.sh
```

Clone over HTTPS: the SSH key lives in 1Password, which isn't set up yet. Switch the remote to SSH once it is (see [1Password](#1password)).

The install script will:

1. Install Xcode Command Line Tools (if missing)
2. Install Homebrew (if missing)
3. Install all packages from the Brewfile (a failure doesn't stop the linking; rerun the script once it's fixed)
4. Install the Node version pinned in `.node-version` via fnm and make it the default
5. Install Claude Code via the native installer (self-contained, auto-updating)
6. Create `~/dev`, where all projects live
7. Symlink config files to their expected locations
8. Back up any existing files to `~/.dotfiles-backup/`

## After install

### 1Password

- Sign into 1Password and enable the SSH agent
- Add your SSH key to 1Password and register the public key on GitHub as **both** an authentication key _and_ a signing key
- Switch the dotfiles remote to SSH: `git -C ~/dev/dotfiles remote set-url origin git@github.com:agnlez/dotfiles.git`

`git/.gitconfig` signs with `op-ssh-sign` at 1Password's default path (`/Applications/1Password.app/...`). If 1Password is installed elsewhere, override `program` in `~/.gitconfig.local` under `[gpg "ssh"]`.

### Git identity

The installer creates `~/.gitconfig.local` from `git/.gitconfig.local.example` on first run. It's loaded via `[include]` at the end of `~/.gitconfig` and **overrides** it, so machine-specific values (e.g. a non-default 1Password path) belong here too. Fill in:

- `name` and `email`
- `signingkey`: the private key stays in 1Password, so there's no key file to point at. Use the public key itself, prefixed with `key::` (`key::ssh-ed25519 AAAA…`). Copy it from the key's item in 1Password, or list the agent's keys with `SSH_AUTH_SOCK=~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock ssh-add -L`. A plain `ssh-add -L` asks the macOS agent, which doesn't have it.

Then create `~/.config/git/allowed_signers` with a `you@example.com ssh-ed25519 AAAA…` line per key you trust, so git can verify signatures. Check with a commit and `git log --show-signature -1`.

### Claude Code MCP servers

User-scope MCP servers live in `~/.claude.json`, which isn't tracked: it's Claude Code's runtime state, holding caches, account details and server credentials. The servers themselves are listed in `claude/mcp-servers.json`, and `install.sh` registers each one with `claude mcp`, replacing any existing server of the same name. To add or change a server, edit that file and rerun the installer.

- `${HOME}` in the file is replaced with your home directory at install time.
- Servers started with `npx` pass `--prefix ${HOME}`. Claude Code starts MCP servers from the project root, and npm refuses to run when that project's `devEngines.packageManager` names another package manager (`EBADDEVENGINES`). `--prefix` makes npm read your home directory instead, which has no `package.json`.
- The Playwright server is registered here instead of through the `playwright` plugin, which is disabled in `settings.json`: the plugin starts `npx` without `--prefix`, and its config can't be changed.
- Servers that need credentials, such as SonarQube, aren't in the file. Add them by hand with `claude mcp add -s user`.

### Apps

Sign into the rest (Slack, Spotify, etc.)

### Podman

The `podman-desktop` cask installs only the app. Open Podman Desktop and complete its onboarding to install the `podman` CLI (into `/opt/podman`) and start a machine. The zsh `docker` alias and the `bin/docker` shim both forward to it.

### Logitech mouse

When using a Logitech mouse, manage it with [Mouser](https://github.com/TomBadash/Mouser) — a lightweight, fully local, open-source alternative to Logitech Options+ — instead of the official Logitech app. There is no official Homebrew cask; download `Mouser-macOS.zip` (Apple Silicon) from the [releases page](https://github.com/TomBadash/Mouser/releases), extract, and move `Mouser.app` to `/Applications`.

## Project tooling (prek + oxfmt + oxlint)

Pre-commit formatting and linting are managed by [prek](https://github.com/j178/prek) (a Rust-based, drop-in pre-commit alternative) with [oxfmt](https://oxc.rs/docs/guide/usage/formatter.html), [oxlint](https://oxc.rs/docs/guide/usage/linter), and the standard [pre-commit-hooks](https://github.com/pre-commit/pre-commit-hooks). pnpm manages prek itself; oxc and pre-commit-hooks are pinned in `.pre-commit-config.yaml`.

After cloning, in `~/dev/dotfiles`:

```sh
pnpm install                                               # installs prek; prepare hook wires .git/hooks/pre-commit
git config blame.ignoreRevsFile .git-blame-ignore-revs     # skip the bulk-format commit in git blame
```

The same hooks run in CI on every push to `main` and every PR (`.github/workflows/lint.yml`), using the prek version pinned in `package.json`. A second CI job runs shellcheck on the scripts that no test runs: `install.sh`, `claude/statusline.sh` and `bin/docker`. Since commits go straight to `main`, CI flags a problem after the push rather than blocking it; the local hook is still the first line of defence.

`fnm` reads `.node-version` (Node 26); the standalone pnpm binary (from Homebrew) reads `devEngines.packageManager` in `package.json` (pnpm 12) and auto-switches to the pinned version. An installed pnpm 12.10 can't read the `lockfile.format` setting in `pnpm-workspace.yaml` and fails before it switches, so upgrade it first.
