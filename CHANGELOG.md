# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `claude/CLAUDE.md`: a "Scope and checking" section that keeps Claude to the request and caps routine test runs, since Opus 5.6 runs more checks by default
- `CLAUDE.md`: the command that runs this repo's checks
- `claude/settings.json`: `ask` also covers the claude.ai Atlassian connector's write tools, `git stash drop/clear`, `git restore`, `git checkout .`, and every form of `git clean` and `git reset --hard`. The Atlassian rules only named the plugin's tools, so writes through the connector ran unprompted
- `.gitignore`: the machine-local Orca skill links, and `claude/settings.json.bak`
- `claude/skills-lock.json`: the third-party skills to install, pinned to a commit and hash in the `skills` CLI's own lockfile format. `install.sh` and `install.ps1` link it to `~/skills-lock.json` and restore it with `npx skills install`, outside the repo, so the skills' files aren't tracked here. It holds `mole` (`tw93/Mole`), for the Mole maintenance CLI (`mo`), and `use-railway` (`railwayapp/railway-skills`), for operating Railway projects. `docs/structure.md` explains how to add and update skills
- `claude/settings.md`: the rationale for every permission group, plugin, hook, and session setting in `claude/settings.json`, which can't hold comments. Reasons come from this changelog and commit bodies; settings with no recorded reason say only what they do. `claude/CLAUDE.md` asks for it to be updated alongside `settings.json`, and `claude/README.md` and `docs/structure.md` link to it
- `claude/mcp-servers.json`: the user-scope MCP servers (Chrome DevTools, Next.js DevTools, Playwright, Railway). `install.sh` and `install.ps1` register each one with `claude mcp`, replacing any existing server of the same name, since `~/.claude.json` is runtime state and can't be tracked. The README's manual `claude mcp add` steps are gone.
- `install.sh` and `install.ps1` link each global skill in `~/.agents/skills` (installed with `npx skills add -g`) into `~/.claude/skills` by absolute path, replacing the `skills` CLI's relative links, which break because `~/.claude/skills` points into this repo. Skills tracked in `claude/skills/` under the same name are left alone.
- `install.ps1`: the Windows installer, the counterpart of `install.sh`, for PowerShell 7.
  - It checks that symlinks can be created (Developer Mode) and that winget is present.
  - It installs the winget and scoop lists (`--no-upgrade`, so reruns skip installed packages), the PSFzf module, Node via fnm and Claude Code.
  - It sets `PNPM_HOME` and prepends `~/.local/bin` and pnpm's bin directory to the user `PATH`, writing the raw registry value so existing `%VAR%` entries stay unexpanded and broadcasting the change to running apps.
  - It symlinks every shared and Windows config, backing up what's already there, and creates `~/.gitconfig.local` from the template.
  - It ends by warning when Windows Terminal's `profiles.defaults` sets `colorScheme` or `font`, which would hide the fragment's.
  - `-WhatIf` previews everything without changing anything.
