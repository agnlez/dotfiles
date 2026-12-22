---
# Optional. Add only when the rule applies to specific file types. Without
# `paths:`, the rule loads in every Claude Code session, in every project.
# paths:
#   - "**/*.{js,jsx,ts,tsx,mjs,mts}"
---

# <Rule title: sentence case, matches the filename>

<The rule in one plain sentence, with the reason. The reason tells Claude where the rule stops applying, so it replaces most lists of exceptions.>

- <Only what Claude can't infer: your preference, a constraint, an exact command.>
- <Exceptions that the reason doesn't already make obvious.>

<!--
Before adding a rule, check that it isn't:
- something Claude already does without being told
- something a linter, hook or permission rule can enforce
- a procedure for one kind of task, which belongs in a skill

Write it at normal volume: no ALL CAPS, "never" only for real constraints.
Add an example only to pin an exact format. Aim for under 25 lines.
-->
