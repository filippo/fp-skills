# Task: <short title>

Source: <plan file + task number | GitHub issue #N>

## Goal
<One or two sentences: what must be true when this is done.>

## Context
- Relevant files: <paths>
- Key types/functions: <names>
- Domain terms / decisions to respect: <from CONTEXT.md, docs/adr/, PRD>

## Scope
- MAY modify/create: <paths or globs>
- MUST NOT touch: <paths; default: CI config, lockfiles, migrations, unrelated modules>

## Acceptance criteria
- [ ] <checkable criterion>
- [ ] <checkable criterion>
- [ ] All tests pass: `<test command>`

## Rules
- Work test-first: write a failing test, make it pass, refactor. Use the `tdd` skill if available.
- Stay strictly inside the scope above. Do not add dependencies.
- If the spec is ambiguous, do NOT guess: write your questions to `.vibe-runs/questions.md` and stop.
- Do not commit, push, or change git config.
- When finished, write a 5-line summary to `.vibe-runs/report.md`: what you changed, the tests added, and anything left undone.
