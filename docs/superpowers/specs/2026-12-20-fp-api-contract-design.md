# fp-api-contract — design

Date: 2026-12-20. Status: approved by Filippo on 2026-12-20.
Decided to enter the repo in `docs/IDD.md` #1; written for daily use (#3).
The repo is open source: the skill must not assume one project layout or one
set of conventions, and must not reference private projects.

## Intent

An OpenAPI spec is the contract between an API server and the clients that
consume it. Clients are usually **generated** from the spec, often in
**separate repositories**. When the spec is maintained by hand it drifts from
the server, and the drift surfaces late, as a bug in a client: the generated
client is faithful to a contract the server no longer honours.

The skill exists to catch that drift before it reaches a client, to keep the
spec the single source of truth while the API changes, and to make sure every
client that depends on a changed area gets regenerated. Hand-written clients
(code written by following the spec, not generated from it) can drift too,
from the client side; the skill checks those from the client repo.

## Workflow the skill fits into

A common hand-maintained setup (not the only one the skill accepts):

1. Edit the spec (one or more YAML/JSON files, possibly split per area with a
   shared file for common schemas) and the server code.
2. Regenerate clients with the project's generator script (e.g.
   openapi-generator), sometimes inside the server repo.
3. Copy or publish the generated code into the client repos that use it.
4. Verify: HTTP tests (e.g. httpyac `.http` files), then manually in the UI.
5. Deploy.

The other setup the skill must handle: the **server generates the spec** and
serves it at a URL (e.g. `/openapi.json`). Then spec-vs-server drift cannot
happen by construction, but clients can still be stale and behaviour can
still be verified.

A third setup: the client is **written by hand** following the spec (fetch,
axios, a Go `http.Client`, with hand-written types). Nothing regenerates it,
so every spec change has to be applied to it by hand, and the drift sits in
the client.

## Goals

- **Change mode** (default, every time an endpoint is added or changed):
  spec-first order, check that endpoint end to end.
- **Audit mode** (on request, whole service): list every divergence between
  spec and server, for services that have already drifted.
- **Client audit** (on request, run in a client repo): given a spec, check
  that hand-written client code matches it.
- **Conventions at spec creation**: when a spec (or a new area of it) is
  created, settle the cross-cutting choices once and record them.
- Prove conformance at runtime where possible with HTTP tests (httpyac first).
- Tell the user which clients need regenerating.

## Non-goals

- Generating the spec from code, or replacing/choosing a code generator.
- Designing the business API (which endpoints exist, domain model): that is
  `to-spec` / `grill-with-docs` / `domain-modeling` territory.
- Copying generated code into client repos, publishing packages or deploying:
  the skill prints the commands; the user runs them.
- Imposing one versioning scheme, one error format or one folder layout.

## Anti-goals

- Another "ask me questions about the design" pass overlapping the skills
  above.
- An audit that reports noise: every cosmetic difference flagged as drift.
- Silently fixing the spec to match the code (or the reverse) without saying
  which side was chosen and why.
- HTTP test assertions that only check the status code.

## Approaches considered

1. **Cross-reading only** — read spec and code, list differences. Works on any
   stack, no server needed; misses runtime-only drift (nulls, errors produced
   by middleware).
2. **Cross-reading + HTTP tests (chosen)** — cross-reading is the base for both
   modes; for touched endpoints the skill writes/updates httpyac tests with
   assertions derived from the spec and asks to run them. Proves drift
   against the real server with a lightweight, file-based tool; needs a
   running server with data, and generated assertions must be read.
3. **Automatic validator** (Prism proxy, Schemathesis) — most objective, but a
   new dependency per project, often fragile with multi-file specs and
   external `$ref`s. Rejected; mentioned as an option for users who already
   run one.

Filippo chose 2 on 2026-12-20: the typical bug is "client no longer matches
server"; cross-reading finds it on paper, HTTP tests prove it. Without
httpyac the skill offers to add a first `.http` file, otherwise falls back to
cross-reading and says so.

## Design

### Files

- `fp-api-contract/SKILL.md` — triggers, discovery, the modes, compatibility
  rule, output format. Everything every run needs.
- `references/conventions.md` — the cross-cutting choices to settle when a
  spec or area is created (below), with recommended defaults. Loaded when
  creating a spec/area, when no conventions are recorded yet, or when the
  audit checks conventions.
- `references/drift-checklist.md` — per-operation comparison list, with stack
  hints for TypeScript (Express, Fastify, NestJS, restify, Hono), Go
  (net/http, chi, gin, echo) and a generic fallback, plus a client-side
  section (fetch, axios, ky, Angular `HttpClient`, Go `http.Client`).
  Loaded when comparing.
