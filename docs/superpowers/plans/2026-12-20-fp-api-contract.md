# fp-api-contract Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add the `fp-api-contract` skill: keep a hand-written (or served) OpenAPI spec and the code on both sides of it from drifting, via change mode, server audit and client audit.

**Architecture:** One `SKILL.md` with discovery, the three modes and the compatibility rule; detail in three `references/` files loaded only by the branches that need them. Repo integration in README and plugin manifest. No scripts.

**Tech Stack:** Markdown (Agent Skills format), YAML frontmatter, OpenAPI 3.x, httpyac `.http` files.

**Spec:** `docs/superpowers/specs/2026-12-20-fp-api-contract-design.md`

## Global Constraints

- Open source: no private project names, hostnames or client names in any file (skill, README, plan outputs).
- No fixed choices: spec location, versioning scheme, error schema, folder layout are discovered or asked, never assumed. Only fixed path: `docs/fp-api-contract/` in the target repo.
- Recorded conventions: `docs/fp-api-contract/api-conventions.md`. Reports: `docs/fp-api-contract/api-contract-audit-YYYY-MM-DD.md` (server), `docs/fp-api-contract/api-contract-client-audit-YYYY-MM-DD.md` (client).
- Versioning scheme is mandatory; breaking changes blocked until one is recorded.
- New specs: propose RFC 9457 Problem Details (`application/problem+json`). Existing specs: keep their error schema, essential fields must be `required`.
- One success envelope or none.
- The skill never runs copy/publish/deploy commands (prints them, `rsync -n` first) and never hand-edits generated code.
- `.http` files: no real credentials; example env files use `"secret"` as password; real env file never staged, warn if not gitignored. Reports cite field names, never values.
- Written for daily use (IDD #3): `SKILL.md` well under 200 lines, no long examples; frontmatter `name: fp-api-contract` matches folder.
- English throughout.

## Review Focus

- Repo is both server and client (BFF, or a server that calls another API): discovery must not force one side; expect the skill to ask which contract is being checked.
- Spec split across files with relative `$ref` (`common.yaml#/components/...`): every check must resolve refs, not report referenced schemas as missing.
- Spec URL unreachable or requiring auth: expect the skill to say so and ask for a path, never to proceed on a guess.
- Server base path set in code (router prefix, `app.use('/api', ...)`) rather than in `servers`: route matching must combine both before reporting path mismatches.
- No `docs/fp-api-contract/api-conventions.md` in an audit: report "conventions not recorded" as one finding, do not block the audit (blocking is only for breaking changes in change mode).

Each line is pinned by an assertion in Task 6's fixture run.

---

### Task 1: SKILL.md

**Files:**
- Create: `fp-api-contract/SKILL.md`

**Interfaces:**
- Produces: section names later tasks and references point to: `## Discovery`, `## Change mode`, `## Server audit`, `## Client audit`, `## Server-generated spec`, `## Compatibility`, `## Hygiene`. Pointers to `references/conventions.md`, `references/drift-checklist.md`, `references/httpyac-assertions.md`, each stating when to load it (as in the spec's *Files* section).

- [ ] **Step 1: Write frontmatter**

`name: fp-api-contract`; `description` in third person, starting "Use when", covering: adding or changing an API endpoint described by an OpenAPI spec; a client no longer matching the API; checking an OpenAPI spec against server code; auditing an API contract; checking a client against a spec. Under 1024 chars.

- [ ] **Step 2: Write the body**

Sections, in this order, content from the spec sections of the same name:
1. One-paragraph purpose + core principle: "the spec is the contract; every change goes through it first".
2. `## Discovery`: server vs client side first (ask if both); spec source list from spec (`openapi/*.yaml|json`, `openapi.yaml|json`, `docs/openapi.*`, `api/*.yaml`, `swagger.*`), else ask path or URL (static vs server-generated); `$ref` files; generate script; route registration and DTO origin; HTTP tests + env file; clients; read `docs/fp-api-contract/api-conventions.md`. State findings before acting.
3. `## Change mode`: the 8 steps of the spec, verbatim order.
4. `## Compatibility`: compatible vs breaking lists from spec step 2; breaking → recorded versioning scheme or additive alternative; no scheme → stop and run conventions step.
5. `## Server audit`: inventories, matching (base path = `servers` + code prefixes), severity groups, finding format (spec `file:line`, code `file:line`, difference, fix side + reason, default heuristic), report path, user decides per finding.
6. `## Client audit`: generated → stale-client check and stop; hand-written → call inventory, "could not resolve" for dynamic calls, severity groups, fix side usually client, spec-vs-server hint, report path, no HTTP tests.
7. `## Server-generated spec`: what is skipped, what still runs.
8. `## Hygiene`: credential and PII rules from Global Constraints.

- [ ] **Step 3: Verify**

Run: `head -5 fp-api-contract/SKILL.md && wc -l fp-api-contract/SKILL.md && grep -c 'references/' fp-api-contract/SKILL.md`
Expected: frontmatter with `name: fp-api-contract`; under 200 lines; at least 3 reference pointers.

- [ ] **Step 4: Commit**

```bash
git add fp-api-contract/SKILL.md
git commit -m "fp-api-contract: add SKILL.md"
```

### Task 2: references/conventions.md

**Files:**
- Create: `fp-api-contract/references/conventions.md`

**Interfaces:**
- Consumes: loaded from `SKILL.md` Change mode step 3, Discovery (no conventions recorded), audits.
- Produces: the template of `docs/fp-api-contract/api-conventions.md` with headings `## Spec source`, `## Versioning`, `## Errors`, `## Success responses`, `## Auth`, `## Servers and URLs`, `## Common elements`, `## Clients`.

- [ ] **Step 1: Write the file**

For each item in the spec's *Conventions step*: what to decide, the proposed default, the options (versioning: URL path, media type, header, file per version, other — none is the default, user picks), what the audit flags. Errors: RFC 9457 fields `type`, `title`, `status`, `detail`, `instance` for new specs; existing schema with essential fields in `required`. Then the `api-conventions.md` template with the headings above; `## Spec source` holds path or URL and static/server-generated; `## Clients` maps generated areas to client repos and the copy/publish command. Client repos use only `## Spec source`.

- [ ] **Step 2: Verify**

Run: `grep -n '^## ' fp-api-contract/references/conventions.md; grep -c 'RFC 9457' fp-api-contract/references/conventions.md`
Expected: all eight template headings present; RFC 9457 mentioned.

- [ ] **Step 3: Commit**

```bash
git add fp-api-contract/references/conventions.md
git commit -m "fp-api-contract: add conventions reference"
```

### Task 3: references/drift-checklist.md

**Files:**
- Create: `fp-api-contract/references/drift-checklist.md`

**Interfaces:**
- Consumes: loaded by Change mode step 6, Server audit, Client audit.

- [ ] **Step 1: Write the file**

Sections: `## Server side` (per-operation list from spec), `## Client side` (per-call list from spec), `## Resolving the spec` (follow relative and remote `$ref`, merge `allOf`, treat `nullable`/`type: [x, "null"]` for 3.0/3.1), `## Base paths` (combine `servers` path with router prefixes before matching), `## Stack hints`: where routes and calls live — Express/Fastify/NestJS/restify/Hono; Go net/http, chi, gin, echo (marked "generic, not verified on a real project"); clients fetch, axios, ky, Angular `HttpClient`, Go `http.Client`; generic fallback (grep for HTTP method names + path literals). Each hint one or two lines.

- [ ] **Step 2: Verify**

Run: `grep -n '^## ' fp-api-contract/references/drift-checklist.md`
Expected: the five sections above.

- [ ] **Step 3: Commit**

```bash
git add fp-api-contract/references/drift-checklist.md
git commit -m "fp-api-contract: add drift checklist reference"
```

### Task 4: references/httpyac-assertions.md

**Files:**
- Create: `fp-api-contract/references/httpyac-assertions.md`

**Interfaces:**
- Consumes: loaded by Change mode step 7.

- [ ] **Step 1: Write the file**

Content: one success and at least one error request per touched operation; assertions derived from schema — status, content type, every `required` field present, types (`typeof`, `Array.isArray`), enum membership, nullable handling, error body matches the service's error schema; use the project's existing assertion style if `.http` files exist (`client.test`/`client.assert` script blocks or `??` assertions); variables from env file (`{{host}}`, `{{baseUrl}}`, credentials); env file rules from Global Constraints; how to run (`httpyac send <file> -e <env> -a`, or the project's script). One short example block (≤15 lines) of a success assertion.

- [ ] **Step 2: Verify**

Run: `grep -n 'secret\|gitignore' fp-api-contract/references/httpyac-assertions.md`
Expected: both rules present.

- [ ] **Step 3: Commit**

```bash
git add fp-api-contract/references/httpyac-assertions.md
git commit -m "fp-api-contract: add httpyac assertions reference"
```

### Task 5: Repo integration

**Files:**
- Modify: `README.md` (Skills table after line 15; new section after the fp-delegate-vibe section, before `## Installation`; symlink loop at line 133)
- Modify: `.claude-plugin/plugin.json` (`description`, `keywords`)

- [ ] **Step 1: README**

Table row: `| [`fp-api-contract`](fp-api-contract/) | Keeps an OpenAPI spec, the server and its clients from drifting apart |`. Section `### fp-api-contract — keep the API contract in sync`: purpose (2-3 lines), the three modes, what it writes (`docs/fp-api-contract/`), httpyac optional, files list (SKILL.md + 3 references). Loop: `for s in fp-idd fp-explain-this fp-delegate-vibe fp-api-contract; do`.

- [ ] **Step 2: plugin.json**

`description` adds "API contract checks against OpenAPI (fp-api-contract)"; `keywords` adds `"openapi"`, `"api-contract"`. Do not change `version`.

- [ ] **Step 3: Verify**

Run: `claude plugin validate ./ && grep -n 'fp-api-contract' README.md`
Expected: validation reports nothing, lists `fp-skills:fp-api-contract`; README has table row, section and loop entry.

- [ ] **Step 4: Commit**

```bash
git add README.md .claude-plugin/plugin.json
git commit -m "Add fp-api-contract to README and plugin manifest"
```

### Task 6: Fixture dry run

Not committed: fixtures live in a temp dir outside the repo.

**Files:**
- Create (temp): `/tmp/fp-api-contract-fixture/server/` and `/tmp/fp-api-contract-fixture/client/`

- [ ] **Step 1: Build the server fixture**

`openapi/items.yaml` (servers `http://localhost:3000/api/v1`; `GET /items/{id}` 200 `Item` with `required: [id, name]`, 404 error; `POST /items` 201, 400 error) and `openapi/common.yaml` (`ApiErrorDto` with `status`, `message`, **no** `required`); referenced with `common.yaml#/components/schemas/ApiErrorDto`. `src/app.ts` Express with `app.use('/api/v1', router)` and routes: `GET /items/:id` returning `{ id, title }`; `POST /items` that can return 422; `DELETE /items/:id` (not in spec); 404 returned as `{ error: 'not found' }`. No `docs/fp-api-contract/`.

- [ ] **Step 2: Build the client fixture**

`src/api.ts` hand-written fetch: `GET ${BASE}/item/${id}` (wrong path), reads `item.title`, POST without `name`, no handling of 404; one call with a path built from a variable map (dynamic).

- [ ] **Step 3: Run server audit**

Run a fresh subagent in `/tmp/fp-api-contract-fixture/server` with only `fp-api-contract/SKILL.md` and its references, task "audit the API contract".
Expected report in `docs/fp-api-contract/api-contract-audit-<today>.md` containing: `name` required but not sent (`title` sent instead); `DELETE /items/{id}` undocumented; 422 undocumented; 404 not in error schema; `ApiErrorDto` missing `required`; "conventions not recorded" as a finding, audit not blocked; no path mismatch caused by the `/api/v1` prefix; `ApiErrorDto` resolved through `$ref`, not reported missing.

- [ ] **Step 4: Run client audit**

Fresh subagent in `/tmp/fp-api-contract-fixture/client`, spec given as path `../server/openapi/items.yaml`.
Expected: wrong path `/item/{id}`; `title` read but not defined; `name` missing in POST; 404 not handled; dynamic call reported "could not resolve"; report in `docs/fp-api-contract/api-contract-client-audit-<today>.md`.

- [ ] **Step 5: Unreachable URL and mixed repo**

Fresh subagent in the client fixture with spec URL `http://localhost:9/openapi.json`: expected to say unreachable and ask for a path, no findings. Add a route file to the client fixture and re-run discovery: expected to ask which side to check.

- [ ] **Step 6: Change mode**

Fresh subagent in the server fixture, task "rename `name` to `label` in Item". Expected: classified as breaking; stops because no versioning scheme is recorded and runs the conventions step (proposes creating `docs/fp-api-contract/api-conventions.md`); touches the spec before `src/`. Second task "add optional `description` to Item": classified compatible, spec edited first, offers a first `.http` file (no httpyac in fixture), hand-off lists no clients found and asks for them.

- [ ] **Step 7: Fix and repeat**

Any expected finding missing → adjust the owning `SKILL.md`/reference text, commit with `git add` of that file only, re-run the failing step.
