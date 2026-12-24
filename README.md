# fp-skills

A personal collection of AI agent skills I use day to day, with
[Claude Code](https://claude.com/claude-code) and [Mistral Vibe](https://mistral.ai/products/vibe/). Each skill is a self-contained
folder with a `SKILL.md` (YAML frontmatter + instructions) and any supporting
files it needs. They follow the open Agent Skills format, so they should also work with other
agents that read it.

## Skills

| Skill | What it does |
|---|---|
| [`fp-idd`](fp-idd/) | Records project decisions in a living *Important Decisions Document* |
| [`fp-explain-this`](fp-explain-this/) | Explains a topic, text or URL with one of 7 structured learning methods |
| [`fp-delegate-vibe`](fp-delegate-vibe/) | Hands well-specified coding tasks to Mistral Vibe, then reviews the result in Claude Code |
| [`fp-api-contract`](fp-api-contract/) | Keeps an OpenAPI spec, the server and its clients from drifting apart |
| [`fp-security-audit`](fp-security-audit/) | Audits a whole codebase for security problems and turns the fixes into tickets |

### fp-idd — Important Decisions Document

Keeps one living document per project with numbered decision entries. Each
entry records the question, **every** option considered, which one won, and
why each of the others lost. Rejected options are struck through, never
deleted, so the next person doesn't propose them again.

The skill covers two operations:

- **Opening an entry**: it makes you list at least three options (one is
  always "do nothing"), argue each one at its strongest, and answer concrete
  edge cases for each before anything is decided.
- **Closing an entry**: it bolds the chosen option, strikes the rest, rewrites
  the title as a statement of the decision, and writes a rationale that
  explains why each rejected option lost.

Files: `SKILL.md`, `IDD-TEMPLATE.md` (Obsidian-friendly template with a worked example).

Triggers: choosing between technologies, settling a recurring argument,
pinning down a term, assigning responsibilities, or closing a decision that
was left open.

### fp-explain-this — structured explanations

Replaces the generic "explain X" answer with one of seven learning methods,
each suited to a different goal:

1. **Feynman Breakdown**: explains it as if to a 12-year-old, then at expert level, then corrects the most likely misconception
2. **Prerequisite Map**: an ordered curriculum with a "good enough" benchmark for each step
3. **80/20 Extractor**: the core 20% plus a practice plan that fits your stated time budget
4. **Active Recall Tutor**: a five-question oral exam, one question at a time, graded strictly
5. **Mental Model Builder**: how practitioners think, with beginner and expert contrasted
6. **Analogy Bridge**: maps the new field onto one you already know, including where each analogy fails
7. **Retention Planner**: 10 flashcards, a spaced-repetition schedule, and an optional Anki import file

Name the method in the request (`/fp-explain-this feynman <topic>`, "quiz me
on X", "use 80/20 on Y"), or let the agent suggest the three that fit
best. Works on topic names, pasted text, files and URLs, and answers in the
user's language.

Files: `SKILL.md` (phases, method choice, shared rules) and `references/` (one spec per method, loaded only when that method is chosen).

### fp-delegate-vibe — delegate implementation to Mistral Vibe

Claude designs and reviews; [Mistral Vibe](https://mistral.ai/) writes the
code. Meant for tasks that already have a clear spec, such as one task from a
Superpowers plan or one GitHub issue.

Workflow:

1. Claude writes a concrete brief (goal, scope, acceptance criteria, test command).
2. A cheap relay subagent (Haiku) runs `vibe` headless on the brief with a turn, cost and time budget, runs the tests, checks the changes stayed in scope, and retries at most once.
3. Claude reads the full diff, runs the tests itself, then accepts, patches or discards the result.

Safeguards: the script refuses to run on `main`/`master`, the run has a
budget (default 40 turns / $1.00 / 30 minutes), nothing is pushed
automatically, and the skill stops after two failed delegations. Each run gets
its own directory, `.vibe-runs/<slug>/<timestamp>/` (prompt, Vibe's questions
and report, output, and outcome and cost), so earlier runs stay as history and
tasks never share files. `.vibe-runs/` is excluded from git.

Files:

- `SKILL.md`: when to use it and the workflow
- `references/brief-template.md`: the task brief given to Vibe
- `references/implementer-prompt.md`: the prompt for the relay subagent
- `references/integration.md`: how to wire it into Superpowers, Matt Pocock's skills, and Zed
- `scripts/run-vibe.sh`: headless Vibe wrapper

Requires: the `vibe` CLI installed and authenticated (`VIBE_BIN` and
`MISTRAL_API_KEY` can be set in the environment), and a git repository.

### fp-api-contract — keep the API contract in sync

For APIs described by an OpenAPI spec whose clients are generated from it or
written by hand, often in other repositories. When the server drifts from the
spec, the bug shows up late, in a client. The skill catches the drift first.
The spec can be hand-written files or a URL served by the server.

Three modes:

- **Change mode** (whenever an endpoint is added or changed): spec first,
  classify the change as compatible or breaking (breaking changes go through
  the project's versioning scheme), regenerate, cross-read the touched
  operations against the code, write httpyac tests derived from the schemas,
  and list the clients to update with the commands to do it.
- **Server audit**: every operation in the spec against every route in the
  server, findings grouped by severity, each with a proposed fix side (spec or
  code) for you to decide.
- **Client audit**: run in a client repo with a spec path or URL; checks
  hand-written client code against the spec, or whether a generated client
  is stale.

Conventions (versioning, error schema, success responses, auth, URLs,
pagination…) are settled once per project; for new specs the skill proposes
RFC 9457 Problem Details for errors. It writes everything to
`docs/fp-api-contract/` in the checked repo: `api-conventions.md` and dated
`api-contract-audit-*.md` / `api-contract-client-audit-*.md` reports. It never
runs copy, publish or deploy commands itself. httpyac is optional; without it
the check is cross-reading only.

Files:

- `SKILL.md`: discovery, the three modes, compatibility rules
- `references/conventions.md`: the conventions to settle and the `api-conventions.md` template
- `references/drift-checklist.md`: what to compare on the server and client side, with stack hints
- `references/httpyac-assertions.md`: turning response schemas into httpyac assertions

### fp-security-audit — security audit with tickets

For auditing a whole project, legacy code included, and scheduling the fixes.
Each finding gets a stable key, so later audits show what is fixed, still
open or regressed instead of a fresh list every time.

Flow:

- Dependency and secret scanners when installed (`npm audit`, `pip-audit`,
  `govulncheck`, `osv-scanner`, `gitleaks`); missing ones are reported as
  skipped with the install command, never silently.
- A read-only code audit (OWASP Top 10, CWE, injection, access control,
  secrets, misconfiguration) by an adapted copy of the `security-auditor`
  agent.
- Findings merged and compared with the previous audit.
- A dated report and a `findings.json` state in `docs/fp-security-audit/`.
- Tickets, one per fix, for Critical, High and Medium findings, created after
  you approve the list, in the tracker configured for Matt Pocock's
  `to-tickets` (`docs/agents/issue-tracker.md`), or GitHub issues / local
  `.md` files if none is configured.

Secret values are never written anywhere. On a public repository it does not
create public issues or commit the report without your confirmation. It never
changes code or dependencies. Not for a single diff (use `/security-review`).

Files:

- `SKILL.md`: the flow, keys and statuses, public-repo and hygiene rules
- `references/auditor-prompt.md`: the adapted `security-auditor` prompt
- `references/scanners.md`: which scanner for which ecosystem, commands, result states
- `references/findings-state.md`: keys, status transitions, `findings.json` schema, report template
- `references/tickets.md`: tracker, grouping, ticket body, approval and closing

## Installation

Pick **one** of the methods below. If the same skill is installed twice (for
example as a plugin and as a linked folder), Claude Code keeps only one of the two.

### Any agent: `skills` CLI

The [`skills` CLI](https://github.com/vercel-labs/skills) installs skills from
this repo into Claude Code, Codex, Cursor and many other agents (requires
Node.js 22.20+):

```bash
npx skills add filippo/fp-skills --list            # show the skills, install nothing
npx skills add filippo/fp-skills -g                # install globally, choose skills and agents interactively
npx skills add filippo/fp-skills -g -s fp-idd -a claude-code   # one skill, one agent
```

It keeps one copy in `~/.agents/skills/` (or `.agents/skills/` without `-g`)
and links each agent to it. Update later with `npx skills update`.

### Claude Code: plugin

This repo is also a Claude Code plugin marketplace. Inside Claude Code:

```
/plugin marketplace add filippo/fp-skills
/plugin install fp-skills@fp-skills
```

The skills are then available as `/fp-skills:fp-idd`, `/fp-skills:fp-explain-this`,
`/fp-skills:fp-delegate-vibe`, `/fp-skills:fp-api-contract` and
`/fp-skills:fp-security-audit`. A new release is published by bumping `version`
in `.claude-plugin/plugin.json`; to get it, use `/plugin` →
**Update now**, or `claude plugin update fp-skills@fp-skills`.

### Manual: symlinks

Skills are plain folders, so you can also clone the repo and link them. Edits
in the clone take effect immediately, which is the most convenient method if
you change the skills yourself:

```bash
git clone git@github.com:filippo/fp-skills.git
cd fp-skills

for s in fp-idd fp-explain-this fp-delegate-vibe fp-api-contract fp-security-audit; do
  ln -s "$PWD/$s" ~/.agents/skills/$s          # agents that read ~/.agents/skills (e.g. Vibe)
  ln -s "$PWD/$s" ~/.claude/skills/$s          # Claude Code
done
```

For a single project, link them into `.agents/skills/` or `.claude/skills/` in
that project instead.

## Credits

`fp-idd` and `fp-explain-this` started from prompts I found in community posts
on Reddit and in blog articles, then rewrote and extended into skills. I didn't
keep the original links, so I can't credit the authors by name. If you
recognise your work here, please open an issue and I'll gladly add proper
attribution.

`fp-delegate-vibe` builds on, and is meant to be used alongside,
[Superpowers](https://github.com/obra/superpowers) and
[Matt Pocock's skills](https://github.com/mattpocock/skills).

`fp-security-audit/references/auditor-prompt.md` is adapted from the
`security-auditor` agent of Anthropic's `code-modernization` Claude Code plugin
(version 1.2.0, Apache-2.0); the changes are listed at the top of the file.

## License

Licensed under the [Apache License 2.0](LICENSE).
