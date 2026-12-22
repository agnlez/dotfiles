# Code comments

Match the comment density of the surrounding code, and comment only what the code can't say: a constraint, a trade-off, a workaround for an external limitation, or an invariant ("order matters here because X"). State the constraint itself, not how it was found.

```ts
// Safari < 18 fires `resize` before layout settles; rAF defers past it.
requestAnimationFrame(measure);
```

- Explain why a change was made in the commit body or PR, not in a comment: it's noise once the change merges. Reasoning that shapes future work goes in an ADR or doc.
- Give lint and type suppressions (`eslint-disable`, `@ts-expect-error`) their reason inline.
- Delete dead code instead of commenting it out.
- Don't reference trackers, collaboration tools or ticket IDs (Jira, Figma, Slack, `PROJ-123`) unless the user or the project's convention asks for it. They leak internal context into code that may be public, and they're useless to readers without access. Naming the browser, library or API that causes a constraint is fine.
- Write doc comments where the project requires them for public APIs.
