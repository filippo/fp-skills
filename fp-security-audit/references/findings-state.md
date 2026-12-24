# Findings state and report

Load at flow steps 4-6. `docs/fp-security-audit/findings.json` is the source
of truth; the report is generated from it.

## Keys

Repo-relative paths, no line numbers, never anything derived from a secret
value (not even a hash).

- **Dependency**: `dep:<ecosystem>:<package>:<advisory-id>`, e.g.
  `dep:npm:lodash:GHSA-35jh-r3h4-6jhm`. Use the GHSA id when there is one,
  else the CVE, else the OSV id; record the others as aliases in `title`.
- **Secret**: `secret:<rule>:<file>:<symbol>`, where symbol is the variable,
  key or setting holding it (`<module>` if none), e.g.
  `secret:aws-access-token:src/config.ts:awsKey`. History-only secrets use
  the file path where it was committed.
- **Code**: `code:<CWE>:<file>:<symbol>`, e.g.
  `code:CWE-89:src/db.ts:findUsers`. Symbol = enclosing function, method or
  class (`Class.method` for methods), `<module>` for top-level code. Several
  findings with the same CWE in the same symbol: `#1`, `#2`… by position.

## Merging

- Same key from scanner and auditor: one finding. Scanner facts win for
  package, version and advisory; the auditor adds reachability, exploit
  scenario and fix.
- Different keys describing the same problem (e.g. auditor flags the
  hard-coded key the secret scanner found): keep the secret key, drop the
  duplicate code finding, keep its exploit scenario.
- Severity: Critical / High / Medium / Low. Scanner severities map
  `critical→Critical`, `high→High`, `moderate|medium→Medium`, `low|info→Low`;
  the auditor may raise or lower a dependency finding by reachability, with
  the reason in the finding.

## Status transitions

Only keys inside the audited scope are compared; keys outside it keep their
status untouched.

| Previous status | Seen now | Not seen now |
|---|---|---|
| (none) | `new` | — |
| `new`, `open` | `open` | `fixed` |
| `fixed` | `regressed` | `fixed` |
| `regressed` | `open` | `fixed` |
| `accepted`, `false-positive` | unchanged, unless the symbol's code changed since `last_seen`: then `open`, and say why | `fixed` |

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
      "cwe": "CWE-89",
      "severity": "High",
      "location": "src/db.ts:42",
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
- `location` is the latest `file:line`, for humans only.
- `ticket`: the tracker reference (`#123`, a URL, or a local file path).
- No secret values, no exploit payloads with real credentials.

## Report template

`docs/fp-security-audit/security-audit-YYYY-MM-DD.md` (same day: `-2`…):

1. **Header**: date, commit, scope, previous audit (link) or "first audit".
2. **Summary**: table severity × status counts; one paragraph on what
   changed since the last audit (fixed, regressed, new).
3. **Scanners**: each with its result state; install commands for skipped
   ones; the advisory-database note.
4. **Findings**, by severity, table: ID, key, severity, CWE, location,
   status, ticket. Under each Critical and High: exploit scenario and fix.
   Medium and Low: fix in one line.
5. **Fixed since last audit**: keys and tickets that can be closed.
6. **Accepted and false positives**: key, reason, date.
7. **Moves**: renamed files or symbols whose keys were carried over.
