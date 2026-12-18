# Integration

## Superpowers

Flow: `brainstorming` → `writing-plans` → `using-git-worktrees` → `subagent-driven-development`.

In `subagent-driven-development`, swap only the **implementer** step for this skill. Keep the spec-compliance and code-quality reviewers on Claude. Add this to the project's CLAUDE.md:

```markdown
## Implementation delegation
When executing a plan with superpowers:subagent-driven-development, the
implementation step for each task goes through fp-delegate-vibe (Mistral Vibe),
not a Claude implementer subagent. Spec and code-quality reviews stay with Claude.
Fall back to a Claude implementer only if fp-delegate-vibe reports failure twice.
```

This is an instruction-level override, not a native hook. If Claude keeps ignoring it, fork `subagent-driven-development` and edit its implementer step.

## Matt Pocock skills

Flow: `/grill-me` (or `grill-with-docs`) → `/to-prd` → `/to-issues` → for each issue, `/fp-delegate-vibe`.

- Build the brief from the issue: `gh issue view <N> --json title,body,labels`.
- Pull domain terms from `CONTEXT.md` and the decisions from `docs/adr/` into the brief's Context section.
- `git-guardrails-claude-code` complements this skill: it blocks dangerous git commands on the Claude side.

## Vibe side (one-time setup)

- Vibe reads Agent Skills from `~/.agents/skills/` and `.agents/skills/`. Install Matt's `tdd` there so the brief's "use the tdd skill" rule works: `npx skills@latest add mattpocock/skills`, then pick `tdd` and target Vibe/agents.
- Do not port Superpowers orchestration skills to Vibe. They rely on Claude Code tools (Task, TodoWrite).
- Shared conventions: put coding conventions in a project `AGENTS.md`, and either have CLAUDE.md import it (`@AGENTS.md`) or symlink one to the other, so both agents follow the same rules.

## Zed

Works unchanged with Claude Agent in Zed, which runs Claude Code underneath. If `vibe` isn't found or auth fails, set `VIBE_BIN` and `MISTRAL_API_KEY` in the environment that Zed inherits.
