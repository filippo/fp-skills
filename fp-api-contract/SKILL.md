---
name: fp-api-contract
description: Use when adding or changing an API endpoint described by an OpenAPI spec, when a client no longer matches the API it calls, when checking an OpenAPI spec against the server code, when auditing an API contract, or when checking client code (generated or hand-written) against a spec. Works with hand-written specs, specs served by the server at a URL, and clients in separate repositories.
---

# API contract: keep the OpenAPI spec, the server and its clients in sync

The spec is the contract. Clients are built from it, generated or by hand,
often in other repositories, so when the server drifts from the spec the bug
shows up late, in a client that is faithful to a contract nobody honours any
more. This skill catches drift before it reaches a client.

**Core principle: every change goes through the spec first.** Code that
changes before the spec is drift being created.

Nothing here is fixed by the skill: spec location, versioning scheme, error
schema and layout are discovered or asked. The one fixed place is
`docs/fp-api-contract/` in the repo being checked, where the skill keeps
`api-conventions.md` and its audit reports.

## Discovery

Always first. State what you found before acting; ask for what you did not
find. Never proceed on a guess.

1. **Which side.** Server (registers routes) or client (calls an API). Both
   (a backend-for-frontend, a server calling another API): ask which
   contract is being checked. Client: do steps 2-4 only, then go to
   *Client audit*.
2. **Recorded conventions**: read `docs/fp-api-contract/api-conventions.md`
   if it exists. It names the spec source, versioning, error schema, the
   generate command and the client mapping.
3. **Spec source.** Look in `openapi/*.yaml|json`, `openapi.yaml|json`,
   `docs/openapi.*`, `api/*.yaml`, `swagger.*`. Not found: ask for a path or
   a URL. For a URL, ask (or infer from the server code) whether it is a
   static file or a spec the server generates; then see *Server-generated
   spec*. URL unreachable or behind auth: say so, ask for a path, and stop:
   no partial audit without a spec.
4. **Shared files** reached via `$ref`; resolve them before any check.
5. **Generate script** (package scripts, Makefile, shell) and its output.
6. **Routes and DTOs**: how the server registers routes (and router
   prefixes), whether DTOs come from generated code or are hand-written.
7. **HTTP tests** (`*.http`, a script running httpyac) and their env file.
8. **Clients** of each generated area: the mapping in `api-conventions.md`,
   else look for the generated output in sibling directories. Not found: ask
   and offer to record the answer.

No `api-conventions.md` on a server: before a change, run the conventions
step with `references/conventions.md` (load it now), then start change mode.
In a server audit, report "conventions not recorded" as a finding and carry
on. Client repos have no conventions step (see *Client audit*).

A step with nothing to work on (no generate script, no HTTP tests, no
clients) is skipped and named as skipped in the hand-off or report.

## Change mode

Default whenever an endpoint is added or changed on a server.

1. **Spec first.** Edit the spec before server code. If code already
   changed, write the spec change now, before anything else. If the touched
   operations already drift (spec and code disagree on what you are about
   to change), report the drift first and ask which side is the baseline;
   other drift found on the way is reported in the hand-off, not fixed.
2. **Classify the change** (see *Compatibility*). Breaking: propose the
   recorded versioning scheme or an additive alternative before editing.
3. **Check conventions** for the touched parts against
   `api-conventions.md` (details in `references/conventions.md`).
4. **Regenerate** with the project's script. Never hand-edit generated code.
5. **Server code.** Generated models: use them. Hand-written DTOs: compare
   field by field with the spec. Run the project's build or type check.
6. **Cross-read the touched operations** with `references/drift-checklist.md`
   (load it now). Skipped for a server-generated spec; say so.
7. **HTTP tests.** Load `references/httpyac-assertions.md`. Add or update
   one success and at least one error case per touched operation, with
   assertions derived from the schema. Ask which environment to run against
   and never target a non-local one without explicit confirmation; ask the
   user to start the server if needed, run, report. No httpyac in the project: offer a first `.http`
   file; if declined, say the check was cross-reading only.
8. **Hand-off.** List the changed generated folders or packages, the
   clients that use them, and the exact copy or publish commands, dry run
   first (e.g. `rsync -n`). Do not run them. The UI check is manual.

## Compatibility

- **Compatible:** new endpoint, new optional request param or field, new
  response field, new documented status that clients may ignore.
