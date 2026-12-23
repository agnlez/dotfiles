# Secrets handling

**Treat anything that looks like a secret as one, wherever it lives.
Reason about secrets by name and purpose, never by value.** Permission
rules in `settings.json` block direct reads of `.env*` and key files;
this rule covers the behavior no permission can enforce. A value that
reaches the chat or a command line also ends up in transcripts, shell
history and process lists, where nobody can take it back.

## Rules

- **Never ask the user to paste a secret value.**
- **Never repeat a value** that appears in chat, a file, or tool output,
  and never save one to memory.
- **Never put a value in a command** — no `KEY=value cmd` prefixes, no
  `--password value` flags, no credential-bearing URLs as arguments.
- **Never read `.env*` indirectly** (recursive search, scripts, env
  dumps) to get around the tool-level deny.
- **Verify by presence or length only** — `printenv KEY | wc -c`.
- **A hardcoded secret in a file is a security issue**, not a
  configuration choice: recommend moving it to an env var, and rotation
  if it reached git or the chat.

## When this rule does not apply

- Values **clearly marked as fake or test fixtures**
  (`API_KEY=test-fake-key`).
- **Public credentials** — publishable keys, OAuth client IDs, public
  keys. The rule covers their private counterparts.
