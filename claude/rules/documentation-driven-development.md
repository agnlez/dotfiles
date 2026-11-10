# Documentation-driven development

Treat documentation as part of every change, not a separate phase. Read what's already there before changing code, and reconcile it before claiming the task done.

## Before changing code

Before starting any non-trivial change, look for documentation about the area you're about to touch:

- The README in the affected directory.
- `rg` in `docs/` and `docs/adr/` for the area's terms (feature name, module, key identifiers) — read the hits, not the whole tree.

Look for conventions, constraints, and prior decisions that would shape the change.

## Before reporting completion

Before claiming a task done, before committing, before opening a PR, run two checks.

### Check 1 — Existing docs

`rg` for the changed identifiers (function names, feature terms, configuration keys) in `docs/`, `README*`, and ADRs. For each hit:

- Update the doc if the documented behavior is now different.
- Extend the doc if the change adds capability that consumers should know about.
- Remove the doc text if the documented behavior no longer exists.

### Check 2 — Missing docs

Ask whether the change introduces something a future reader can't infer from code + tests alone:

- **New concept, term, component, or convention** → extend an existing README/doc, or create one if no fit.
- **Architectural choice with multiple plausible alternatives where the reasoning isn't obvious from the code** → create an ADR (see below).
- **Default that future contributors should follow** → record where contributors will look (CLAUDE.md, README, CONTRIBUTING).

### Reporting

- **Docs changed** → list the files in the end-of-task summary.
- **Checks ran and found nothing to update** → say so in one line.
- **Checks skipped** (see below) → say nothing.

## Architectural Decision Records (ADRs)

An ADR captures a decision and its reasoning so future readers don't have to reverse-engineer the "why" from the diff. Create one when:

- The change makes an architectural choice with multiple plausible alternatives.
- The reasoning would not be obvious to a future reader from the code alone.
- The decision constrains or shapes future work in the area.
- The change deviates from a previous pattern intentionally.

### Where ADRs live

`docs/adr/NNNN-kebab-case-title.md` where `NNNN` is a sequential 4-digit number. Find the next number with `ls docs/adr/`. If `docs/adr/` doesn't exist, propose adopting ADRs to the user before creating anything; until they agree, record the decision where the project already documents such things (README, PR description).

### Template

The ADR template lives at `~/.claude/templates/adr.md` — read it before drafting. It captures Status/Date metadata, Context, Decision, Alternatives Considered, and Consequences. Keep ADRs short — one screen is the goal. If the decision doesn't fit, it's probably too large and should be split.

## When to skip the completion-time checks

Skip both checks when the diff changes no public API, configuration, or user-visible behavior and introduces no new concept or convention (formatting, internal refactor, dependency bump with no API impact, comment cleanup).

If that's uncertain, run the checks.

## Guidelines

- Write documentation for humans — clear, concise, with examples where helpful.
- Keep documentation close to the code it describes (a README in the relevant directory beats a central doc).
- Stale docs are worse than no docs. If a change invalidates existing documentation, update or remove it.
- Don't over-document the self-evident. New docs are warranted only when the change introduces something a reader can't infer from code + tests.
