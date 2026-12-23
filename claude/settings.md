# Claude Code settings

[`settings.json`](settings.json) is the source of truth, symlinked to `~/.claude/settings.json`. JSON can't hold comments, so this file records why each part is there. Update it in the same commit as any change to `settings.json`.

Where a setting has no recorded reason, this file only says what it does. If you know the reason, add it.

## Permissions

The default mode is `auto` (`permissions.defaultMode`): a classifier reviews commands that no rule decides. Rules are checked first, as deny, then ask, then allow, so an ask rule takes precedence over a broader allow rule.

That makes each group do a different job. An allow rule skips the classifier, so only commands that can't lose work or run arbitrary code are allowed. An ask rule prompts in every mode.

`disableBypassPermissionsMode` turns off `bypassPermissions`, where the classifier never runs and ask and deny rules are almost the only checks left. Claude Code then ignores `--dangerously-skip-permissions`, which Orca passes when its agent permission is "Full access", and starts in the default mode instead.

### Allow

| Group                                                                                                                                  | Why                                                                                                                                                                                  |
| -------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `Read`, `Edit`, `Write`, `Glob`, `Grep`, `WebFetch`, `WebSearch`                                                                       | Core tools, allowed so routine work doesn't prompt.                                                                                                                                  |
| `git add`, `commit`, `fetch`, `pull`, `merge`, `tag`, `log`, `diff`, `show`, `cherry-pick`, `revert`                                   | Day-to-day git that can be undone.                                                                                                                                                   |
| `jq`, `bat`, `eza`, `rg`, `yq`                                                                                                         | CLI tools for reading and querying files.                                                                                                                                            |
| `lsof`                                                                                                                                 | Lists open files and the processes holding ports.                                                                                                                                    |
| `mcp__plugin_context7_context7`, `mcp__plugin_figma_figma`, `mcp__playwright`, `mcp__next-devtools`, `mcp__plugin_atlassian_atlassian` | MCP servers allowed as a whole. Atlassian's write tools are re-gated in the ask list. `mcp__playwright` is the server from [`mcp-servers.json`](mcp-servers.json), not the plugin's. |

Left to the classifier on purpose:

- `git push`, `checkout`, `branch`, `stash`, `rebase` and `config`: they have forms that discard work, publish it, or make git run a program (`git config core.hooksPath`, `git rebase --exec`).
- `pnpm`, `npm`, `node` and `npx`: they run arbitrary code.
- `gh`: it writes to GitHub.
- `fd`: `-x` runs a command per result.
- `curl`: it reaches the network.

### Ask

| Group                                                                                                                                                               | Why                                                                                                                                                                                                                                                                                                         |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Force and delete pushes (`--force`, `-f`, `+refspec`, `--delete`), `reset --hard`, `clean`, `restore`, `stash drop/clear`, `branch -D`, `checkout --`, `checkout .` | They discard work or rewrite remote history. The push patterns match flags anywhere in the command, not only right after `git push`. `restore` also prompts for the harmless `--staged`, because a pattern can't exclude it. Each has a `git -C <dir>` twin, because a rule matches the command as written. |
| `gh pr close/merge`, `gh issue close/delete`, `gh repo delete/edit`, `gh gist create`, `gh secret`                                                                  | They're outward-facing or hard to undo.                                                                                                                                                                                                                                                                     |
| `gh api` with `-X`, `--method`, `-f`, `-F`, `--field`, `--raw-field`, `--input`                                                                                     | They turn a read into a write.                                                                                                                                                                                                                                                                              |
| `pnpm dlx/create/publish`, `npm exec/x/init/create/publish`                                                                                                         | They run remote packages or publish.                                                                                                                                                                                                                                                                        |
| `rg --pre`, `bat --pager`, `git fetch/pull --upload-pack`, `git diff/log/show --output`                                                                             | The allow rules for these commands would otherwise let them run a program or overwrite a file unseen.                                                                                                                                                                                                       |
| `bat`, `jq`, `yq`, `rg` on anything matching `.env`                                                                                                                 | The `.env*` deny only covers file commands Claude Code recognizes, so these catch shell reads it would miss.                                                                                                                                                                                                |
| `printenv`, `env`                                                                                                                                                   | They dump the environment, which often holds tokens.                                                                                                                                                                                                                                                        |
| `Read(~/.npmrc)`                                                                                                                                                    | It can hold registry tokens, but also plain npm config Claude sometimes needs to read, so it asks instead of being denied.                                                                                                                                                                                  |
| Atlassian write tools (create/edit/transition issues, comments, Confluence content, `executeWrite`, `executeDestructive`)                                           | They write to shared Jira and Confluence. Each is listed twice, for the plugin's server and for the claude.ai connector, because the tool prefix depends on which one is connected. Check the names when either updates: rules naming removed tools match nothing and fail open.                            |

