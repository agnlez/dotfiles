# Agent output formats

When you run a dev tool yourself to check your work, use its compact output, because the default is decorated for human terminals and costs tokens without adding signal:

| Tool       | Flag              |
| ---------- | ----------------- |
| oxlint     | `--format agent`  |
| tsc        | `--pretty false`  |
| pytest     | `-q --tb=short`   |
| Playwright | `--reporter=line` |

Vitest switches to its agent reporter by itself. For other tools, prefer compact text over JSON, which is only worth its size when you post-process it. If an older version rejects a flag, use the default format.

Run project scripts, hooks and CI commands as they are defined, and don't add these flags to project config: people read that output.
