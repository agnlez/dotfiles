# Dotfiles

## Changelog

When making changes to any configuration file, update `CHANGELOG.md` following the [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) format. Add entries under an `## [Unreleased]` section at the top, using the appropriate subsection (`Added`, `Changed`, `Removed`, `Fixed`).

## Checks

Run `pnpm exec prek run --all-files` before committing. It covers formatting, linting and hardcoded home paths, as CI does. CI also runs shellcheck on `install.sh`, `claude/statusline.sh` and `bin/docker`, and PSScriptAnalyzer on the PowerShell scripts.
