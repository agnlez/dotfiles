# Dotfiles

## Changelog

When making changes to any configuration file, update `CHANGELOG.md` following the [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) format. Add entries under an `## [Unreleased]` section at the top, using the appropriate subsection (`Added`, `Changed`, `Removed`, `Fixed`).

## Checks

Run `pnpm exec prek run --all-files` before committing. It covers formatting, linting and hardcoded home paths, as CI does. CI also runs shellcheck on `install.sh`, `claude/statusline.sh` and `bin/docker`.

## Merging pull requests

Don't merge with `gh pr merge` or the GitHub button: the repo only allows rebase merges, and GitHub drops the commit signatures when it does one. When asked to merge a PR, do it locally:

1. `git fetch origin`, then rebase the branch onto `origin/main`. If that rewrote commits, push it with `--force-with-lease`.
2. Wait for CI to pass on the branch's latest commit with `gh pr checks <branch> --watch`. Right after a push, it can still show the previous commit's checks.
3. Update `main`, run `git merge --ff-only <branch>` and push. If `main` moved in the meantime, start again.
4. Check that GitHub marked the PR as merged, then delete the local branch.
