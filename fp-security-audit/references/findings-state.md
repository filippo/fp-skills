# Findings state and report

Load at flow steps 4-6. `docs/fp-security-audit/findings.json` is the source
of truth; the report is generated from it.

## Keys

Repo-relative paths, no line numbers, never anything derived from a secret
value (not even a hash). Keys are opaque strings: compare them whole, never
split them on `:` (paths and route symbols contain colons).

- **Dependency**: `dep:<ecosystem>:<lockfile>:<package>:<advisory-id>`, e.g.
  `dep:npm:package-lock.json:lodash:GHSA-35jh-r3h4-6jhm`, so the same
  package in two lockfiles gives two findings. Use the GHSA id when there is
  one, else the CVE, else the OSV/GO id; record the others in `aliases`.
- **Secret**: `secret:<rule>:<file>:<symbol>`, where symbol is the variable,
  key or setting holding it (`<module>` if none), e.g.
  `secret:aws-access-token:src/config.ts:awsKey`. History-only secrets use
  the file path where it was committed.
- **Code**: `code:<CWE>:<file>:<symbol>`, e.g.
  `code:CWE-89:src/db.ts:findUsers`. Symbol = enclosing function, method or
  class (`Class.method` for methods). Route handlers registered as anonymous
  callbacks use `<METHOD> <path>` as written in the code (e.g.
  `GET /orders/:id`); other anonymous callbacks use the nearest named
  enclosing symbol; `<module>` only for top-level code. Several findings
  with the same CWE in the same symbol: `#1`, `#2`… by position.
- **Instruction-shaped text** aimed at AI tools (no fitting CWE):
  `code:ai-instruction:<file>:<symbol>`, severity Low unless it hides a
  real flaw.
- A secret present both in the working tree and in history: one key, at
  its current path; mention the history commits in the finding.

## Scope

- Files and folders: a key is in scope when its file is inside the audited
  folder or in the list of files.
- Dependency keys: in scope when their lockfile (`manifest` field) is
  inside the scope.
- Secrets from git history: in scope when the committed file path is.
- Keys outside the scope are not compared and keep their status.

## Coverage

A key can only become `fixed` if what found it looked again this time:
- `source` = a scanner: that scanner, or another one covering the same
  ecosystem and lockfile, ended `ran` this audit. Otherwise (skipped,
  failed, not run) the key keeps its status and is listed in the report as
  "not re-checked: <scanner> <state>".
- `source` = `auditor`: the auditor gave the verdict `gone` for it (see
  *Previous findings*), or its file or symbol no longer exists after the
  rename check. A key the auditor did not mention keeps its status and is
  listed as "not re-checked".

## Previous findings

On a re-audit, pass the auditor every in-scope `code:` and `secret:` key
whose status is `new`, `open`, `regressed`, `accepted` or `false-positive`,
with title, CWE and location. It returns a verdict for each: `present`
(keep the same key and CWE, even if it would now classify it differently),
`gone`, or `moved` (new location or symbol). Only then does it report new
findings.

## Merging

- Same key from scanner and auditor: one finding. Scanner facts win for
  package, version and advisory; the auditor adds reachability, exploit
  scenario and fix.
- Different keys describing the same problem (e.g. auditor flags the
  hard-coded key the secret scanner found): keep the secret key, drop the
  duplicate code finding, keep its exploit scenario.
- Scanner severities map `critical→Critical`, `high→High`,
  `moderate|medium→Medium`, `low|info→Low` (see *Severity* to adjust).

## Severity

- Secrets only in files that git ignores or does not track (`git check-ignore`,
  `git ls-files`) and never in history: "local only, not exposed", Low, no
  ticket. Tracked or historical secrets follow the rules below.

- **Critical**: exploitable remotely without authentication with data
  breach, code execution or account takeover as outcome; a credential that
  looks live and grants production, cloud or database access.
- **High**: the same impact but needing authentication or a specific
  precondition (e.g. IDOR between authenticated users); remote DoS of the
  service.
- **Medium**: limited impact or hard to exploit; information disclosure of
  non-sensitive data; credentials that are clearly test or expired ones.
- A credential when you cannot tell whether it is live: treat it as live
  (Critical) and say so; the user can lower it.
