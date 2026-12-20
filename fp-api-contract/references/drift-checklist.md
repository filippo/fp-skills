# Drift checklist

Load when comparing a spec with server or client code: change mode step 6,
server audit, client audit. Report only differences that change what a
client sends, receives or can rely on; ignore descriptions, examples and
ordering.

## Server side

Per operation, spec vs code:
- Method and full path (see *Base paths*); path parameter names and order.
- Query, path and header params: name, `required`, type, format, enum.
- Request body: content type, schema, required fields, what the code
  actually reads and validates.
- Statuses: every status the code can return (explicit, from thrown errors,
  from middleware: auth, validation, not found) vs the documented ones.
- Response body per status: field names, types, formats, `required`
  (fields always sent), nullable (fields that can be `null`), enums, array
  vs single object, wrapper if the conventions define one.
- Errors: every 4xx/5xx body uses the service's error schema.
- Auth: middleware or guards on the route vs `security` on the operation.
- Response content type.

## Client side

Per call, code vs spec:
- Method and path template; base URL vs `servers` (hard-coded hosts).
- Params and body sent vs `required`/optional; names and types.
- Request and response types vs schemas: names, types, `required`,
  nullable, enums.
- Response fields read vs fields defined; nullable fields used without a
  check.
- Error statuses handled vs documented; error body read with the error
  schema.
- Auth header sent where `security` requires it.
- Version sent as the recorded scheme requires (path, header, media type).

## Resolving the spec

- Follow every `$ref`: local (`#/components/...`), relative file
  (`common.yaml#/components/schemas/X`), remote URL. A schema reached
  through a `$ref` is defined, not missing.
- Merge `allOf`; treat `oneOf`/`anyOf` as "one of these shapes".
- Nullable: OpenAPI 3.0 `nullable: true`; 3.1 `type: [X, "null"]`.
- Missing `required` list: every field is optional to a generated client.
  Report it when the code always sends the field.

## Base paths

Match on full paths. Spec: path of the chosen `servers` URL + operation
path. Code: every router prefix on the way (`app.use('/api', router)`,
`router.Group("/v1")`, `@Controller('items')`, a reverse proxy rule if the
user names one) + route path. Normalise parameter syntax (`:id`, `{id}`,
`<id>`) before comparing. After combining, a difference in only a prefix is a
finding (clients built from the spec get 404), unless the user names a proxy
that adds or strips it; in doubt, ask. Several `servers` with different base
paths: ask which one the clients use.

## Stack hints

Where routes and calls live. Generic, not exhaustive: confirm in the code.

- **Express / restify**: `app.get|post(...)`, `router.<method>(...)`,
  prefixes in `app.use(prefix, router)`; status via `res.status(n)`,
  `res.send(n, body)`, `next(err)` plus the error handler.
- **Fastify**: `fastify.<method>`, `fastify.route({...})`, `prefix` in
  `register`; route `schema` may already validate.
- **NestJS**: `@Controller(prefix)`, `@Get()/@Post()...`, DTO classes,
  exception filters for the error shape, global prefix in `main.ts`.
- **Hono**: `app.<method>`, `app.route(prefix, sub)`, `basePath`.
- **Go** (generic, not verified on a real project): `http.HandleFunc`,
  `mux.Handle("GET /items/{id}", ...)` (Go 1.22+), chi `r.Route`/`r.Get`,
  gin `r.Group`/`r.GET`, echo `e.Group`/`e.GET`; response structs and
  their `json:"name,omitempty"` tags decide field names and optionality.
- **Clients**: `fetch(...)`, axios `axios.<method>` or an instance with
  `baseURL`, ky, Angular `HttpClient.get<T>(...)`, Go `http.NewRequest` +
  `json.Decoder`; look for a shared wrapper that builds URLs and handles
  errors once.
- **Fallback**: search for HTTP method names next to path literals, and for
  the path segments of each spec operation.