- `references/httpyac-assertions.md` — turning a response schema into httpyac
  assertions (required fields present, types, enums, arrays, error schema on
  4xx/5xx), file placement, env file rules. Loaded only when HTTP tests are
  written or run.

### Discovery (every mode, first step)

First decide which side the repo is: **server** (registers routes) or
**client** (calls an API). Client repo: go to *Client audit*. Otherwise look,
state what was found, ask for what was not:
- **Spec source.** Look for common locations (`openapi/*.yaml|json`,
  `openapi.yaml|json`, `docs/openapi.*`, `api/*.yaml`, `swagger.*`). Not
  found: ask the user for a path **or a URL**. A URL may point to a static
  file or to a spec served by the server itself; ask which, or infer it when
  the server code clearly generates it.
- Shared files reached via `$ref`.
- The generate script (package scripts, Makefile, shell) and its output.
- How the server registers routes, and whether server DTOs come from
  generated code or are hand-written.
- HTTP tests (`*.http`, a test script running them) and their env file.
- **Clients** consuming each generated area: look in sibling directories for
  the generated output, or for the mapping in
  `docs/fp-api-contract/api-conventions.md` (see *Recorded conventions*). Not found: ask, and offer to record the answer.
- **Recorded conventions** (below). Missing: run the conventions step before
  anything else in change mode; in audit mode report them as missing.

### Server-generated spec

When the spec is generated by the server (code is the source of truth):
- Skip spec-vs-server cross-reading in both modes; say so.
- Still do: change classification (compatible/breaking, by diffing the served
  spec before and after the change), conventions check on the served spec,
  HTTP tests for touched endpoints, client regeneration hand-off and
  stale-client detection (client generated from an older spec than the one
  served).

### Conventions step (content of `references/conventions.md`)

Settled once per project when the spec is created, revisited only on
purpose. For each item the skill proposes a default, the user decides:
- **Versioning — mandatory.** Some scheme must exist; which one is the user's
  choice: URL path (`/v2/...`, `/<area>/2`), media type, custom header,
  separate spec file per version, or other. The skill refuses to proceed with
  a breaking change while no scheme is recorded.
- **Error schema — one for the whole service.** New specs: propose RFC 9457
  Problem Details (`application/problem+json`; `type`, `title`, `status`,
  `detail`, `instance`; standard since 2023, obsoletes RFC 7807, built into
  Spring Boot, ASP.NET Core and others). Existing specs: keep the project's
  schema, but its essential fields (e.g. `status`, `message`) must be listed
  in `required`, otherwise generated clients type every field as optional.
- **Success envelope — one or none.** Either bare resources, or one shared
  wrapper (e.g. for `ok`/acknowledgement responses). Two coexisting wrappers
  are a finding.
- **Auth**: `securitySchemes`, global vs per-operation `security`, which paths
  are public.
- **Servers and URL structure**: base paths per environment, naming style of
  paths and fields.
- **Common request/response elements**: pagination, sorting, filtering, ids,
  dates (format), nullable vs optional policy.

Where they are recorded: a fixed path in the server repo,
`docs/fp-api-contract/api-conventions.md`, including the spec source (path or
URL, static or server-generated), the generate command and the client
mapping. The skill reads it at discovery and creates it in the conventions
step. Audit reports live in the same folder (see *Audit mode*), so one
folder holds everything the skill writes.

### Change mode

1. **Spec first.** Edit the spec before server code. If code was already
   changed, write the spec change now, before anything else.
2. **Classify the change**: compatible (new optional response field, new
   endpoint, new optional param) or breaking (removed/renamed field or path,
   type change, optional→required in a request, required→optional or
   nullable in a response, new required param, changed status codes or error
   shape). Breaking: propose a new version using the **recorded** scheme, or
   an additive alternative; do not change the current version in place
   unless the user states every client is updated in the same release.
3. **Check conventions** for the touched parts.
4. **Regenerate** with the project's script. Never hand-edit generated code.
5. **Implement / adjust server code.** Generated models: use them.
   Hand-written DTOs: compare field by field with the spec.
6. **Cross-read the touched endpoint(s)** with the drift checklist (skipped
   for server-generated specs).
7. **HTTP tests**: add/update tests for the touched endpoint(s): one success
   case and at least one error case, assertions derived from the schema. Ask
   the user to start the server if needed, run, report. No httpyac: offer to
   add a first `.http` file; otherwise say the check was cross-reading only.
