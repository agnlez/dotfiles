---
name: github-pull-request
description: Use when creating a Pull Request on GitHub — handles branch hygiene, selective staging, reconciling with the integration branch, and PR creation via gh CLI. Triggers on "create a PR", "open a PR", "submit for review", or any request to prepare changes for merge.
---

# GitHub Pull Request

The result is an open PR from a correctly named branch that is reconciled with the integration branch, contains only relevant changes, and has its CI result reported.

Shell variables don't survive between Bash calls, so the commands below use placeholders: substitute the real values.

## 1. Gather state

```bash
gh repo view --json isFork,defaultBranchRef,mergeCommitAllowed,squashMergeAllowed,rebaseMergeAllowed
git status
git diff HEAD
git fetch origin <base>
git log origin/<base>..HEAD --oneline
```

`<base>` is `defaultBranchRef.name`, unless the project or the user names another integration branch. Check `CONTRIBUTING.md` for its merge policy and look for a PR template (`.github/`, `docs/` or the root, in either case).

## 2. Branch

- **On the default branch**: create a branch first, named per the `branch-names` rule.
- **On another branch**: check its name against that rule. Rename it freely while it's local. If it's already pushed, ask first.
- **Only some commits belong in the PR**: branch from `origin/<base>` and cherry-pick them.

## 3. Stage and commit

Read the diff and decide what belongs. Don't ask about each file, only about ones that are still ambiguous after reading them. Stage by explicit path, because `git add .` and `git add -A` pick up unrelated files.

Leave out unrelated changes, scratch files, `.env*` and credentials. Include lockfiles and generated files only when this change caused them.

Commit per the `commit-messages` rule. Leave commits that are already well formed as they are.

## 4. Reconcile with the base

Rebase onto `origin/<base>` by default, with these exceptions:

- The project forbids rebasing or requires merge commits: merge `origin/<base>` instead.
- The repo only allows squash merges: skip it unless there are conflicts, since the history is flattened anyway.
- Force-pushes to PR branches are blocked: don't rebase commits that are already pushed.

Resolve simple conflicts yourself. If a resolution means choosing between two behaviors, show the user.

## 5. Push

`git push -u origin <branch>`, or `git push --force-with-lease` when a rebase rewrote pushed commits. Plain `--force` can overwrite someone else's push. For a fork, push to the fork's remote.

## 6. Create the PR

```bash
gh pr create --base <base> --assignee @me \
  --title "<type>(<scope>): <description>" \
  --body "$(cat <<'BODY'
## Summary
<1-3 bullets: what changed and why>

## Test plan
<Steps a reviewer can follow>
BODY
)"
```

- **Body**: if the project has a PR template, keep its headings and fill them in instead.
- **Assignee**: always the author, unless the user says otherwise.
- **Draft**: add `--draft` when the work isn't ready for review.
- **Fork**: add `--head <user>:<branch>`.
- **`frontend` label**: add `--label frontend` only when the diff is frontend work (UI components, client-side code, styles, markup, client routing or state, frontend tooling). When in doubt, leave it off. Create the label in the base repo first if it's missing. If you lack permission, open the PR without it and tell the user.

  ```bash
  gh label list --search frontend --json name --jq '.[].name' | grep -qx frontend \
    || gh label create frontend --color 1D76DB --description "Frontend work"
  ```

## 7. Watch CI in the background

Return the PR URL right away, then run this with the Bash tool's `run_in_background`. You're notified when it exits:

```bash
# Until checks register, `gh pr checks` fails with "no checks reported".
for _ in $(seq 24); do
  gh pr checks <pr-url> 2>&1 | grep -q "no checks reported" || break
  sleep 5
done
gh pr checks <pr-url> --watch
```

- **All green**: tell the user.
- **A check failed**: read the log (`gh run view <run-id> --log-failed`), report the failure and fix it. The task isn't done while its CI is red.
- **Still "no checks reported"**: the repo runs no CI for this PR. Say so.