- `.github/workflows/lint.yml`: `psscriptanalyzer` and `shellcheck` jobs for the PowerShell scripts and for `install.sh`, `claude/statusline.sh` and `bin/docker`, which no test runs. `PSScriptAnalyzerSettings.psd1` excludes `Write-Host` and `Invoke-Expression` warnings (the scripts are interactive, and the tools' shell integration is designed to be piped into it) and the BOM rule (everything requires PowerShell 7)
- `README.md`: Windows install steps, the 1Password note about disabling the "OpenSSH Authentication Agent" service, and a Windows Terminal section

- `powershell/profile.ps1` and `powershell/aliases.ps1`: the Windows counterpart of the zsh config, for PowerShell 7.
  - PSReadLine gets inline history suggestions and a menu on Tab.
  - fzf uses the same defaults as zsh, with PSFzf's Alt+T file picker and Alt+C directory jump.
  - fnm with cd switching, zoxide, atuin (Ctrl+R and up arrow) and starship.
  - The aliases are functions, since PowerShell aliases can't take arguments.
  - The profile returns early in non-interactive sessions (`-Command`, `-File`, `-NonInteractive`), so aliases such as `ls` and `cat` never shadow built-ins in scripts or tools.
  - A `webstorm` fallback finds the launcher under Program Files, which the installer leaves off `PATH`.
  - Not ported: oh-my-zsh's git aliases, the per-command fzf previews, podman completions and the `docker` alias.
- `winget/packages.json`: `winget import` list mirroring `homebrew/Brewfile`, plus PowerShell 7 and Windows Terminal. Raycast and WhatsApp come from the Microsoft Store source. Left out: macOS-only entries (`mole`, `cmux`), `portless` (no Windows package), and Podman Desktop, DBeaver, Slack and Chrome, which aren't used on Windows
- `scoop/scoopfile.json`: `scoop import` list for what winget doesn't package, which is the Monaspace Nerd Font and the Railway CLI
- `windows-terminal/dotfiles.json`: a Windows Terminal JSON fragment that sets up the PowerShell profile to match Ghostty.
  - It uses Catppuccin Latte or Gruvbox Material Dark depending on the system theme (the schemes come from iTerm2-Color-Schemes, Ghostty's source).
  - It also sets MonaspiceNe Nerd Font, an underscore cursor, `8, 4` padding and `~/dev` as the starting directory.
  - It's a fragment because Windows Terminal rewrites `settings.json`. `profiles.defaults` there overrides fragments, so `colorScheme` and `font` have to stay out of it

- `git/.gitconfig.macos` and `git/.gitconfig.windows`: per-OS git config, linked to `~/.gitconfig.os` and included before `~/.gitconfig.local`. macOS holds 1Password's `op-ssh-sign` path. Windows calls `op-ssh-sign.exe` by name (on `PATH` through its app execution alias) and uses Windows' OpenSSH (`core.sshCommand`) so git reaches 1Password's agent pipe. It also sets `core.autocrlf=input`, `core.symlinks` and `core.longpaths`. `install.sh` links the macOS file. **On the Mac, rerun `./install.sh` after pulling**: without `~/.gitconfig.os`, git has no signing program and signed commits fail
- `git/.gitignore_global`: ignore `Thumbs.db` and `desktop.ini`, Windows Explorer's metadata files
- `.gitattributes`: check out every file with LF on all OSes (CRLF for `.cmd`/`.bat`), overriding Git for Windows' system-wide `core.autocrlf=true`, which left shell scripts like `claude/statusline.sh` with CRLF endings that bash can't run
- `docs/adr/`: adopt ADRs (`0001`) and record the decision to support macOS and Windows from one repo with one directory per tool and one installer per OS (`0002`)
- `docs/structure.md`: a scope table (shared, macOS, Windows) for each tool directory, the `<file>.macos` / `<file>.windows` convention for per-OS values in shared configs, which `bin/` scripts each OS links, and the line-ending policy
- `.github/workflows/lint.yml`: run the prek hooks on every push to `main` and every PR, with the prek version pinned in `package.json`, so formatting and lint problems surface even when a machine has no local hook installed
- `.pre-commit-config.yaml`: a `deny-pattern` hook that fails on home-directory paths with a real username (`/Users/…`, `/home/…`, `C:\Users\…`), enforcing the machine-agnostic rule locally and in CI
- `claude/settings.json`: enable the `vizz-maps@vizzuality` plugin, which adds Vizzuality's react-map-gl patterns (LayerManager, controls, legends, camera state) for map work
- `claude/skills/rex/` and a `SessionStart` hook in `claude/settings.json`, both written by `rex skill setup`: the skill documents the `rex` CLI for driving Rex terminal sessions, tabs, and panes, and the hook runs `rex __internal session-start` so a Claude session inside Rex learns its session and pane IDs. The hook fails silently outside Rex or when `rex` isn't installed
- `README.md`: a "Before wiping a machine" checklist of data that lives outside the repo (git identity files, SSH config, uncommitted changes), and install notes on the Xcode Command Line Tools prompt and the `allowed_signers` file
- `claude/statusline.sh`: show the session's reasoning effort, dimmed, after the model name (e.g. `Opus 5.5 · high`); omitted for models without effort support
- `claude/statusline.sh`: track the Claude Code status line script that `claude/settings.json` already referenced, and symlink it to `~/.claude/statusline.sh` from `install.sh`
- `bin/docker`: track the shim that forwards `docker` to podman for child processes, where the zsh alias doesn't apply; the README documents installing the podman CLI through Podman Desktop's onboarding
- `install.sh`: install the Node version pinned in `.node-version` with fnm and make it the default, so `pnpm install` and Node-based tools work on a fresh machine
- `README.md`: document re-adding the user-scope Claude Code MCP servers, which live in the untracked `~/.claude.json`
- `.gitignore`: ignore `claude/skills/synced/` and `claude/skills/.trash/`, which Claude Code writes into the symlinked skills directory
- `homebrew/Brewfile`: declare tools that were installed but missing from the Brewfile, so a fresh install restores them — `mole`, `portless`, and `railway` formulae; `cmux` (now the daily terminal) and `podman-desktop` casks (the zsh `docker` alias and podman completions depend on it)
- `homebrew/Brewfile`: track the `pnpm` formula — brew is now the canonical install mechanism for the standalone pnpm binary
- `zsh/.zshrc`: generate podman zsh completions into `$XDG_CACHE_HOME/zsh/completions` and prepend that dir to `fpath` — Podman Desktop ships no completions, so `podman` (and the `docker` alias, which zsh resolves before completion lookup) had no tab completion; the file regenerates only when the podman binary is newer than the cache, keeping shell startup fast
- `README.md`: `### Logitech mouse` manual-install step — use [Mouser](https://github.com/TomBadash/Mouser) (local, open-source Logitech Options+ alternative) instead of the official Logitech app; installed from GitHub releases since no official Homebrew cask exists
- `zsh/aliases.zsh`: `docker` → `podman` alias, following the Docker Desktop removal — existing muscle memory and scripts typed interactively keep working against podman's Docker-compatible CLI
- `claude/CLAUDE.md`: `## Code Graph (codebase-memory-mcp)` section — guidance for querying the pre-indexed code graph via CLI: when to reach for it over grep (transitive consumers via `trace_path`, impact analysis via `detect_changes`, orientation via `get_architecture`) and when not to (point lookups); trust rules treating empty graph results as "unknown" rather than "none" (dynamic imports are invisible, Python edges unreliable, negatives require ripgrep verification); token hygiene (compact tools over `search_graph`, re-index after large refactors)
- `claude/hooks/cbm-code-discovery-gate`, `cbm-session-reminder`, `cbm-subagent-reminder`: hooks installed by codebase-memory-mcp — a PreToolUse augmenter that adds graph context to `Grep`/`Glob` calls (never blocks; fails silent), a SessionStart reminder injecting the code-discovery protocol on startup/resume/clear/compact, and a SubagentStart reminder pointing spawned subagents at the graph tools; the discovery-gate binary path uses `$HOME` instead of the hardcoded home directory the installer wrote
- `claude/skills/codebase-memory/SKILL.md`: skill documenting the knowledge-graph tools — decision matrix mapping questions to tool calls, exploration/tracing workflows, and quality-analysis recipes (dead code, fan-in/fan-out)
- `claude/settings.json`: wire the three cbm hooks into `PreToolUse` (`Grep|Glob`), `SessionStart` (startup/resume/clear/compact), and `SubagentStart`
- `homebrew/Brewfile`: track the `todoist-app` and `font-jetbrains-mono-nerd-font` casks, previously installed but untracked; the remaining untracked apps found in the 2.4.0 drift audit stay intentionally unmanaged

### Changed

- `claude/CLAUDE.md` and `claude/rules/`: cut to what Claude can't infer, written as plain sentences with their reasons, for Opus 5.6. Examples, skip lists, and cross-links between files that always load together are gone. `secrets-handling.md` and `dependency-management.md` are unchanged
- `claude/templates/rule.md`: a short scaffold that asks whether the rule is needed, replacing the sectioned one that made every rule long
- `claude/skills/github-pull-request/SKILL.md`: rewritten without the flowchart and the repeated mistakes table. It asks before renaming a pushed branch, as `branch-names.md` does, and uses placeholders instead of shell variables, which don't survive between Bash calls
- `claude/settings.json`: `allow` no longer covers `git push`, `branch`, `checkout`, `stash`, `rebase` and `config`, `pnpm`, `npm`, `gh` or `fd`. An allow rule skips auto mode's classifier, and these can lose work, publish it or run arbitrary code
- `git/.gitignore_global`: stop ignoring `CLAUDE.md`, `AGENTS.md`, `skills-lock.json`, `.claude/`, `.agents/`, `.mcp.json` and the Copilot instruction paths, so projects can track shared agent config such as the Claude setup synced from the team standards repo. Only personal or generated files stay ignored: `**/.claude/*.local.json` (nested too, so Claude Code doesn't append its own rule to this file), `.claude/worktrees/`, `CLAUDE.local.md` and `.playwright-mcp/`
- `claude/rules/secrets-handling.md`: cut down to the behavior no permission can enforce. It no longer lists secret prefixes or describes `settings.json`, it stops suggesting commands that print part of a value, and it adds "never put a value in a command" and "never read `.env*` indirectly". `pk_live_` is no longer listed as both secret and public
- `claude/rules/code-comments.md`: the ban on tool references is narrowed to trackers and collaboration tools (Jira, Figma, Slack, …) and ticket IDs in comments. Naming the browser, library or API a constraint comes from is explicitly fine, as the rule's own example already did
- `claude/rules/transient-artifacts.md`: points at the session scratch directory instead of a hand-made `mktemp -d` one, says that a skill asking to save plans in the repo is not a project convention, and describes its completion check by moment instead of by a plugin skill name
- `claude/rules/setup.md` → `claude/skills/js-project-setup/SKILL.md`: the greenfield JS/TS defaults are now a skill, loaded only when a project is being scaffolded instead of in every session
- `claude/rules/documentation-driven-development.md`: the pre-change scan is limited to the affected area, the end-of-task acknowledgement is only required when docs changed or the checks ran, the skip condition is one that can be judged from the diff, and ADRs are proposed before creating `docs/adr/` in a project that has none
- `claude/rules/documentation-driven-development.md`, `claude/rules/test-restraint.md`, `claude/skills/github-pull-request/SKILL.md` and `claude/README.md`: no longer name superpowers skills. The completion checks are described by moment (before claiming a task done, committing or opening a PR)
- `claude/settings.json`: `deny` also covers `*.pem`, `*.key`, `~/.ssh/id_*` and `~/.aws/credentials`. `ask` also covers reading `~/.npmrc` (it holds registry tokens next to plain config), `rg` on a `.env*` path and environment dumps (`printenv`, `env`)
- `README.md`: reorganize by OS.
  - Install has macOS and Windows subsections, plus a note that both installers are safe to rerun and should be rerun after pulling.
  - After install covers both OSes first (1Password, git identity with a per-OS way to list the agent's keys, MCP servers, apps), then macOS-only steps (Podman, Logitech mouse) and Windows-only ones (Windows Terminal).
- `claude/rules/setup.md`: the standalone pnpm comes from Homebrew on macOS and winget on Windows
- `git/.gitconfig`: move `gpg.ssh.program` out to the per-OS files and include `~/.gitconfig.os` before `~/.gitconfig.local`. Set `gpg.ssh.allowedSignersFile` to `~/.config/git/allowed_signers` here, since it's the same path on every machine; `git/.gitconfig.local.example` now only shows it as an optional override
- `install.sh`: exit early with a pointer to `install.ps1` when not run on macOS, instead of failing midway on `xcode-select`
- `.editorconfig`: use CRLF for `.cmd` and `.bat` files, matching `.gitattributes`
- `.claude/rules/machine-agnostic.md`: cover Windows, with its home-directory paths to avoid, the PowerShell environment variables to use instead, a preference for binaries on `PATH` over install paths, and keeping per-OS values out of shared files

### Removed

- `claude/settings.json`: `effortLevel`, which Claude Code ignores in user settings for Opus 5.5 and newer, `skipAutoPermissionPrompt`, a no-op since v2.1.353, and `feedbackDrafts`, whose feature was removed
- `claude/settings.json`: the `pnpx modern-web-guidance@latest` allow rule, and its `claude/skills/modern-web-guidance` link from `.gitignore`. The skill is no longer installed globally; projects that use it install it with the `skills` CLI and allowlist its CLI in their own settings
- `claude/rules/barrel-files.md` and `claude/rules/esm-exports.md`: the two JS/TS import and export rules, dropped for now. Their examples contradicted each other, and a linter can only enforce part of them
- `claude/settings.json`: the `superpowers` plugin, and `docs/superpowers/` from `git/.gitignore_global`, which only existed for its specs and plans
- `.pre-commit-config.yaml`: drop the `claude/skills/devstack-sync/` exclude, which never applied because the directory is gitignored
- `git/.gitconfig`: drop `rebase.gpgsign`, which isn't a git setting (rebased commits are already signed through `commit.gpgsign`)
- `atuin/config.toml`: drop `[sync] records`, which atuin 18.23 no longer reads
- `atuin/config.toml`: disable atuin AI (`[ai] enabled`), never used — no AI sessions, no `atuin ai` invocations, no atuin account
- `git/.gitignore_global`: drop `WARP.md`, left over from the Warp terminal
- `starship/starship.toml`: drop the `[hostname]` block, which never rendered because `$hostname` isn't in the prompt format
- `zsh/.zshrc`: delete the commented-out zellij auto-start block and the zellij rationale in the fzf comment (the `Alt+T` file-picker binding stays)
- codebase-memory-mcp integration, unused since it was added (no CLI or MCP calls across ~110 sessions): delete the `cbm-*` hooks in `claude/hooks/` and their `PreToolUse` (Grep/Glob), `SessionStart`, and `SubagentStart` entries in `claude/settings.json`, the `claude/skills/codebase-memory/` skill, and the "Code Graph" section of `claude/CLAUDE.md` — the hooks also told Claude to prefer the MCP server, contradicting the CLI-only guidance
- Unused skills `grill-me`, `grill-with-docs`, `improve-codebase-architecture`, `setup-matt-pocock-skills`, and `triage` (no invocations in the retained session history): delete their symlinks in `claude/skills/` — their content lived in a globally gitignored `.agents/skills/`, so a fresh clone would have left them dangling anyway
- `claude/hooks/optimize-images/` pre-commit WEBP hook, rarely used: delete the directory and its `PreToolUse` (Bash) entry in `claude/settings.json`. With no hooks left, drop the `claude/hooks` → `~/.claude/hooks` symlink from `install.sh` and its mentions in `claude/CLAUDE.md`, `README.md`, and `docs/structure.md`
- `claude/settings.json`: disable the `frontend-design`, `code-simplifier`, and `modern-web-guidance` plugins (never invoked) and drop the `googlechrome` marketplace that only served the latter
- `homebrew/Brewfile`: drop `gnupg` (git signing uses SSH via 1Password; nothing depends on it), the `ghostty` cask (replaced by cmux), the `discord` and `firefox` casks (unused), and `font-jetbrains-mono-nerd-font` (no editor or terminal config references it)
- `zsh/aliases.zsh`: drop `alias gl="git lg"` — the turbo-loaded OMZ git plugin overrode it with `git pull`, which is the behavior actually in use
- zellij, uninstalled from the machine: drop the `zellij` formula from `homebrew/Brewfile`, delete `zellij/config.kdl` and its symlink block in `install.sh`, delete `bin/zfzf` (the floating fzf picker only worked inside zellij; the zsh-side `Alt+T` fzf binding remains), remove the zellij auto-start block from `zsh/.zshrc`, and drop the `zellij/` and `zfzf` mentions from `README.md` and `docs/structure.md` — the generic `bin/` symlink mechanism in `install.sh` stays for future scripts
- `homebrew/Brewfile`: drop the `docker-desktop` cask — Docker Desktop is being uninstalled from the machine, so `brew bundle` should no longer reinstall it

### Fixed

- Claude Code MCP servers started with `npx` failed to connect in projects that pin pnpm through `devEngines.packageManager`: npm refuses to run there (`EBADDEVENGINES`), and Claude Code starts servers from the project root. They now pass `--prefix ${HOME}`, so npm reads the home directory instead. `claude/settings.json` disables the `playwright` plugin, whose `npx` command can't be changed, in favor of the server in `mcp-servers.json`, and its permission rule is now `mcp__playwright`.

- `install.ps1`: set the user environment variables before installing Node and Claude Code. On a first run, Claude Code's installer checked `PATH` before `~/.local/bin` had been added and warned that it was missing
- `starship/starship.toml`: show the Nerd Font branch and Node.js icons in the `git_branch` and `nodejs` segments, which rendered as a blank space because the glyphs were lost when the file was saved; they're now written as `\u` escapes so they can't be stripped again
- `.claude/rules/machine-agnostic.md`: use placeholder home paths in the example of what not to hardcode, instead of a real username
- `.editorconfig`: indent `Makefile`s with tabs, since `~/.editorconfig` applies to every project without its own and Makefile recipes require tabs; keep trailing whitespace in Markdown, matching the trailing-whitespace hook's `--markdown-linebreak-ext=md`, so two-space line breaks survive
- `claude/settings.json`: close permission gaps where rules didn't do what they intended — five Atlassian ask rules named tools the plugin no longer has, so Jira comments, Confluence edits, and its generic `executeWrite`/`executeDestructive` tools ran unprompted (now asked); force-push and delete ask rules only matched flags written right after `git push` (now matched anywhere, plus `+refspec` pushes); `pnpm dlx`/`create`/`publish` and `npm exec`/`x`/`init`/`create`/`publish` now ask, since `pnpm:*` and `npm:*` let them run remote packages or publish; writing `gh` calls (`gh api` with `-X`/`--method`/`-f`/`-F`/`--field`/`--raw-field`/`--input`, `gh repo edit`, `gh gist create`, `gh secret`) now ask; `curl` is no longer auto-allowed; the `.env.test` read allows, which the `.env*` deny always overrode, became deny exceptions; and `bat`/`jq`/`yq` commands mentioning `.env` ask, since the `.env*` deny only covers file commands Claude Code recognizes
- `claude/rules/knowledge-freshness.md`: name the Context7 tools by what they are, `resolve-library-id` and `query-docs`, instead of by the `mcp__context7` prefix, which doesn't exist and which changes with how the server is installed
- `claude/CLAUDE.md`: list `statusline.sh` in the symlink map
- `claude/skills/github-pull-request/SKILL.md`: find an existing `frontend` label with `gh label list --search`, since the plain listing returns only the first 30 labels and missed it in larger repos, which made the follow-up `gh label create` fail. The CI watch now waits up to two minutes for checks to register, since `gh pr checks --watch` exits with "no checks reported" right after `gh pr create`, and it runs as a background command instead of a subagent, which cost tokens for the whole wait
- `README.md`: clone over HTTPS, since the SSH key lives in 1Password, which a fresh machine doesn't have set up yet; the 1Password steps now include switching the remote back to SSH
- `install.sh`: a failed `brew bundle` no longer stops the script before any config is linked — Node is skipped if fnm is missing, and a closing warning asks for a rerun. The closing warnings also point out that signed commits need the 1Password SSH agent and `~/.config/git/allowed_signers`
- `git/.gitconfig`: include `~/.gitconfig.local` last, so machine-specific values override the tracked config as the README and template describe — at the top of the file, any tracked key defined later won. The 1Password `op-ssh-sign` path moves into the tracked config as the default; the template keeps `allowedSignersFile` and a commented `program` override
- `zsh/.zshrc`: correct the fnm comment — `fnm env --use-on-cd` switches Node per `.node-version`, it doesn't set up completions
- `claude/settings.json`: set the default permission mode under `permissions.defaultMode` (now `auto`), replacing a top-level `defaultMode: "acceptEdits"` that Claude Code doesn't read
- `git/.gitconfig.local.example`, `README.md`: set `signingkey` to the public key itself (`key::ssh-ed25519 …`) instead of `~/.ssh/id_ed25519.pub`, a file that doesn't exist when the key lives in 1Password; the README explains where to copy the key from and moves the 1Password steps before the git identity ones, since the key has to be in 1Password first

### Changed

- `claude/settings.json`: replace `includeCoAuthoredBy: false` with its successor, `attribution`, set to empty `commit` and `pr` strings so commits and PRs stay free of Claude attribution; turn off `feedbackDrafts`. `defaultMode` moving to the end of `permissions` comes from Claude Code rewriting the file
- Move the projects root from `~/Developer` to `~/dev`: `install.sh` creates `~/dev`, Ghostty opens there, and the README install commands and the `claude/CLAUDE.md` symlink map point at `~/dev/dotfiles`
- Bump Node from 24.18.0 to 24.21.0 in `.node-version` (still the 24 LTS line; 26 isn't LTS yet) and the pnpm pin from 12.5.1 to 12.10.1 in `package.json`
- `ghostty/config`: set the theme to `light:Catppuccin Latte,dark:Gruvbox Material Dark`. The dark theme had been picked in cmux's theme UI, which stores it in an untracked file under Application Support that also overrode the tracked `Catppuccin Macchiato`; clear that override with `cmux themes clear` so the tracked config applies
- `claude/settings.json`: auto-allow `yq` Bash commands, like the other read-only CLI tools (`jq`, `bat`, `eza`, `rg`, `fd`)
- `claude/rules/README.md` → `claude/README.md`: Claude Code loads every `.md` under `~/.claude/rules/`, so the 9 KB rules index was injected into every session as if it were a rule; its links and the templates README now point to the new location
- `claude/statusline.sh`: base the `/clear`/`/compact` hint levels on tokens in context (100k, 200k, 400k) instead of window percentage, so 1M-token windows warn as early as 200k ones; window fill still escalates the level at 60% and 80% so a small window warns before auto-compact
- `claude/statusline.sh`: show the context's `total_input_tokens` instead of summing the last call's usage (which included output tokens, and showed 0 when the per-call breakdown was absent); round the usage percentage to an integer; abbreviate million-token windows as `1M` rather than `1000k`; read all fields in a single `jq` call instead of ten; and drop stale comments
- Bump `@j178/prek` from 0.4.10 to 0.5.5, and the oxfmt (v0.60.0 → v0.71.0) and oxlint (v1.75.0 → v1.86.0) hook revisions in `.pre-commit-config.yaml`; running all hooks on the repo produced no changes. The README's prek note no longer names a pnpm major version
- `ghostty/config` is now maintained as cmux's terminal config: cmux reads the Ghostty config files, so the font, padding, and cursor settings still apply (cmux's own theme setting overrides the dark-mode theme). Fold in `term = xterm-256color` from the untracked `~/.config/ghostty/config` so it survives a reinstall; the README describes the directory accordingly and no longer lists Discord
- `claude/settings.json`: stop auto-allowing `node` and `npx` Bash commands, drop the pinned `model`, and set high effort for Opus 5.5 via `modelSettings`
- `git/.gitignore_global`: ignore `docs/superpowers/`, where the superpowers plugin writes its specs and plans
- Upgrade pnpm from 11.21.0 to 12.5.1 (the Rust rewrite): bump the `devEngines.packageManager` pin in `package.json` and regenerate `pnpm-lock.yaml`, upgrade the Homebrew `pnpm` formula, update the scaffold example in `claude/rules/setup.md` (and reword its Corepack rationale now that v12 has shipped) and the pinned-version note in `README.md`
- Migrate pnpm from Corepack to the standalone Homebrew binary — pnpm is dropping Corepack distribution ahead of its Rust rewrite (v12), and the Node-run shim adds startup overhead: `package.json` replaces the `packageManager` field with `devEngines.packageManager` (the standalone binary reads it and auto-switches to the pinned version), root `README.md` drops the `corepack enable` bootstrap step, `claude/rules/setup.md` scaffolds new projects with a `devEngines.packageManager` pin instead of `corepack use`, and `claude/rules/README.md` updates the setup.md summary; the Corepack `pnpm`/`pnpx` shims were removed from all fnm Node installs on the machine
- `claude/skills/github-pull-request/SKILL.md`: PR creation now assigns the PR to the author (`--assignee @me`, unless the user explicitly asks otherwise) and, when the diff is verified to be frontend work (judged from content — UI components, client-side code, styles, markup — skipping the label when in doubt), applies a `frontend` label, creating it in the base repo first if it doesn't exist (with a graceful fallback when the user lacks label-creation permission)

## [2.4.0] - 2026-07-24

### Added

- `homebrew/Brewfile`: track `gh`, `gnupg`, and `zellij` — all three were installed but missing from the Brewfile even though the repo depends on them (`gh` for GitHub workflows and skills, `gnupg` for the `commit.gpgsign = true` gitconfig, `zellij` for the tracked `zellij/config.kdl` and zshrc auto-start)
- `claude/rules/test-restraint.md`: rule against writing tests by default — a test must earn its place (bug-fix regression, meaningful logic, public contracts, real-risk edge cases) and never pad a minimal diff, restate the implementation, test the framework, or duplicate existing coverage; non-obvious test additions are proposed to the user (name + assertion, one line each) before being written; carve-outs for explicit user requests, active TDD workflows, and enforced project coverage conventions
- `claude/rules/code-comments.md`: rule keeping comments to the minimum — only decision context the code can't show (escalating to ADR/docs when the reasoning is architectural), non-obvious invariants, required directives with reasons, and convention-mandated API docs; forbids narrating code, justifying changes in comments, commented-out code, and any tool/vendor (Jira, Figma, Slack, …) or ticket (`PROJECT-123`) references unless the user explicitly allows them
- `claude/rules/agent-output-formats.md`: rule preferring machine/agent-oriented output formats when Claude invokes dev tools ad hoc (post-edit verification, confirming a fix) — preference order of purpose-built agent format > compact text > default, with verbose JSON reserved for post-processing; verified flag table (`oxlint --format agent`, `tsc --pretty false`, `vitest --reporter=agent`, `pytest -q --tb=short`, `playwright --reporter=line`); explicitly forbids injecting these flags into project scripts, pre-commit hooks, or CI, and carves out user-requested formats and output-as-deliverable
- `claude/settings.json`: set `model: "claude-opus-4-8"` to pin Opus 4.8 as the default model for every session
- `claude/settings.json`: enable `security-guidance@claude-plugins-official` plugin
- `bin/zfzf` + `install.sh` + `zellij/config.kdl`: floating fzf file picker for zellij. New `bin/` directory in the repo (each entry is symlinked into `~/.local/bin/` by `install.sh`); `zfzf` runs `fd | fzf --preview 'bat'`, then `zellij action toggle-floating-panes` + `write-chars` to insert the selection at the underlying pane's cursor. Bound to `Alt+T` in zellij's `shared_except "locked"` block via `Run "zfzf" { floating true; close_on_exit true }`. The zsh-side `Alt+T → fzf-file-widget` binding stays for shells outside zellij (Ghostty without a session, SSH, etc.)
- `claude/rules/transient-artifacts.md`: reasoning-level guardrail keeping plans, scratch notes, and MCP tool outputs (Playwright traces, Figma screenshots, exploration dumps) out of the project tree — directs ephemeral artifacts to `mktemp -d` under `$TMPDIR`, with explicit carve-outs for ADRs, READMEs, test fixtures, project-tracked plan documents, and artifacts that are themselves the deliverable; includes a `git status` check at completion time and forbids using `.gitignore` to paper over leaks
- `claude/CLAUDE.md`: `## User profile` section at the top — senior FE engineer (12y), React/Next App Router + RSC + TS, Tailwind + shadcn, dashboards/data-viz/GIS domain, with library defaults (Recharts or Visx/D3 for charts, Mapbox GL or MapLibre for maps, deck.gl for map data layers). Promoted from project-scoped auto-memory so it loads globally for every Claude Code session
- `claude/settings.json`: allow `Bash(eza:*)`, `Bash(rg:*)`, and `Bash(fd:*)` so the preferred `ls`/`grep`/`find` replacements (already declared in `claude/CLAUDE.md`'s tool preferences) run without permission prompts
- `zellij/config.kdl`: minimal zellij config — `theme "catppuccin-macchiato"` to match Ghostty, `default_shell "zsh"`; rest left at zellij defaults
- `zsh/.zshrc`: zellij auto-start block — exports `ZELLIJ_AUTO_EXIT=true` and runs `zellij setup --generate-auto-start zsh`; guarded with `$ZELLIJ` (no nesting), `$CLAUDECODE` (no wrapping inside Claude Code agent shells), and `$+commands[zellij]` (no error if zellij is uninstalled)
- `install.sh`: symlink `~/.config/zellij/config.kdl` → `zellij/config.kdl`
- `git/.gitconfig`: enable GPG signing for commits (`commit.gpgsign = true`) and rebases (`rebase.gpgsign = true`)
- `claude/settings.json`: enable `figma@claude-plugins-official` plugin
- `claude/settings.json`: set `skipAutoPermissionPrompt: true` to suppress the auto-permission prompt at session start
- `claude/skills/`: symlinks for `grill-me`, `grill-with-docs`, `improve-codebase-architecture`, `setup-matt-pocock-skills`, and `triage` pointing into the gitignored `.agents/skills/` directory so the skills source remains AI-managed while still being discoverable from `~/.claude/skills/` — `write-a-skill` discarded in favor of `superpowers:writing-skills`, which covers the same ground in greater depth (TDD-for-skills, CSO, token efficiency, rationalization closures)
- `zsh/.zshenv`: default `TERM` to `xterm-256color` when unset so non-interactive shells (e.g. agent/tool invocations) get a sane terminal type
- `claude/rules/knowledge-freshness.md`: rule consolidating verification of current sources before stating facts about libraries, frameworks, tools, or APIs — covers what to verify, how (Context7, WebFetch, `gh`, `pnpm info`/`why`, source reading, CLI `--help`, web search), conflict resolution when verified info disagrees with internal knowledge, and explicit carve-outs for stable fundamentals
- `claude/rules/barrel-files.md`: rule preferring direct imports over barrel files (`index.ts` re-exports) for app code, with carve-outs for library entry points and deliberately curated facades; covers dev-server cost, test isolation, tree-shaking reliability, and refactor friction
- `claude/rules/setup.md`: greenfield JS/TS defaults — pnpm via Corepack with `"packageManager"` pinning, fnm + `.node-version` for Node LTS, `pnpm-workspace.yaml` (with `savePrefix: ""` for exact pinning) even in single-package repos, `"type": "module"`, `.editorconfig` baseline, oxlint + oxfmt + prek with concrete config and hook wiring, framework-specific oxlint plugin guidance (Next.js example with overwrite-defaults caution and verification mandate), Vitest as the test runner; defers to higher-priority instructions and existing project tooling
- `claude/templates/adr.md`: lightweight ADR (Architectural Decision Record) template — Status/Date front-matter, Context, Decision, Alternatives Considered, Consequences. Lives at `~/.claude/templates/adr.md` after install for cross-project reuse
- `claude/templates/rule.md`: scaffold for new entries in `claude/rules/` — captures the canonical shape (optional `paths:` frontmatter, bold imperative lead with optional `## Hard rule` follow-up for reasoning-level guardrails, body sections, ✅/❌ examples, explicit "When this rule does not apply" skip clause, optional Related cross-references) with inline guidance on which shape fits which kind of rule
- `claude/templates/README.md`: index of the templates directory — table of templates with purpose and referenced-by columns, maintenance notes, and links to sibling directories
- `install.sh`: symlink `~/.claude/templates` → `claude/templates/`

### Changed

- `package.json`: bump the pinned package manager from `pnpm@11.0.6` to `pnpm@11.17.0` via `corepack use pnpm@latest`
- `.node-version`: bump the pinned Node version from 24.15.0 to 24.18.0, the latest release in the 24.x (Krypton) LTS line
- `docs/structure.md`: reconcile with the current repo layout — add `zellij/` to the tool-directory list, document the `bin/` → `~/.local/bin/` script symlinks, and list settings and templates among the symlinked `claude/` contents
- `.pre-commit-config.yaml`: bump hook revs via `prek update` — oxfmt `v0.48.0` → `v0.60.0` (now formats CSS/LESS/SCSS and css-in-js natively via `oxc_formatter_css`, formats GraphQL without the prettier fallback, and aligns git-ignore handling with oxlint) and oxlint `v1.63.0` → `v1.75.0` (adds the `react-compiler` rule and a batch of new unicorn/vue rules); `pre-commit-hooks` stays at `v6.0.0` (already latest); `prek run --all-files` passes with zero reformatting at the new revs
- `package.json`: bump `@j178/prek` from 0.3.12 to 0.4.10 — picks up large-repo `prek run` speedups (skipped diff checks for read-only/clean-worktree cases), live hook output streaming in the progress UI, hook `groups` run-time filters (`prek run --group ci`), full pre-commit language parity, and the `auto-update` → `update` command rename (nothing in this repo referenced the old name); 0.4.9 changed the cached-hook-env schema, so environments reinstalled automatically on first run
- `claude/settings.json`: switch the default model from Opus 4.8 to Fable 5 with the 1M-token context window (`claude-fable-5[1m]`)
- `claude/settings.json`: set `tui: "fullscreen"` to opt into the flicker-free alt-screen renderer with virtualized scrollback
- `zsh/.zshrc` + `bin/zfzf`: extend `FZF_DEFAULT_OPTS --bind` with preview-scroll keys — `ctrl-u`/`ctrl-d` for half-page, `shift-up`/`shift-down` for line-by-line. Same binds are also passed explicitly inside `zfzf` because zellij's `Run` inherits the server's env (captured at startup), so the global var doesn't propagate to floating panes after a `source ~/.zshrc`
- `zellij/config.kdl`: set `mouse_mode false` so the terminal (Ghostty) handles mouse events directly — restores clickable links and native text selection that zellij's mouse capture was intercepting
- `zellij/config.kdl` + `zsh/.zshrc`: stop unbinding `Ctrl+t` in zellij and move fzf's file-picker widget to `Alt+T` instead. `Ctrl+t` is back as zellij's Tab-mode entry; the zshrc snippet rebinds `fzf-file-widget` to `^[t` across `emacs`/`viins`/`vicmd` after sourcing `fzf --zsh`. `Ctrl+Shift+T` was the original ask but is indistinguishable from `Ctrl+T` in zsh without enabling the Kitty Keyboard Protocol + CSI-u bindings, so `Alt+T` was chosen as the portable equivalent
- `ghostty/config`: pin `command = /bin/zsh` so Ghostty spawns zsh directly instead of inheriting the system login shell — keeps the shell consistent across machines regardless of `/etc/passwd`
- `ghostty/config`: drop `no-cursor` from `shell-integration-features` so the shell integration can manage cursor style (e.g. beam in insert mode); `cursor-style = underline` still sets the baseline
- `zsh/.zshrc`: stop exporting `ZELLIJ_AUTO_ATTACH=true` so each new shell gets a fresh zellij session instead of re-attaching to an existing one — keeps tabs and panes scoped per Ghostty tab. `ZELLIJ_AUTO_EXIT=true` still closes the session when the shell exits
- `claude/settings.json`: set `skillListingBudgetFraction: 0.03` so the full set of plugin-supplied skills (vercel, superpowers, figma, atlassian, etc.) fits in the per-session skill listing instead of being truncated at the implicit 1% budget — costs ~15k extra tokens/session in exchange for keeping every skill description visible
- `claude/settings.json`: drop the bare `mcp__atlassian` and `mcp__context7` permission entries (now stale after removing duplicate top-level MCP registrations from `~/.claude.json`); rename `mcp__atlassian__*` ask-list entries to `mcp__plugin_atlassian_atlassian__*` so the existing permission posture continues to apply to the plugin-supplied Atlassian MCP tools
- `claude/rules/dependency-management.md`: slim down to migrations (prefer official codemods) and peer dependency verification; general "fetch docs / read changelogs" guidance moved to `knowledge-freshness.md`, post-change verification deferred to `superpowers:verification-before-completion`
- `claude/rules/`: strip Cursor-only `alwaysApply: true` frontmatter (no-op in Claude Code, which auto-loads every `.md` in `~/.claude/rules/`); add `paths:` scoping to `esm-exports.md` so it only loads when working with JS/TS source files
- `claude/rules/esm-exports.md`: rewrite around a strong "prefer named exports" default with concrete ✅/❌ examples (multi-export utility, single React component, barrel re-export, default-exported component, mixed default+named); reasons now cover refactor safety, re-export chain reliability, `import type` / `export type` per-symbol elision, and DevTools naming; cross-references `barrel-files.md` for whether to create a barrel in the first place
- `claude/rules/documentation-driven-development.md`: rewrite around an explicit completion-time gate. Anchors to `superpowers:verification-before-completion` so the doc-update step runs at the same moment as test/lint verification. Splits into two checks (existing-docs via `rg` for changed identifiers, missing-docs for new concepts/conventions/architectural decisions). Requires explicit `Docs updated: <files>` or `No doc updates needed because <reason>` acknowledgment in the end-of-task summary — implicit skip is not acceptable. Adds an ADR section covering when to create one, where they live (`docs/adr/NNNN-kebab.md` with the bootstrap ADR-0001 convention), and a path reference to the shared template
- `claude/CLAUDE.md`: list `claude/templates/` in the symlink map alongside rules, skills, and hooks
- `claude/rules/setup.md`: cross-reference `knowledge-freshness.md` from the framework-specific oxlint plugin guidance, making the verification dependency explicit
- `claude/rules/commit-messages.md`: codify Conventional Commits format (`<type>(<scope>): <description>`) and body discipline (subject says _what_, body says _why_). Includes type semantics table, breaking-change notation, ✅/❌ examples (subject + body, trivial commit, what-without-why, past tense, mixed unrelated changes), and a strict skip clause that treats casual `git log` drift as drift to correct rather than convention to match. Defers PR-creation workflow (branch hygiene, rebasing, staging) to the `github-pull-request` skill
- `claude/skills/github-pull-request/SKILL.md`: rebuild around detection and project policy. Step 1 detects the default branch (instead of hardcoding `main`) and queries `gh repo view` for fork status and merge strategy. Step 5 renamed to "Reconcile with the integration branch" — rebase remains the default, but carve-outs cover squash-only repos, no-rebase project policies, and protected branches that forbid force-push. Step 4 defers to `commit-messages.md` for format details (eliminates duplication and drift risk). Step 7 honors `.github/PULL_REQUEST_TEMPLATE.md` if present, and documents `--draft` and `--head <user>:<branch>` for fork PRs. New step 8 watches the initial CI run via `gh pr checks --watch` so red checks block the "PR ready" claim. Common Mistakes table extended with the new failure modes; new Related section cross-references `commit-messages.md`, `documentation-driven-development.md`, and `superpowers:verification-before-completion`
- `claude/rules/README.md`: index of the personal ruleset — table with one row per rule (covers, when it fires, related), intro explaining the auto-loading mechanism and the `paths:` frontmatter, maintenance notes, and links to sibling directories (`skills/`, `templates/`, `CLAUDE.md`); maintenance section now points at `claude/templates/rule.md` as the scaffold for new rules
- `claude/settings.json`: enable the `modern-web-guidance@googlechrome` plugin and register the `GoogleChrome/modern-web-guidance` marketplace with `autoUpdate: true` so the Chrome-team-maintained skills (Chrome Extensions, modern browser APIs, performance guidance) load automatically and stay current without manual pulls. Also flips `autoUpdate: true` on the existing Vizzuality `claude-code-standards` marketplace for the same reason. Reformatting noise (multi-line `deny` array, key reorder) comes from oxfmt
- `claude/rules/secrets-handling.md`: reasoning-level secrets behavior to complement the tool-level `.env*` deny rules in `settings.json`. Covers discussing env vars and credentials by name without echoing values (with non-exposing verification commands like `printenv API_KEY | head -c 4`), recognizing secret-shaped strings outside `.env*` (API key prefixes, JWTs, private-key headers, connection-string credentials, high-entropy tokens), and recommending rotation when secrets are committed since removing from `HEAD` doesn't fix the leak. Carve-outs for example/fixture values, user-shown malformed values for debugging, and public credentials (OAuth client IDs, Stripe publishable keys). README updated with a row for the new rule

### Removed

- `pnpm-workspace.yaml`: drop the `packages: [.]` entry — pnpm docs state that when `packages` is omitted only the root package is included (and the root is always included), so the entry restated the default; the file stays as the canonical home for pnpm settings (`savePrefix: ""`)
- `claude/settings.json`: disable `vercel@claude-plugins-official` plugin
- `claude/skills/fix-vulnerabilities/`: superseded by the equivalent skill shipped via the Vizzuality `vizz-core` plugin — no need to maintain a local copy
- `claude/skills/grill-me/SKILL.md`: replaced by a symlink into `.agents/skills/grill-me`
- `claude/rules/context7.md`: superseded by `claude/rules/knowledge-freshness.md`, which covers Context7 alongside other verification sources
- `~/.oh-my-zsh`: uninstalled the framework — `zsh/.zshrc` uses zinit as the plugin manager and never sourced `oh-my-zsh.sh`, so the install was unused weight. Zinit still pulls the single `OMZP::git` snippet directly from oh-my-zsh's repo without needing a local install

### Fixed

- `claude/settings.json`: drop the dead `Write(.env*)` deny rule that Claude Code warned about at startup — permission checks for file-editing tools only match `Edit(path)` rules (which cover Write, NotebookEdit, etc.), so `Write(.env*)` never matched anything. The existing `Edit(.env*)` deny already provides the intended protection. `claude/rules/secrets-handling.md` updated to reference only the effective rules

## [2.3.0] - 2026-05-06

### Changed

- `zsh/.zshrc`: replace hardcoded user path with `$HOME` in `PNPM_HOME` for machine-agnostic portability
- `git/.gitignore_global`: ignore `CLAUDE.md`, `AGENTS.md`, `skills-lock.json`, `.claude/`, `.agents/`, `.mcp.json`, `.playwright-mcp/`, and Copilot instruction paths; widen `.claude/*.local.json` to the whole `.claude/` directory
- `claude/settings.json`: remove pinned `model` so the global default applies
- `git/.gitconfig`: move `[gpg "ssh"]` and `[commit] gpgsign` to `.gitconfig.local` so machine-specific paths and 1Password's signer program stay out of the tracked config
- `git/.gitconfig.local.example`: document SSH signing block (1Password program, `allowedSignersFile`, `gpgsign`) and switch `signingkey` to a `~`-relative path
- `.editorconfig`: remove `[*.md]` block (no markdown file followed it; aspirational rule that would conflict with formatter behavior)
- `README.md`: document per-repo bootstrap (`corepack enable`, `pnpm install`, `git config blame.ignoreRevsFile`)

### Added

- `claude/rules/dependency-management.md`: rule requiring up-to-date docs (Context7) and official codemods/migration guides before bumping or migrating dependencies
- `claude/settings.json`: enable `vizz-core@vizzuality` plugin and register the `vizzuality` marketplace (`Vizzuality/claude-code-standards`)
- `claude/settings.json`: enable `vercel@claude-plugins-official` plugin
- `claude/settings.json`: allow `Read(.env.test)` and `Read(.env.test.containers)` permissions for test environments
- `claude/settings.json`: set `theme` to `dark-ansi`
- `claude/skills/github-pull-request`: skill for clean PR workflow — branch hygiene, selective staging, rebasing, conventional commits, and `gh` CLI
- `claude/skills/grill-me`: skill to stress-test plans and designs through relentless interviewing
- `zsh/.zshrc`: add pnpm to `PATH` via `PNPM_HOME`
- `zsh/aliases.zsh`: add `..`, `...`, `....` directory navigation aliases
- `pnpm-workspace.yaml`, `package.json`, `.node-version`: pnpm 11 (Corepack) + Node 24 LTS pinned for repo-local tooling; `savePrefix: ""` for exact pinning
- `.pre-commit-config.yaml`: prek-managed hooks — oxfmt (`v0.48.0`), oxlint (`v1.63.0`), pre-commit-hooks (`v6.0.0`: `trailing-whitespace --markdown-linebreak-ext=md`, `end-of-file-fixer`, `check-merge-conflict`); excludes `claude/skills/devstack-sync/` and `pnpm-lock.yaml`
- `oxfmt.json`, `.oxlintrc.json`: oxfmt config (`proseWrap: preserve`, `printWidth: 80`); oxlint defaults
- `@j178/prek` as the only npm dev dependency; `prepare: prek install` script auto-wires the git hook on `pnpm install`
- `.git-blame-ignore-revs`: tracks the bulk-format commit so `git blame` skips it (requires `git config blame.ignoreRevsFile` per clone)

### Removed

- `claude/settings.json`: disable `figma@claude-plugins-official` plugin
- `claude/settings.json`: remove `sandbox` configuration block

## [2.2.0] - 2026-04-20

### Added

- `.gitignore`: exclude `claude/skills/devstack-sync/` (managed by DevStack, not version-controlled)
- `claude/settings.json`: deny rules for `.env*` files (Read, Edit, Write) to prevent accidental secret exposure
- `claude/settings.json`: `$schema` property pointing to the official JSON Schema for editor validation and autocompletion
- `git/.gitconfig.local.example` template copied to `~/.gitconfig.local` by `install.sh` on first run
- `.editorconfig` documented in `docs/structure.md` (single-file root config convention)

### Changed

- `claude/settings.json`: set default `model` to `claude-opus-4-6` and raised `effortLevel` from `medium` to `high`
- `install.sh` creates `~/.gitconfig.local` from the template instead of echoing commands
- `install.sh` installs Claude Code via the native installer (`curl … | bash`) instead of `npm install -g @anthropic-ai/claude-code`, avoiding Node.js/npm-related install issues
- `zsh/.zshrc` puts `~/.local/bin` on `PATH` via an explicit `export` instead of sourcing the `~/.local/bin/env` shim left behind by `uv` (no longer used)

### Removed

- `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` env flag from `claude/settings.json` so the native installer's auto-updates are not blocked

### Fixed

- Starship `git_status.stashed` parse warning (escaped `$` as `\$` in a TOML literal string)

## [2.1.0] - 2026-04-19

### Added

- `atuin/config.toml` with compact style, host filter, directory-scoped up-arrow, workspace support, daemon, and stats
- `atuin`, `jq`, `yq` formulas in Brewfile
- Claude Code npm install to `install.sh` (auto-updates, replaces Homebrew cask)
- Git config: `push.default = current`, `fetch.pruneTags`, `diff.colorMoved`, `delta.dark`, `column.ui`, `help.autoCorrect = prompt`
- Git aliases: `aliases` (list all), `undo` (soft reset HEAD~1), `oops` (amend without editing)
- `eval "$(atuin init zsh)"` in `.zshrc`
- `FZF_DEFAULT_OPTS`, `FZF_DEFAULT_COMMAND`, `FZF_CTRL_T_COMMAND` for consistent fzf UX and `fd` as default source
- `font-monaspice-nerd-font` cask in Brewfile (Monaspace patched with Nerd Font glyphs)
- `ll`, `lt`, `lta` eza aliases for long-listing (with git status and group column) and tree views

### Changed

- Split git log aliases: `lg` (current branch) and `lga` (all branches). Added `gl` and `gla` shell aliases.
- Deferred OMZ git plugin loading via `zinit wait lucid` for faster shell startup
- `cat` alias now uses `bat --paging=never` to match `cat`'s non-paging behavior
- Ghostty `font-family` from `Monaspace Neon` to `MonaspiceNe Nerd Font` for icon support
- `ls` alias to `eza --icons --group-directories-first`
- Rewrote `starship.toml`: explicit two-line prompt format with only the modules used (directory, git, nodejs, docker, duration, jobs, character)
- Guarded tool init lines in `.zshrc` (`fnm`, `fzf`, `zoxide`, `atuin`, `starship`) with `command -v` checks so missing binaries don't error on shell startup
- Reordered `yq` in Brewfile to keep tools alphabetic
- Rewrote `README.md` with current stack, install steps, and git identity setup

### Removed

- Brewfile cask `claude-code` (replaced by npm install for auto-updates)
- Bun configuration from `.zshrc` and `starship.toml` (unused)
- `git log` shell wrapper in `.zshrc` (was silently rewriting flags; use `gl`/`gla` instead)
- Ineffective `log` alias from `.gitconfig` (git refuses aliases that shadow built-ins)

## [2.0.0] - 2026-04-18

### Added

- `.zshenv` setting `ZDOTDIR` to `~/.config/zsh`
- `.zprofile` for Homebrew shell environment setup
- `aliases.zsh` with personal aliases, zoxide shortcuts, and modern CLI replacements
- `git/.gitconfig` with GPG signing, delta pager, custom aliases, rebase workflow, rerere, histogram diffs
- `git/.gitconfig.local` include pattern for personal identity (not tracked)
- `git/.gitignore_global` for system-wide git ignores
- `ghostty/config` with Catppuccin theme, Monaspace font, window padding, and clipboard settings
- `starship/starship.toml` prompt configuration (bracket preset)
- `install.sh` bootstrap script with symlink management and backup
- `.gitignore` for the repo itself
- Brewfile formulas: `bat`, `eza`, `fd`, `fzf`, `git-delta`, `ripgrep`, `starship`, `zoxide`
- Brewfile casks: `brave-browser`, `claude`, `dbeaver-community`, `ghostty`, `signal`
- Brewfile fonts: `font-intel-one-mono`, `font-monaspace`
- `CLAUDE.md` with project structure conventions and changelog instructions
- `claude/` directory with Claude Code configuration merged from `agnlez/claude-setup`
- `claude/CLAUDE.md` global Claude instructions (symlinked to `~/.claude/CLAUDE.md`)
- `claude/rules/` with `context7.md`, `documentation-driven-development.md`, `esm-exports.md`
- `claude/skills/fix-vulnerabilities/` vulnerability audit and fix skill
- `claude/hooks/optimize-images/` pre-commit image optimization hook
- `claude/settings.json` with sandbox, plugins, hooks, and `acceptEdits` default mode
- `gpg.ssh.program` pointing to 1Password's `op-ssh-sign` for commit signing inside sandbox
- 1Password SSH agent socket to sandbox `allowUnixSockets` for git SSH access inside sandbox
- Auto-allow permissions for safe tools: `Read`, `Edit`, `Write`, `Glob`, `Grep`, `WebFetch`, `WebSearch`
- Auto-allow permissions for git operations: `add`, `commit`, `fetch`, `pull`, `push`, `branch`, `branch -d`, `checkout`, `merge`, `stash`, `tag`, `config`, `log`, `diff`, `show`, `rebase`, `cherry-pick`, `revert`
- Auto-allow permissions for CLI tools: `pnpm`, `npm`, `npx`, `node`, `curl`, `gh`, `jq`, `bat`, `lsof`
- Auto-allow permissions for MCP servers: Context7, Figma, Playwright, Next.js devtools, Atlassian
- Ask-before-run rules for destructive git operations: `push --force`, `push --delete`, `reset --hard`, `clean -f`, `branch -D`, `checkout --`
- Ask-before-run rules for destructive GitHub CLI operations: `pr close`, `pr merge`, `issue close`, `issue delete`, `repo delete`
- Ask-before-run rules for Atlassian write operations: create/edit/transition issues, worklogs, comments, Confluence pages

### Changed

- Renamed `oh-my-zsh/` folder to `zsh/`
- Replaced old oh-my-zsh `.zshrc` with current zinit-based configuration
- Replaced `warp` cask with `ghostty`
- Renamed `docker` cask to `docker-desktop`
- Rewrote `README.md` with install instructions and project overview

### Removed

- Legacy oh-my-zsh configuration (NVM, steeef theme)
- Brewfile casks: `1password-cli`, `notion-calendar`, `postman`, `proton-mail-bridge`, `protonvpn`, `warp`, `zoom`
- Legacy scripts: `power-management.sh`, `update.sh`
- Stale git branches: `develop`, `delete-me`
- Deprecated Homebrew taps: `homebrew/bundle`, `homebrew/services`
- Redundant `context7-mcp` skill (covered by `context7.md` rule)
- Duplicate "Docs Fetching" section from global `claude/CLAUDE.md`
- Duplicate optimize-images hook entry from settings
- `effortLevel` and `skipDangerousModePermissionPrompt` from settings (unnecessary defaults)
- `autoAllowBashIfSandboxed` from sandbox config (replaced by explicit per-command permissions)
- Vizzhub MCP from permissions (unused)

## [1.0.0] - 2019-02-01

### Added

- Changelog file 🎉
- More logs during the process informing the user what is going on 💬

### Removed

- `brew prune` command. Deprecated in [Homebrew 1.9](https://brew.sh/2019/01/09/homebrew-1.9.0/). Now it is included in `brew cleanup`
  [(https://github.com/Homebrew/brew/pull/5467)](https://github.com/Homebrew/brew/pull/5467).
