# Scanners

Load at flow step 2. Deterministic scanners cover what an LLM is weak at:
known CVEs in dependencies and secrets. Run them read-only, with JSON output.
Native dependency scanners run once per lockfile, in that lockfile's
directory (find every lockfile in scope, `node_modules`, `vendor` and
virtualenvs excluded); record the lockfile path with each finding.

## Detection

| Found in scope | Scanner | Ecosystem key |
|---|---|---|
| `package-lock.json` | `npm audit` | `npm` |
| `pnpm-lock.yaml` | `pnpm audit` | `npm` |
| `yarn.lock` | `yarn npm audit` (Berry) / `yarn audit` (Classic) | `npm` |
| `requirements*.txt`, `poetry.lock`, `Pipfile.lock`, `uv.lock` | `osv-scanner`; `pip-audit` only against an existing environment | `pypi` |
| `environment.yml`, `pyproject.toml` without a lockfile | `pip-audit` inside that environment, if installed there; otherwise "no scanner: auditor reads manifest, unverified" | `pypi` |
| `go.mod` | `govulncheck` | `go` |
| any lockfile, any ecosystem | `osv-scanner` (complement, or fallback when the native one is missing) | OSV ecosystem name, lower-case |
| always | `gitleaks` (secrets) | — |

A manifest without a lockfile (e.g. `package.json` only): the native scanner
usually fails; record `failed: no lockfile` and let `osv-scanner` or the
auditor cover it.

## Commands

Exit codes: most scanners exit non-zero when they find something. That is
`ran` with findings, not `failed`. `failed` is an error message, no JSON, or
no network, or JSON that is an error: a top-level `error` key (npm prints
`{"error":{"code":"ENOLOCK",…}}` and exits 0) or a missing expected
top-level field (`vulnerabilities`, `results`, `dependencies`) means
`failed: <code or summary>`, never `ran (0)`. `osv-scanner` exits 128 when
it finds no package sources: `not applicable`. Always separate stdout (JSON) from stderr (progress, warnings)
and parse only stdout; do not use offline modes (e.g. `osv-scanner
--offline`) unless the local database is known to be present.

**npm / pnpm / yarn**
- `npm audit --json` (add `--package-lock-only` if `node_modules` is absent).
  Read `vulnerabilities.<name>`: `severity`, `range`, `via[]` (objects carry
  `source`, `url` with the GHSA id, `title`). Advisory id: the GHSA from
  `url`. `via` entries that are strings are transitive pointers, not
  advisories.
- `pnpm audit --json`, `yarn npm audit --json` (Berry), `yarn audit --json`
  (Classic, one JSON object per line). Flags from docs, verify on first use.
- Install: comes with Node / `corepack enable` for pnpm and yarn.

**pip-audit**
- `pip-audit -f json` inside the project's environment audits what is
  installed there, without installing anything. Do not use
  `pip-audit -r <file>`: it resolves the requirements by installing them in
  a temporary environment, which can run third-party build code; use
  `osv-scanner` for requirements and lock files instead. Read
  `dependencies[]`: `name`, `version`, `vulns[]` (`id`, `aliases`,
  `fix_versions`). Flags from docs, verify on first use.
- Per-environment tools (conda, venv): ask which environment the project
  uses; if pip-audit is not installed in it, mark `skipped` and rely on
  `osv-scanner` for the lockfile or requirements file.
- Install: `pip install pip-audit` in the environment.

**govulncheck**
- `govulncheck -format json ./...`. Read `finding` entries: `osv` id and
  `trace`; a trace reaching a function in this module means the vulnerable
  code is called (reachable), a module-level trace means only imported.
- Install: `go install golang.org/x/vuln/cmd/govulncheck@latest`.

**osv-scanner**
- `osv-scanner scan source -r --format json <scope>`. Read
  `results[].packages[]`: `package.name`, `package.version`,
  `package.ecosystem`, `vulnerabilities[].id`, `groups[].max_severity`.
- Install: see the osv-scanner releases page, or
  `go install github.com/google/osv-scanner/v2/cmd/osv-scanner@latest`.

Deduplicate across scanners on `(ecosystem, package, advisory id)`, treating
CVE, GHSA and OSV aliases of the same advisory as one.

Target version for the fix: from the advisory data (`fixAvailable` in npm
audit, `fix_versions` in pip-audit, `affected[].ranges` events `fixed` in
OSV); take the lowest version that fixes all advisories of the package. If
none is given, write "latest patched release per advisory" instead of
guessing.

## Secrets

- Git history: `gitleaks git <repo> --redact --no-banner -f json -r <tmp>`
- Working tree, including untracked files:
  `gitleaks dir <scope> --redact --no-banner -f json -r <tmp>`
- `<tmp>` is a file outside the repo (e.g. from `mktemp`); delete it after
  reading. Read `RuleID`, `File`, `StartLine`, `Commit` (history only).
  `--redact` replaces the value; still mask anything that looks like a
  partial secret before storing it.
- A secret found only in history (no longer in the tree) is still exposed:
  report it, recommend rotation and history clean-up.
- A secret only in a gitignored or untracked file (e.g. a local `.env`) and
  never in history is "local only, not exposed": check with
  `git check-ignore -q <file>` / `git ls-files --error-unmatch <file>`.
- Install: see the gitleaks releases page, or the system package manager.

## Result states

Every relevant scanner ends in exactly one state, written to the state file
and the report:
- `ran` (with the number of findings, zero included)
- `skipped (not installed)`, with the install command
- `failed: <reason>` (no lockfile, no network, error output): distinct from
  skipped, never hidden
- `not applicable` (no matching ecosystem in scope)

## Never

- `npm audit fix`, `pnpm audit --fix`, `yarn up`, `go get -u`, or any
  command that changes dependencies, lockfiles or code.
- Installing a scanner yourself: print the install command instead.
- Printing or storing raw scanner output that may hold an unredacted secret.

## Advisory databases

Dependency scanners send package names and versions (not code) to public
vulnerability databases (npm registry, PyPI advisory data, Go vulnerability
database, OSV). Say so in the report. If the project forbids it, skip them and
record `skipped (not allowed)`.

## Future scanners

Not in this version; adding one means adding a subsection above and a row in
*Detection*:
- **SonarQube**: `sonar-scanner` sends the analysis to a SonarQube server or
  SonarCloud (needs a server URL and token); results are read back from the
  server API. Token from the environment, never written to any output.
- **semgrep**: static analysis rules; would feed the code audit as
  candidates to verify.
