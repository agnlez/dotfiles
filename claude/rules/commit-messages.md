# Commit messages

Use Conventional Commits: `<type>(<scope>): <description>`.

- **Type**: `feat`, `fix`, `chore` (deps, config, CI, tooling), `docs` (READMEs, comments, ADRs, rules), `test`, `refactor`, `style` or `perf`. If a change spans several, use the dominant one.
- **Scope**: optional, the area touched (`auth`, `api`, `deps`).
- **Description**: imperative, lowercase, no trailing period. Keep the whole subject within 72 characters.
- **Breaking changes**: `!` after the type or scope, or a `BREAKING CHANGE:` footer.
- **Body**: explain why, wrapped at 72 columns: what broke, what triggered the change, which constraint or rejected alternative shaped it. Leave it out only when the subject says everything, such as a typo or a version bump.

Put unrelated changes in separate commits.

Follow a different format only when the user asks or the project documents or enforces one (`CONTRIBUTING.md`, a commit hook, release tooling). Commits in `git log` that don't match aren't a convention: they're the drift this rule corrects.
