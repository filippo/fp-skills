---
name: fp-delegate-vibe
description: Delegate implementation of an already-designed coding task to Mistral Vibe CLI, then verify the diff in Claude Code. Use when a task has a clear spec (a task from a Superpowers plan, a ticket from Matt Pocock's to-tickets, or an explicit "/fp-delegate-vibe" request) and the user wants Claude to design and review while Vibe writes the code. Do NOT use for design, architecture decisions, debugging unknown failures, or vague tasks.
---

# fp-delegate-vibe

Claude designs and reviews. Mistral Vibe implements. This skill is the bridge.

## When to use

- A task is fully specified: goal, files in scope, checkable acceptance criteria, test command.
- Typical sources: one task from a Superpowers plan (`writing-plans`), or one ticket (a GitHub issue or a local ticket file) produced by `/to-tickets` after `/grill-with-docs` and `/to-spec`.

Do not delegate if the spec is vague, if the task needs architectural judgement, or if it is a bug whose cause is unknown. Clarify or design first (`brainstorming`, `grill-with-docs`), then delegate.

## Prerequisites (check once per session)

1. `vibe` is installed and authenticated: `vibe --version` (or `$VIBE_BIN`). If auth fails from a non-interactive shell (e.g. under Zed), the user needs `MISTRAL_API_KEY` in the environment.
2. You are in a git repo, on a feature branch or a worktree, NOT on main/master. Prefer Superpowers `using-git-worktrees`.
3. The working tree is clean, or the user agrees to proceed.
4. Vibe allows auto-approve: `enable_auto_approve` must not be `false` in `~/.vibe/config.toml` or in an admin-managed config. If it is, every tool call waits for an approval nobody gives, until the time limit stops the run; `run-vibe.sh` prints a warning when this happens.

## Workflow

For each task, one at a time. Never run two Vibe jobs in the same worktree.

1. **Write the brief.** Fill `references/brief-template.md` into `.vibe-runs/brief-<slug>.md`, with a short, unique slug per task (e.g. `add-csv-export`): it names the run directories. Be concrete: name the files, the functions, the test command. A vague brief wastes more tokens on review than it saves.
2. **Dispatch the implementer subagent.** Use the Agent/Task tool with:
   - `model: haiku`. The wrapper only relays work and must stay cheap.
   - the prompt from `references/implementer-prompt.md`, with the brief path and the absolute path to this skill's `scripts/run-vibe.sh` filled in.
3. **Review in the main thread** (or with Superpowers' spec and code-quality reviewers):
   - Read the full diff (`git diff` plus untracked files from `git status`).
   - Check it against the acceptance criteria and the scope list.
   - Run the tests yourself. Do not trust the report alone.
4. **Decide:**
   - Accept: commit with a message that references the task or issue.
   - Small fixes: fix them yourself. This is usually cheaper than another delegation.
   - Wrong direction: discard with `git checkout -- . && git clean -fd` inside the worktree, but only after confirming with the user. Then rewrite the brief and delegate again, or implement it yourself.
5. **Close the loop.** If the task came from a GitHub issue, ask before commenting on or closing it.

## Limits and safety

- Default budget per run: 40 turns, $1.00 and 30 minutes (`run-vibe.sh` arguments 2, 3 and 4). Raise it only for large, well-specified tasks.
- Vibe runs with `--approval-policy auto-approve` for that run only (unlike `--auto-approve`, it does not save the policy into the session). The script refuses to run on main/master. Never push automatically.
- After two failed delegations on the same task, stop and report to the user. Do not loop.
- Every run gets its own directory, `.vibe-runs/<slug>/<timestamp>/`, with the prompt sent, Vibe's questions and report, its output, and `export.json` (outcome, stop reason, cost). Earlier runs are kept as history, and runs for different tasks never share files. `.vibe-runs/` is excluded from git.

## Integration

See `references/integration.md` for wiring this skill into Superpowers (`subagent-driven-development`) and Matt Pocock's skills (`to-tickets`, `tdd`), plus the snippets for CLAUDE.md and AGENTS.md.
