# Task: <short title>

Source: <plan file + task number | ticket: GitHub issue #N or local ticket file>

## Goal
<One or two sentences: what must be true when this is done.>

## Context
- Relevant files: <paths>
- Key types/functions: <names>
- Domain terms / decisions to respect: <from GLOSSARY.md, docs/adr/, docs/IDD.md, the spec>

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
- If the spec is ambiguous, do NOT guess: write your questions to the questions file named at the end of this brief, and stop.
- Do not commit, push, or change git config.
- When finished, write a 5-line summary to the report file named at the end of this brief: what you changed, the tests added, and anything left undone.