### Deny

`Read(.env*)` and `Edit(.env*)` block secrets at the tool level. `Edit` rules cover every file-editing tool, `Write` included, so no `Write(...)` rule is needed. `.env.example`, `.env.test` and `.env.test.containers` are readable through `!` exceptions inside the deny list, because a separate allow rule can't override a deny. `Read` is also denied for `**/*.pem`, `**/*.key`, `~/.ssh/id_*` and `~/.aws/credentials`, which hold private keys and cloud credentials. Patterns without a prefix only match under the working directory, and auto mode reads outside it without asking, so `~/**/` rules cover other projects. Those name each `.env` variant instead of using `.env*`, because a `!` exception can't reopen a `~/` rule and those files have to stay readable. `~/.ssh/id_*` also matches the `.pub` keys. [`rules/secrets-handling.md`](rules/secrets-handling.md) covers the secrets the deny can't see.

## Plugins and marketplaces

| Plugin                                                | State    | Why                                                                                                                                                  |
| ----------------------------------------------------- | -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| `context7`, `security-guidance`, `figma`, `atlassian` | Enabled  | From the official marketplace. `context7` backs [`rules/knowledge-freshness.md`](rules/knowledge-freshness.md).                                      |
| `vizz-core`, `vizz-maps`                              | Enabled  | Vizzuality's shared standards and react-map-gl patterns, from the `vizzuality` marketplace (`autoUpdate: true`, so they stay current without pulls). |
| `playwright`                                          | Disabled | Its `npx` command can't take `--prefix`, so it fails in projects that pin pnpm through `devEngines`. The server in `mcp-servers.json` replaces it.   |

## Hooks

- **`SessionStart` → `rex __internal session-start`**: written by `rex skill setup`, it tells a session running inside Rex its session and pane IDs. It exits quietly outside Rex or when `rex` isn't installed.

## Session and UI

| Setting                      | Value                                         | Why                                                                                                                                                                                                                                                                                                                 |
| ---------------------------- | --------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `attribution`                | `commit` and `pr` empty, `sessionUrl` `false` | Keeps commits and PRs free of Claude attribution, including the claude.ai session link that Remote Control sessions add. It replaces the old `includeCoAuthoredBy`.                                                                                                                                                 |
| `modelSettings`              | Opus 5.5 → `high`                             | Sets effort per model rather than pinning a `model`. Opus 5.6 has no entry, so it runs at its default, `medium`; `/effort` saves a level here. A top-level `effortLevel` isn't used because Claude Code ignores it in user settings for Opus 5.5 and newer. Orca passes `--effort` at launch, which overrides this. |
| `skillListingBudgetFraction` | `0.03`                                        | Fits every plugin skill's description in the session listing, which the default 1% budget truncated. Costs roughly 15k tokens per session.                                                                                                                                                                          |
| `syncClaudeAiSkills`         | `false`                                       | Keeps the skills enabled on claude.ai (Word, slides, phone widgets and so on) out of terminal sessions, where their descriptions cost roughly 3k tokens each time. They still work on claude.ai.                                                                                                                    |
| `statusLine`                 | `~/.claude/statusline.sh`                     | The tracked [`statusline.sh`](statusline.sh).                                                                                                                                                                                                                                                                       |
| `tui`                        | `fullscreen`                                  | The flicker-free alternate-screen renderer with virtualized scrollback.                                                                                                                                                                                                                                             |
| `theme`                      | `dark`                                        |                                                                                                                                                                                                                                                                                                                     |

Claude Code rewrites `settings.json` when you change settings from inside it (`/config`, permission approvals). Because the file is symlinked, those writes land in this repo. Review them with `git diff` before committing, and record the reason here.
