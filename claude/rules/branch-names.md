# Branch names

**Before the first commit on a branch, check that its name follows the
project's convention, and rename it if it doesn't.** Workspace and worktree
tools create branches before the work is known. They give them placeholder
or generated names (a username prefix, a random word, a slug flattened and
cut short), and those names reach the remote with the first push. Renaming
costs nothing until then.

## The convention

1. **The project's documented convention wins.** Look for it in
   `AGENTS.md`, `CLAUDE.md`, `.claude/rules/`, `CONTRIBUTING.md`, or a
   branch-name check in hooks or CI.
2. **Otherwise use `<type>/<short-description>`.** Take the type from the
   dominant commit type in [`commit-messages.md`](commit-messages.md), with
   `feat` spelled `feature/`: `feature/`, `fix/`, `chore/`, `docs/`,
   `test/`, `refactor/`, `style/`, `perf/`.
3. **Include the ticket key when the convention asks for it** and the work
   has a ticket (`fix/PROJ-123-null-response`). If you don't know the
   ticket, ask before naming the branch. Don't invent one, and don't drop
   the slot without asking.

Write the description in kebab-case, about 2–5 words, based on the actual
task. Leave out usernames, tool names and filler (`changes`, `update`,
`wip`).

## When to check

- **Before the first commit** on a branch you didn't name yourself.
- **At the start of a task** when the current branch name is obviously
  generated: it carries a username or tool prefix (`jdoe/…`, `claude/…`),
  is a placeholder (`workspace-3`, `quiet-otter`), or is a slug cut off
  mid-phrase (`chore-skip-ci-for`).

## Renaming safely

Rename without asking only when the branch exists only on this machine:

```sh
git rev-parse --abbrev-ref '@{u}'                # must fail: no upstream
git ls-remote --heads origin "$(git branch --show-current)"   # must print nothing
git branch -m <type>/<short-description>
```

Then say so in one line ("Renamed `jdoe/workspace-3` to
`chore/skip-ci-for-agent-config`").

- **Already pushed, or a PR is open:** ask first. A rename there means
  pushing a new ref, retargeting or recreating the PR, and deleting the old
  remote branch.
- **Inside a worktree:** rename the branch only. Leave the worktree
  directory where it is. The tool that created it tracks that path.
- **Never rename** the default branch or long-lived branches (`main`,
  `master`, `develop`, `dev`, `staging`, `release/*`, `hotfix/*`).

## Examples

### ✅ Generated name fixed before the first commit

```sh
# The workspace tool created jdoe/workspace-3; the task skips CI for agent config; no ticket
git branch -m chore/skip-ci-for-agent-config
```

### ❌ Committing on the generated name

```sh
git commit -m "chore(ci): skip knip for agent config"   # on jdoe/chore-skip-ci-for
git push -u origin HEAD
```

The username prefix and the cut-off slug are now on the remote, and fixing
them means renaming the remote branch and any PR.

## When this rule does not apply

- The **user chose the branch name** explicitly. Keep it, even if it
  breaks the convention, and mention the mismatch once.
- The **project documents a different convention**. Follow the project
  (step 1 above).
- **Detached HEAD or a rebase in progress.** Don't create or rename
  branches mid-operation.
- **Read-only tasks.** Questions, reviews and exploration that won't
  commit anything.

## Related

- [`commit-messages.md`](commit-messages.md) — the commit types the branch
  prefix mirrors.
- `github-pull-request` skill — checks the name again at PR time. This
  rule moves the check to the first commit, before the name is pushed.
