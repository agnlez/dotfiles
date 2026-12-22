# Branch names

Before the first commit on a branch you didn't name, check its name and rename it if it doesn't follow the convention. Workspace and worktree tools name branches before the work is known (a username prefix, a random word, a slug cut off mid-phrase), and the first push publishes that name.

- **Convention**: the project's documented one (`AGENTS.md`, `CLAUDE.md`, `.claude/rules/`, `CONTRIBUTING.md`, a hook or CI check). Otherwise `<type>/<short-description>`: the dominant commit type, with `feat` spelled `feature/`, then 2–5 kebab-case words about the task, such as `fix/null-response`.
- **Tickets**: when the convention includes a ticket key and you don't know it, ask. Don't invent one or drop it.
- **Local-only branch** (no upstream, and `git ls-remote --heads origin <branch>` prints nothing): rename it with `git branch -m` without asking, and say so in one line.
- **Pushed branch or open PR**: ask first, because a rename there means a new remote ref, a retargeted or recreated PR, and deleting the old branch.
- **Worktrees**: rename the branch, not the directory. The tool that created it tracks that path.
- **Leave alone**: the default branch, long-lived branches (`develop`, `staging`, `release/*`, `hotfix/*`), a detached HEAD or a rebase in progress, and any name the user chose. If a chosen name breaks the convention, mention it once.