- **Low**: hardening, defence in depth, instruction-shaped text.
- Dependencies: keep the scanner severity unless reachability is known. If
  the vulnerable functions are clearly never called, lower one level and
  write why; if called from an unauthenticated entry point, raise one level.

## Status transitions

Only keys inside the audited scope are compared; keys outside it keep their
status untouched.

| Previous status | Seen now | Not seen now |
|---|---|---|
| (none) | `new` | — |
| `new`, `open` | `open` | `fixed`* |
| `fixed` | `regressed` | `fixed` |
| `regressed` | `open` | `fixed`* |
| `accepted`, `false-positive` | unchanged, unless the symbol's code changed since `last_seen`: then `open`, and say why | `fixed`* |

\* only when *Coverage* allows it; otherwise the status is unchanged.

`accepted` and `false-positive` are set only by the user, with a `reason`.

## Renames

Before marking a key `fixed` because its file is gone, check whether the file
moved: `git log --follow --name-status -- <old path>` or
`git diff -M --name-status <last audit commit> HEAD`. A moved file keeps its
findings: rewrite the keys to the new path, carry status, dates and ticket,
and note the move in the report. Same for a renamed symbol when the audit
shows the same code under a new name.

## findings.json

```json
{
  "version": 1,
  "audits": [
    {
      "date": "2026-12-24",
      "commit": "390f52f",
      "scope": ".",
      "report": "docs/fp-security-audit/security-audit-2026-12-24.md",
      "scanners": {
        "npm audit": "ran (3)",
        "gitleaks": "ran (1)",
        "pip-audit": "not applicable",
        "govulncheck": "not applicable",
        "osv-scanner": "skipped (not installed)"
      }
    }
  ],
  "findings": {
    "code:CWE-89:src/db.ts:findUsers": {
      "title": "SQL injection in user search",
      "source": "auditor",
      "cwe": "CWE-89",
      "severity": "High",
      "location": "src/db.ts:42",
      "manifest": null,
      "aliases": [],
      "scenario": "An unauthenticated caller passes a quote in ?name= and reads any table.",
      "fix": "Use a parameterised query.",
      "status": "new",
      "first_seen": "2026-12-24",
      "last_seen": "2026-12-24",
      "fixed_on": null,
      "reason": null,
      "ticket": null
    }
  }
}
```

- Append one `audits` entry per run; never rewrite earlier ones.
- `source`: the scanner name (`npm audit`, `gitleaks`…) or `auditor`.
- `manifest`: for dependency findings, the repo-relative lockfile path;
  `null` otherwise. `location` for dependencies is the lockfile too.
- `scenario` and `fix`: what the report and tickets show; with these the
  report can be regenerated from the state alone.
- `location` is the latest `file:line`, for humans only.
- `last_seen` is the date of the last audit that saw the finding; for a
  `fixed` finding it stays there, and `fixed_on` is the date of the audit
  that no longer saw it.
- `ticket`: the tracker reference (`#123`, a URL, or a local file path).
- No secret values, no exploit payloads with real credentials.

## Report template

`docs/fp-security-audit/security-audit-YYYY-MM-DD.md` (same day: `-2`…).
Always write all seven sections below, even when one is empty ("none"); a
bare findings table is not a report. Tickets not yet approved appear as
"proposed".

1. **Header**: date, commit, scope, previous audit (link) or "first audit".
2. **Summary**: table severity × status counts; one paragraph on what
   changed since the last audit (fixed, regressed, new).
3. **Scanners**: each with its result state; install commands for skipped
   ones; the advisory-database note.
4. **Findings**, by severity, table: key, severity, CWE, location, status,
   ticket. The identifier is the key: no per-report numbering (`SEC-NNN`
   from the auditor is dropped), so IDs stay stable across reports. Under each Critical and High: exploit scenario and fix.
   Medium and Low: fix in one line.
5. **Fixed since last audit**: keys and tickets that can be closed; then
   **Not re-checked**: keys kept unchanged because their scanner did not
   run or the auditor gave no verdict.
6. **Accepted and false positives**: key, reason, date.
7. **Moves**: renamed files or symbols whose keys were carried over.