- **Breaking:** removed or renamed path, field or param; type or format
  change; optional→required in a request; required→optional or nullable in
  a response; new required param; new enum value in a response; tighter
  request constraint (`maxLength`, `pattern`, enum value removed); changed
  or removed status codes; changed error shape; changed auth.

Breaking change: use the versioning scheme in `api-conventions.md` (new
version, old one kept), or find an additive alternative (add the new field,
deprecate the old). Change the current version in place only if the user
states that every client is updated in the same release. **No versioning
scheme recorded: stop**, run the conventions step, then continue.

## Server audit

On request, for a whole service that may already have drifted.

1. Discovery. Load `references/drift-checklist.md`, and
   `references/conventions.md` for its Audit flags only: do not run the
   conventions step during an audit.
2. Two inventories: spec operations (method + full path: `servers` base path
   + path) and server routes as registered (router prefixes + route path).
3. Match them, then apply the server-side checklist to every matched pair.
4. Findings, grouped:
   - **Breaks clients now**: operation in spec but not served, method or path
     mismatch, required field not sent, type mismatch, error not in the
     service's error schema.
   - **Will break later / misleads**: undocumented statuses or routes, fields
     sent but not documented, generated code older than the spec, essential
     fields missing from `required`.
   - **Convention**: conventions not recorded, no versioning scheme, and
     the Audit flags of `references/conventions.md`.
5. Each finding: spec `file:line`, code `file:line`, what differs, proposed
   fix side (**spec** or **code**) and why. Default: behaviour that clients
   in production rely on wins, so fix the spec; code contradicting an
   intentional documented contract is fixed in code. The user decides per
   finding; change nothing until they do.
6. Write `docs/fp-api-contract/api-contract-audit-YYYY-MM-DD.md`, keep
   earlier reports, summarise in chat. Offer to fix approved findings
   through change mode, one area at a time.

## Client audit

Run in a client repo, with a spec given as path or URL. Once the spec has
been read, record its source under `## Spec source` in the client's
`docs/fp-api-contract/api-conventions.md` (create the file with that one
section if missing). In a repo that is also a server, record upstream specs
under `## Upstream specs` instead, never over its own `## Spec source`.
Conventions belong to the server that owns the spec: do not load
`references/conventions.md` and do not report missing conventions here;
take versioning and error expectations from the upstream spec itself.

1. **Generated or hand-written.** Generated if the code carries generator
   markers (`.openapi-generator/`, "do not edit" headers, a generator
   config or script). Generated: stale-client check only. Compare the spec
   it was generated from (generator metadata, spec copy, `info.version`)
   with the current one and list what regeneration would change. Stop.
2. **Hand-written client**: inventory every HTTP call (method, path
   template, params, body) and the request and response types it uses.
   Calls built dynamically: resolve them only when the possible values are
   literals visible in the code (a route table); otherwise report "could
   not resolve", do not guess.
3. Match calls to operations; apply the client-side checklist in
   `references/drift-checklist.md`.
4. Findings, grouped:
   - **Breaks now**: call to an operation not in the spec, wrong method or
     path, required param or field not sent, wrong type, response field read
     but not defined, nullable field used without a check.
   - **Will break later / misleads**: documented error statuses not handled,
     error body not read with the error schema, hard-coded base URL
     bypassing `servers`, version not sent as the scheme requires.
   - **Coverage** (informational): operations the client never calls.
5. Fix side is usually the client. If the client matches what the server
   really does but not the spec, it is spec-vs-server drift: say so and
   suggest a server audit.
6. Write `docs/fp-api-contract/api-contract-client-audit-YYYY-MM-DD.md`,
   summarise in chat, offer to fix approved findings. No HTTP tests here:
   they test the server; the user verifies in the UI.

## Server-generated spec

The code is the source of truth, so skip spec-vs-server cross-reading in
every mode and say so. URL unreachable here means "ask the user to start the
server", not "ask for a path". In change mode, step 1 becomes: save the
served spec now (the before snapshot), then edit the code or annotations
that produce it. Still do: classify changes by diffing the served spec
before and after, check conventions on the served spec, HTTP tests for
touched operations, the client hand-off, and stale-client detection.

## Hygiene

- No real credentials in `.http` files: use variables from the env file.
  An example env file uses `"secret"` as the password placeholder.
- Never stage the real env file; check it is gitignored and warn if not.
- Record spec URLs without credentials (strip tokens and user:password).
- Reports and chat cite field names and locations, never response values
  that may hold personal data or secrets.
