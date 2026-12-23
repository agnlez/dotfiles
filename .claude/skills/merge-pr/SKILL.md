---
name: merge-pr
description: Merge a pull request in this dotfiles repo by rebasing and fast-forwarding main locally. Use whenever the user asks to merge or land a PR here.
---

# Merge a pull request

The repo only allows rebase merges, and GitHub drops the commit signatures when it does one, so merge locally:

1. `git fetch origin`, then rebase the branch onto `origin/main`. If that rewrote commits, push it with `--force-with-lease`.
2. Wait for CI to pass on the branch's latest commit with `gh pr checks <branch> --watch`. Right after a push, it can still show the previous commit's checks.
3. Update `main`, run `git merge --ff-only <branch>` and push. If `main` moved in the meantime, start again.
4. Check that GitHub marked the PR as merged, then delete the local branch.
