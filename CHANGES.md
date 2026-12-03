## Unreleased

First release.

### The REST API

- `cloudflare-api` covers the whole Cloudflare REST API: 144 areas and
  3,687 operations, generated from Cloudflare's OpenAPI specification,
  with their documentation. No operation is skipped. Decoding is lenient,
  like that of Cloudflare's Go SDK, and `gen/overrides.json` corrects the
  specification where the live API differs from it.
- Request bodies in `multipart/form-data` and
  `application/x-www-form-urlencoded` are typed records of text, JSON and
  file parts. They cover 31 operations, such as Worker script uploads,
  Images uploads and DNS imports.
- Types are precise wherever the specification allows. This includes
  recursive types, such as a filter tree or a trace with sub-steps, with
  mutually recursive ones as recursive modules; arrays declared through
  `allOf`, such as a Worker's bindings; schemas with no `type` but an
  enum, a length or a string example; and request bodies whose `oneOf`
  only says which members are required. What remains `Jsont.json` is
  free-form in the specification, such as metadata, user data and
  results it leaves untyped, plus the `Other` case of unions.
- Dates and times are Ptime values: `date-time` members and parameters
  are `Ptime.t`, and `date` ones `Ptime.date`. That is 2,308 members and
  625 operation parameters. In JSON, they are RFC 3339 strings with any
  offset, and are encoded in UTC (`Cloudflare_runtime.date_time`). Their
  members are options even when required: `null`, absent and `""` are
  `None`. Checked live on DNS records' `modified_on`.
- Integers that an OCaml `int` cannot hold under wasm_of_ocaml (31 bits)
  or js_of_ocaml (32 bits) have their own types. The 7 `uint32` members,
  such as `cloudflare_asn`, are `Openapi_runtime.Uint32.t`, a private
  `int64`. `int64` members are read from JSON numbers or decimal strings
  (`Cloudflare_runtime.int64`).
- Every record type has a `make` function, with optional arguments for
  the members that may be absent. Required members that the server sets
  default to their zero value. Path parameters come first, in the order
  of the path.
- An operation that reuses another's body or response schema gets a
  module named after it, such as `Update_body`, as an alias. The
  alternatives of untagged unions are named after their title
  (`Text_to_image`), after a member only they have (`With_value`), or
  after their members when no other alternative has the same ones
  (`With_mode_and_region`).
- List items and map values that may be `null` are options, such as
  `string option list`, in 86 places.
- To send `null`, an optional member of a request type that may be
  `null`, and that the server does not set, is an `'a option option`.
  `Some None` sends `null`, for example to clear a DNS record's comment,
  `None` leaves the member out, and a value read is sent back as it was.
  `make` takes `?x:'a option`. Types that only appear in responses are
  plain options.
- A `DELETE` whose result the specification declares as an object
  without members returns `unit`, in about 75 operations: checked live,
  KV, D1, Queues and R2 return `null` or `{}` there. Other methods keep a
  JSON value, since some return data that the specification does not
  declare: setting an R2 bucket lock returns its rules.
- Spectrum's list of apps is a page of `App_config` or
  `Paygo_app_config` items.

### Running requests

