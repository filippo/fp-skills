# Tickets

Load at flow step 7. One ticket per fix, created only after the user
approves the list, in the tracker the project already uses.

## Tracker

- Read `docs/agents/issue-tracker.md` in the audited repo (written by Matt
  Pocock's `setup-matt-pocock-skills`, also used by `to-tickets`). Follow it:
  GitHub → `gh issue create`, GitLab → `glab issue create`, local Markdown →
  one file per ticket in the folder it names, in the format it describes. If
  that folder needs a feature or topic name, use `security-audit` as the
  name and say so in the list.
- Labels: if `docs/agents/triage-labels.md` exists, apply its triage label
  (e.g. `needs-triage`) plus a `security` label if the tracker has one; do
  not create labels without asking.
- No `issue-tracker.md`: ask whether tickets go to GitHub issues or to local
  `.md` files in `docs/fp-security-audit/tickets/` (one file per ticket,
  `<NNN>-<slug>.md`).

## Grouping

- Findings fixed by the same change form one ticket. Examples: all advisories
  of one package → "Upgrade `<package>` to `<version>`"; the same unsafe
  pattern across one module → "Parameterise SQL queries in `src/reports/`".
- Critical and High: one ticket each, unless they share the fix with others.
- Threshold: tickets for Critical, High, Medium. Low only in the report,
  unless the user asks to ticket them too.
- Findings already linked to an open ticket: no new ticket; mention them in
  the list as "already in `<ref>`".
- `accepted` and `false-positive`: never ticketed.

## Ticket body

- **Title**: the fix, imperative ("Upgrade …", "Add ownership check to …").
- **Severity**: the highest among its findings.
- **Findings**: their keys and current `file:line` locations.
- **Why**: exploit scenario (one or two sentences per Critical/High finding).
- **Fix**: the concrete remediation; for dependencies the target version.
- **Report**: path of the audit report.
- No secret values; for secrets, say "rotate the credential at `file:line`"
  and where it seems to grant access.

## Public repositories

- Local tracker folder (from `issue-tracker.md` or the default): `git
  check-ignore` the folder before writing; if it would be committed, ask, or
  propose adding it to `.git/info/exclude`.
- Never create public issues without explicit confirmation. Offer instead:
  a GitHub repository security advisory (private draft, via the web UI or
  `gh api repos/<owner>/<repo>/security-advisories`, needs admin or security
  manager rights; verify on first use), or local ticket files kept out of
  git (path in `.git/info/exclude`).
- With confirmation for public issues: keep exploit scenarios generic
  ("unauthenticated users can read other users' orders") and leave payloads
  out.

## Approval and creation

1. Show the proposed list: title, severity, finding keys, destination.
2. The user approves, edits, drops tickets, or marks findings `accepted` /
   `false-positive` with a reason; update the state for the last two.
3. Create the approved tickets; on any failure, stop and report which were
   created.
4. Write each ticket reference to the `ticket` field of its findings in
   `findings.json`, and list the tickets in the report.

## Closing

- A ticket whose findings are all `fixed`: propose closing it, with the
  audit that confirms it. Close only on approval (`gh issue close`, `glab
  issue close`, or mark the local file done the way the tracker config says).
- A ticket with some findings still open: list what remains; do not close.
- A finding `regressed` whose ticket is closed: propose reopening it or a
  new ticket.