8. **Hand-off**: changed generated folders/packages, the clients that use
   them, the exact copy/publish commands (dry run first, e.g. `rsync -n`).
   Do not run them. Remind that the UI check is manual.

### Audit mode

1. Discovery (and conventions check).
2. Two inventories: spec operations (method + path including base path) and
   server routes as registered. Server-generated spec: replace with a
   stale-client check and HTTP test coverage report.
3. Match them; apply the drift checklist to every matched pair.
4. Findings grouped by severity:
   - **Breaks clients now**: operation in spec but not in server (or the
     reverse, if a client calls it), path/method mismatch, required field not
     sent, type mismatch, error not in the service's error schema.
   - **Will break later / misleads**: undocumented status codes, fields sent
     but not documented, generated code older than the spec, missing
     `required` lists.
   - **Convention**: competing success envelopes, missing versioning scheme,
     missing auth declaration.
   Each finding: spec location (`file:line`), code location (`file:line`),
   what differs, proposed fix side (**spec** or **code**) with the reason.
   Default heuristic: behaviour that clients in production rely on wins, so
   the spec is fixed; a code path contradicting an intentional documented
   contract is fixed in code. The user decides per finding; nothing changes
   until they do.
5. Write the report to `docs/fp-api-contract/api-contract-audit-YYYY-MM-DD.md`
   in the server repo; summary in chat. Earlier reports in the same folder
   are kept as history.
6. Offer to fix approved findings through change mode, one area at a time.

### Client audit (run in a client repo)

1. **Spec source**: path (e.g. the server repo checked out next to it) or
   URL. Recorded in the client repo's `docs/fp-api-contract/api-conventions.md`
   (spec source only; conventions belong to the server). If the client code is
   generated, switch to a **stale-client check**: compare the spec the code
   was generated from (generator metadata, spec copy, `info.version`) with the
   current one, and list what regeneration would change. Stop there.
2. **Inventory of calls**: every HTTP call the client makes (method, path
   template, params, body), and the types it uses for requests and responses.
   Calls built dynamically: report them as "could not resolve", do not guess.
3. Match calls to spec operations; apply the client-side drift checklist.
4. Findings, same severity groups as the server audit:
   - **Breaks now**: call to an operation not in the spec, wrong method or
     path, missing required param or body field, wrong type, a response field
     read that the spec does not define, a required response field typed as
     optional (or the reverse, a nullable field used without a check).
   - **Will break later / misleads**: documented error statuses not handled,
     error body not parsed with the service's error schema, hard-coded base
     URL that bypasses `servers`, version not sent as the recorded scheme
     requires.
   - **Coverage**: spec operations the client never calls (informational).
   Fix side is usually the **client**; when the client matches real server
   behaviour but not the spec, the finding is a spec-vs-server drift: say so
   and suggest a server audit.
5. Report to `docs/fp-api-contract/api-contract-client-audit-YYYY-MM-DD.md`
   in the client repo; summary in chat.
6. Offer to fix approved findings in the client code. HTTP tests do not apply
   here (they test the server); the user verifies in the UI.

### Drift checklist (content of `references/drift-checklist.md`)

Per operation: method and path (base path from `servers`, path param names);
query/path/header params (name, required, type); request body schema and
content type; every status the code can return vs the documented ones;
response schema per status (names, types, required, nullable, enums, array
vs object); errors use the service's error schema; auth middleware vs
`security`; response content type.

Client side, per call: method and path template (base URL vs `servers`);
params and body sent vs required/optional in the spec; request/response types
vs schemas (names, types, required, nullable, enums); response fields read vs
defined; error statuses handled and error body parsing; auth header sent where
`security` requires it; version sent per the recorded scheme.

### Hygiene rules in the skill

- Never put real credentials in `.http` files; use env file variables. When
  creating an example env file use `"secret"` as the password placeholder.
  Never stage the real env file; check it is gitignored and warn if not.
- Do not paste response bodies with personal data into reports; cite field
  names, not values.

### Repo integration (per `AGENTS.md`)

README Skills table + section + symlink loop; `plugin.json` description and
keywords. No private project names anywhere in the skill, README or this doc.

## Left to the builder

- Wording and length of `SKILL.md` (comparable to `fp-idd`, well under 200
  lines; detail in `references/`).
- Description/trigger phrasing: must fire on "add/change an endpoint", "the
  client doesn't match the API", "check the OpenAPI spec against the code",
  "audit the API contract", "check this client against the spec".
- Go stack hints are generic (not verified against a real Go project).