- The generator, the runtime and the runners are a separate project,
  [openapi-gen](https://github.com/ocaml-sdks/openapi-gen), which works
  with any OpenAPI specification, 3.0 or 3.1. It was also tried on
  Anthropic's and GitHub's. Its packages are `openapi-gen`,
  `openapi-runtime`, `openapi-lwt` with the backends `openapi-lwt-curl`,
  `openapi-lwt-cohttp` and `openapi-lwt-js`, `openapi-eio` and
  `openapi-async`. The backends replace the packages
  `cloudflare-api-lwt-curl` and so on.
- `Cloudflare_runtime` is `Openapi_runtime` with Cloudflare's base URL,
  envelope, credentials, settings and logs. `Cloudflare_lwt`,
  `Cloudflare_eio` and `Cloudflare_async` run operations with Lwt, Eio
  and Async. They are instances of openapi-gen's runners, such as
  `Openapi_lwt.Make (Cloudflare_runtime.Api)`, with the same interfaces.
  Lwt runs natively, with libcurl or cohttp, and in Workers, with
  `fetch`.
- The runners retry with backoff, time requests out, follow pages, and
  stream request and response bodies. A streamed body may take any time
  while it moves. One that stalls, or that is left unread, is aborted and
  its connection released: a body is never cut short silently.
- Pagination follows each operation's own parameters, recorded by the
  generator: cursor, page token, page number or offset. It reads every
  shape of `result_info`: `cursor`, `cursors.after`, `next_cursor` and
  `next_page_token`. It also handles backward paging
  (`paging.backward`), integer cursors, and lists paginated by the `Link`
  header (`Link_page`), whether the body is the list or an object holding
  it, and whether there are one or several `Link` headers. Operations paged in their request body raise an error rather than
  return only the first page.
- Retries follow the API's rules (`Cloudflare_runtime.Api.retry_rules`).
  As in Cloudflare's SDKs, 409 is retried, and requests are retried
  whatever their method. Calls take `?idempotent`: with
  `~idempotent:false`, a request is not retried after a failure that may
  have been performed. `Retry-After`, as a number of seconds or an HTTP
  date, and `retry-after-ms` are waited for exactly, up to
  `max_retry_after` (60 s). Beyond that, the request fails at once.
- A rate-limited request fails with `Rate_limited`, which wraps the `Api`
  error, with the server's delay and the `cf-ray` header.
- The Eio runner and the cohttp backend read the response while they
  write the request body. A server's early answer, such as a 401 to a
  large upload, is reported as such rather than as a broken pipe, and is
  not retried. A response body cut short is a transport error with every
  runner.
- Redirects are followed, to `http` and `https` URLs only, and logged
  (`Log.Redirect`). `?follow_redirects` turns this off. libcurl is
  limited to HTTP and HTTPS.
- Errors are `Cloudflare_runtime.Error`, also available as
  `Cloudflare_lwt.Error`, `Cloudflare_eio.Error` and
  `Cloudflare_async.Error`. Uncaught, it prints as `API error: ...`. Error
  bodies of the forms `{"success": false, "error": "..."}`,
  `{"error": {"type", "message"}}` (the `Status` case, with `code`,
  `param` and `details`) and FastAPI's `{"detail": ...}` are decoded.
  Decoding errors are one line.
- A **client** (`Client` in each runner) holds credentials, base URL,
  timeout, retry policy, logger, `User-Agent` and its own pacing.
  `Client.from_env` reads `CLOUDFLARE_API_TOKEN`, or `CLOUDFLARE_API_KEY`
  and `CLOUDFLARE_EMAIL`, or `CLOUDFLARE_API_USER_SERVICE_KEY`, and
  `CLOUDFLARE_BASE_URL`.
- Credentials are `Token`, `Headers`, `Cloudflare_runtime.key ~email
  ~key` for the legacy global key, or `service_key` for user service
  keys. `Headers` replace the default credential headers.
- Requests are logged with `~log`, or with `CLOUDFLARE_LOG=debug` or
  `info`. `Log.Response` includes the rate-limit headers. Secrets in
  query parameters are replaced in log events (`Api.log_redact`).
- Runners also have `exchange`, `sleep` and `now`.
  `Openapi_runtime.Sse` parses server-sent events, which Workers AI's
  streams use. Multipart boundaries start with `ocaml-openapi-`. Uploads
  whose source fails, or has the wrong length, fail at once.

### Services

- `cloudflare-services` gives KV, R2, D1, Queues and Workers AI one
  interface each. They are implemented over the REST API for every
  runner, with the same names everywhere: `Cloudflare_services_lwt.Kv`
  (package `cloudflare-services-lwt`), `Cloudflare_services_eio.Kv` and
  `Cloudflare_services_async.Kv`. They are also implemented over Worker
  bindings, as `Cloudflare_worker.Kv`, and likewise for `R2`, `D1`,
  `Queues` and `Ai`. The REST services take a runner's client, whose
  settings apply to every request, streams included.
- The KV and Queues implementations have JSON helpers: `get_json`,
  `put_json`, `fold_keys`, `send_json` and `send_batch_json`
  (`Cloudflare_kv.Ext`, `Cloudflare_queues.Producer_ext`).
  `Cloudflare_queues.json` decodes a received message.
- The REST implementations expose their client, their identifiers and
  the operations they run, such as `Kv.get_op`, `D1.query_op` and
  `Queues.send_op`, to drop down to the generated API. Each service has
  one signature for every runner, such as `Cloudflare_services_rest.Kv.S`.
- R2 through the binding: multipart uploads, ranged and conditional
  reads, writes with checksums and preconditions, and full object
  details (`head_object`, `get_object`, `put_object`, `Multipart`).
- Workers AI: typed models for text generation and embeddings, any model
  as JSON, binary outputs, and streamed text, with a function to stop it
  early.
- Streams can be given up on. `Cloudflare_services_lwt.R2.get_stream`
  returns the download, with its `close` function. `stream_text` returns
  a function that stops it: through the binding, it cancels the model's
  stream. In Eio Workers, the JavaScript streams of REST R2 downloads
  close their download when cancelled.

### Workers

- `cloudflare-worker` writes Workers in OCaml, compiled with js_of_ocaml
  or wasm_of_ocaml:
  - handlers for `fetch`, `scheduled`, `queue`, `email` and `tail` events,
    requests, responses, streams, the Cache API and WebSockets;
  - Durable Objects implemented in OCaml, with storage, SQL, alarms and
    hibernating WebSockets; Workflows; Containers;
  - RPC: typed methods shared by callers and implementations, service
    bindings, and typed calls to TypeScript Workers, generated from their
    sources;
  - HTMLRewriter, email (receiving, forwarding, replying and sending,
    checked on Cloudflare's edge), tail Workers, Analytics Engine and rate
    limiting;
  - TCP sockets (`cloudflare-worker.socket`), with TLS and STARTTLS.
    Hyperdrive's `connect` returns one.
- `Cloudflare_worker.Websocket.send_json` and `Websocket.json`. Errors of
  `Request.json` and `Cloudflare_runtime.decode_json` are one line, with
  the path of the bad value, such as `Expected string but found number
  (at .notes[1].title)`, fit for a 400 response.
- Bindings generated from the Workers runtime's TypeScript declarations,
  by `cloudflare-gen-workers`: Vectorize, Hyperdrive, Workflows, Secrets
  Store, Images, Browser Rendering, Workers for Platforms, AI Search,
  Media, Stream, Artifacts, Agent Memory, Analytics Engine SQL,
  Pipelines, Containers and more. They are `Cloudflare_worker_bindings.Vectorize`
  and so on, in `cloudflare-worker.bindings`. Every module that the
  packages install has a `Cloudflare_` prefix.
- `cloudflare-worker.eio` writes Workers and Durable Objects in direct
  style, with Eio: handlers, bindings, REST services including R2
  streams, streams, TCP sockets, WebSockets, the Cache API, RPC, service
  bindings and AI streaming. It has the same JSON helpers as the Lwt
  library. JSON decoding errors carry no ANSI escapes, which jsont adds
  when it believes it writes to a terminal, as under js_of_ocaml.
  `cloudflare-worker.eio.flow` turns streams and sockets into Eio flows.
  `cloudflare-worker.eio.bindings` has the generated bindings,
  HTMLRewriter, Workflows, email, tail Workers and rate limiting in direct
  style, such as `Cloudflare_worker_eio_bindings.Vectorize`.
- `worker-bundle` turns compiled OCaml into a Worker. `cloudflare-gen-env
  --wrangler` generates a Worker's typed environment from its wrangler
  configuration, in the Worker's own project: its TypeScript extractor
  and `bindings.json` are built in.
- Examples: `notes`, a JSON API on D1, KV, R2 and a queue; `notes_eio`,
  the same with Eio; `chat_room`, a Durable Object with WebSockets.

### Tools

- `cloudflare-gen`: the generators, used by `gen/gen-api.sh` and
  `gen/gen-workers.sh`, and `cloudflare-gen-env`.
