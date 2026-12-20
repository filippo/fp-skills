# fp-skills

Source repo for personal agent skills in the open Agent Skills format, also
published as a Claude Code plugin. There is no build and no test suite: the
deliverable is the Markdown itself.

## Layout

Every top-level `fp-*/` folder containing a `SKILL.md` is a skill:
`.claude-plugin/plugin.json` sets `"skills": "."`, so the plugin picks up any
such folder automatically. Keep non-skill material (design notes, drafts) in
`docs/`.

## Decisions

`docs/IDD.md` is the record of settled decisions about this repo: which skills
enter, their names, how they are written. Read it before proposing, adding,
renaming or dropping a skill, and record new decisions there with the `fp-idd`
skill.

## Writing a skill

- Skills are written for daily use (IDD #3): instructions that work when the
  skill fires. Explanations for human readers go in `README.md`.
- `SKILL.md` holds what every run needs; material only some branches need goes
  in `references/` behind a pointer that names when to load it.
- Frontmatter `name` matches the folder name.

## Adding a skill

A skill is done when all of these are updated:

1. `fp-<name>/SKILL.md` (plus `references/`, `scripts/` as needed).
2. `README.md`: the Skills table, a section for the skill, and the `for s in …`
   symlink loop under Installation.
3. `.claude-plugin/plugin.json`: `description` and `keywords`.

Run `bash -n` on any script you add or change.

## Git

Git flow: work on `develop` (or a `feature/*` branch), never commit on `main`.
A release bumps `version` in `.claude-plugin/plugin.json`.
