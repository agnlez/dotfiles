---
name: js-project-setup
description: Use when starting a greenfield JS/TS project — scaffolding a new app, package or repo with no existing package.json, or an explicit request to start from scratch. Provides the default toolchain (pnpm, Node LTS via fnm, oxlint, oxfmt, prek, Vitest) and how to pin and configure each. Not for existing projects.
---

# JS/TS project setup

When starting a greenfield JS/TS project — no existing `package.json`, or an explicit request to start from scratch — use the following defaults unless the user specifies otherwise. In existing projects, follow what the project already uses; don't migrate established choices to match these defaults.

If a higher-priority instruction (managed CLAUDE.md, project conventions, explicit user request) overrides any pick here, follow the override and flag the substitution to the user.

## Package manager and Node

- **Package manager**: pnpm as a standalone binary (installed with Homebrew on macOS, winget on Windows). Do **not** use Corepack — Node.js stopped bundling it from v25 onward (Node 24 is the last line that ships it), and under Corepack pnpm v12 (the Rust rewrite) goes through a Node-run launcher that fetches the native binary on first use, adding startup overhead. pnpm itself still supports Corepack; the reason to avoid it is Node's removal, not pnpm's. In Dockerfiles, install the pinned version with `npm i -g "pnpm@$(node -p "require('./package.json').devEngines.packageManager.version")"` instead of `corepack enable pnpm` (for a top-level `packageManager` pin: `npm i -g "$(node -p "require('./package.json').packageManager")"`). Pin the version per project via `devEngines.packageManager` in `package.json`:

  ```json
  "devEngines": {
    "packageManager": { "name": "pnpm", "version": "12.5.1", "onFail": "download" }
  }
  ```

  Set `version` from `pnpm -v` at scaffold time. The standalone binary detects the pin and auto-switches to (downloading if needed) that exact version for every clone. Commit `pnpm-lock.yaml`. In existing projects that still pin via the top-level `"packageManager"` field, the standalone binary honors it too — no urgent migration needed.

- **Node version**: latest LTS, pinned in `.node-version` (portable across fnm, volta, asdf — preferred over `.nvmrc`).
- **Version manager**: fnm — install/switch with `fnm install --lts` and `fnm use`. With `--use-on-cd` set, `.node-version` is honored automatically on directory entry.
- **`pnpm-workspace.yaml` for every project** (including single-package repos): canonical home for pnpm settings. Set `savePrefix: ""` so `pnpm add` writes exact versions to `package.json`. Exact pinning across the board — no caret or tilde ranges.
- **`"type": "module"` in `package.json`**: ESM by default. Avoids the "why is this `.js` running as CommonJS?" surprise.

## Lint, format, git hooks

- **`.editorconfig`** at the repo root: 2-space indent, LF line endings, UTF-8, trim trailing whitespace, final newline. Foundational — every other tool defers to this.
- **Linter**: oxlint with default rules (`.oxlintrc.json` starts as just the `$schema` reference — only customize when a real need emerges).
- **Framework-specific lint plugins**: when scaffolding a Next.js (or other framework) project, add the relevant native plugins to `.oxlintrc.json`'s `plugins` array. A Next.js app, for example, typically uses `"plugins": ["nextjs", "typescript", "unicorn"]`. Two cautions: (1) the `plugins` array **overwrites** oxlint's defaults (`unicorn`, `oxc`, `typescript`), so re-add what you want to keep; (2) verify current plugin names, the available plugin list, and config syntax against oxlint docs before applying (see `knowledge-freshness.md`) — oxlint is under active development and the config shape changes between releases. ESLint-ecosystem plugins go in `jsPlugins` (alpha, not subject to semver).
- **Formatter**: oxfmt with `proseWrap: "preserve"` and `printWidth: 80` (`oxfmt.json`).
- **Git hooks**: prek (`@j178/prek`), wired via `"prepare": "prek install"` in `package.json` so `pnpm install` auto-installs hooks for every clone.
- **`.pre-commit-config.yaml` baseline**: oxfmt (with `types_or: [javascript, jsx, ts, tsx, markdown, json, yaml, toml, css]` so it fires on the right files), oxlint, plus `trailing-whitespace`, `end-of-file-fixer`, and `check-merge-conflict` from `pre-commit-hooks`. Set `exclude: ^(pnpm-lock\.yaml)$` so formatters leave the lockfile alone.

## Tests

- **Vitest** as the default runner.
- Colocate `*.test.ts` next to the code they cover. Add a `vitest.config.ts` only when defaults aren't enough (custom resolve, jsdom environment, coverage thresholds).

## When this skill does not apply

- The project already has tooling — follow the project's lockfile, scripts, and config. Don't migrate.
- The project pins Node via `.nvmrc` instead of `.node-version` — read from `.nvmrc`, don't add a duplicate `.node-version` file. Drive with fnm either way (it reads both).
- The user asks for a specific tool — the user wins.
- A higher-priority instruction overrides a pick here — follow the override and surface the change to the user.
