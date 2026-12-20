# httpyac assertions from the spec

Load in change mode step 7, when writing or running HTTP tests for touched
operations. The goal is a test that fails when the server breaks the
contract, not one that only checks the status code.

## What to write

Per touched operation:
- **One success request**, with realistic params and body.
- **At least one error request** (missing required field, unknown id,
  missing auth): whichever documented error is cheapest to trigger.

Per response, assertions derived from the spec:
- Status equals the documented one.
- Content type matches (`application/json`, `application/problem+json`).
- Every field in `required` is present (`!== undefined`).
- Types: `typeof x === 'string'|'number'|'boolean'`, `Array.isArray(x)`;
  formats where cheap (date-time parses, uuid pattern).
- Enums: value is one of the listed ones.
- Nullable: `null` accepted only where the spec allows it.
- Arrays: assert on the first element when not empty.
- Error responses: body has the error schema's required fields.

Do not assert on data values that depend on the database, except ids the
test itself created.

## Style and placement

- Existing `.http` files: copy their style and folder layout. Two common
  styles: script blocks (`> {% client.test(...); client.assert(...) %}`)
  and httpyac's one-line `?? status == 200` assertions.
- No tests yet: propose a location (e.g. `tests/<area>/<operation>.http`)
  and ask before creating it.
- Separate requests with `###` plus a one-line description.

```http
### Get one item
GET {{host}}{{baseUrl}}/items/{{itemId}}
Authorization: Bearer {{token}}

> {%
  client.test("Item matches schema", function() {
    client.assert(response.status === 200, "status 200");
    const b = response.body;
    client.assert(typeof b.id === "number", "id is number");
    client.assert(typeof b.name === "string", "name is required string");
  });
%}
```

## Env file and credentials

- Host, base path, tokens and credentials come from variables
  (`{{host}}`, `{{baseUrl}}`, `{{login}}`, `{{password}}`), defined in the
  env file the project already uses (`http-client.env.json`, `.env`,
  `.httpyac.json`).
- Never write real credentials into `.http` files or reports.
- Creating an example env file: use `"secret"` as the password placeholder.
- Check the real env file is gitignored (`git check-ignore -v <file>`); warn
  if not. Never stage it.

## Running

Use the project's script if it has one (e.g. `npm run test:http`).
Otherwise: `npx httpyac send <file>.http -e <env> -a` (`-a` runs every
request in the file). Ask which environment to use; never run against a
non-local one (shared, staging, production) without explicit confirmation.
The server must be running with usable data: ask the user to start it, do
not start it yourself unless asked. Report each failing assertion with its
operation and the contract rule it checks.
