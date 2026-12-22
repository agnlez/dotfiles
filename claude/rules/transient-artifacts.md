# Transient artifacts

Files that support your own work don't go in the project tree, where they can be staged and shipped by accident. That covers plans, notes, screenshots, traces, browser snapshots, logs, dumps and subagent output.

Write them to the session scratch directory, or to one made with `mktemp -d` if there isn't one. Give tools that write files (Playwright, Figma downloads) an absolute path there, and tell the user the path when they may want to look. A skill or plugin that says to save plans or specs in the repo isn't a project convention: point it at the scratch directory too.

A file belongs in the repo when it's the deliverable, when the user asks for it there, or when the project tracks that kind of file (ADRs, docs, fixtures, snapshots, an existing `docs/plans/`).

Before you commit or report completion, check `git status` for files you didn't mean to leave. Move or delete them rather than adding them to `.gitignore`, which only hides them.
