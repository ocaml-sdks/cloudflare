## Unreleased

First release.

### The REST API

- `cloudflare-api`: the whole Cloudflare REST API (144 areas, 3,686
  operations), generated from Cloudflare's OpenAPI specification. The
  documentation is converted from it; decoding is lenient, like the
  official Go SDK's; `gen/overrides.json` corrects the spec where the live API
  differs.
- `multipart/form-data` and `application/x-www-form-urlencoded` request
  bodies, as typed records of text, JSON and file parts: Worker script
  uploads, Images uploads, DNS imports, … (31 more operations, none
  skipped now).
- Types where the spec allows: recursive types (a filter tree, a trace
  with sub-steps; mutually recursive ones as recursive modules), arrays
  declared through `allOf` (a Worker's bindings), schemas with no `type`
  but an enum, a length or a string example, and request bodies whose
  `oneOf` only says which members are required. What remains `Jsont.json`
  is free-form in the spec (metadata, user data, results it leaves
  untyped), plus the `Other` fallback of unions.
- Dates and times are Ptime values: `date-time` members and parameters
  are `Ptime.t`, `date` ones `Ptime.date` (2,308 members, 625 operation
  parameters), RFC 3339 strings in JSON with any offset, encoded in UTC
  (`Cloudflare_runtime.date_time`, from openapi-runtime). Their members
  are options even when required (`null`, absent and `""` are `None`;
  1,187 were plain strings). Checked live on DNS records' `modified_on`.
- Integers that an OCaml `int` does not hold with wasm_of_ocaml (31
  bits) or js_of_ocaml (32): `uint32` members are
  `Openapi_runtime.Uint32.t` (a private `int64`: `cloudflare_asn`,
  `version`, `error_code`, 7 members), and `int64` ones are read leniently
  (JSON numbers or decimal strings, `Cloudflare_runtime.int64`).
- Every record type has a `make` constructor (optional arguments for the
  members that may be absent; required members the server sets default to
  their zero value). Path parameters come first, in the order of the path.
  An operation reusing another's body or response schema gets a module
  named after it (`Update_body`, an alias). Untagged union alternatives are
  named after their title (`Text_to_image`), after a member only they
  have (`With_value`), or after their members if no other alternative has
  the same ones (`With_mode_and_region`), rather than numbered.
- The Eio Worker library has the same helpers (`Kv.get_json`,
  `Queues.send_json`, `Websocket.send_json`, ...). JSON decoding errors
  carry no ANSI escapes (jsont styles them when it believes it writes to
  a terminal, as under js_of_ocaml). Example `notes_eio`.
- `Cloudflare_worker.Websocket.send_json` and `Websocket.json`;
  `Request.json` errors (and `Cloudflare_runtime.decode_json`'s) are one
  line, with the path of the bad value (`Expected string but found number
  (at .notes[1].title)`), fit for a 400 response. Example `chat_room`.
- The generator, the runtime and the runners are
  [openapi-gen](https://github.com/ocaml-sdks/openapi-gen), for any OpenAPI
  specification (3.0 and 3.1; tried on Anthropic's and GitHub's):
  packages `openapi-gen`, `openapi-runtime`, `openapi-lwt` (with
  `openapi-lwt-curl`, `openapi-lwt-cohttp`, `openapi-lwt-js`, which replace
  `cloudflare-api-lwt-curl`, ...), `openapi-eio` and `openapi-async`.
  `Cloudflare_runtime` is `Openapi_runtime` with Cloudflare's base URL,
  envelope, credentials, settings and logs; `Cloudflare_lwt`,
  `Cloudflare_eio` and `Cloudflare_async` are the runners' instances for
  Cloudflare's API (`Openapi_lwt.Make (Cloudflare_runtime.Api)`), with the
  same interfaces. Credentials are `Token`, `Headers`, or
  `Cloudflare_runtime.key ~email ~key` and `service_key` (the legacy global
  key and user service keys, as headers). An uncaught error prints as
  `API error: ...` (it is `Openapi_runner.Error`, the same exception as
  `Cloudflare_lwt.Error`). Errors have a `Status` case for
  error bodies of the form `{"error": {"type", "message"}}`.
  `Openapi_runtime.Sse` parses server-sent events (Workers AI's streams
  use it). Decoding errors of responses are one line. Spectrum's app
  list is a page of `App_config` or `Paygo_app_config` items (it was one
  list or the other, decoded as the first).
- List items and map values that may be `null` are `option`s (86 places
  in the Cloudflare API, e.g. `string option list`).
- Pages: backward paging (`paging.backward`), integer cursors, and lists
  paginated by the `Link` header (`Link_page`), whether the body is the
  list or an object holding it. Code building `paging` records field by
  field needs `backward`; code matching every kind of response needs
  `Link_page`.
- Errors decode more bodies (`{"success": false, "error": "..."}`,
  FastAPI's `{"detail": ...}`). Credential headers (`Headers`) replace the
  default ones instead of being sent twice.
- The KV and Queues instances (binding and REST) have JSON helpers
  directly: `get_json`, `put_json`, `fold_keys`, `send_json`,
  `send_batch_json` (`Cloudflare_kv.Ext`, `Cloudflare_queues.Producer_ext`),
  and `Cloudflare_queues.json` decodes a received message. Example
  `notes`: a JSON API on D1, KV, R2 and a queue.
- Sending `null`: in types sent in requests, an optional member that may
  be `null` (and that the server does not set) is `'a option option`:
  `Some None` is `null` (e.g. clearing a DNS record's comment), `None`
  leaves it out, and a value read is sent back as it was. `make` takes
  `?x:'a option`. Response-only types are unchanged.
- A DELETE whose result the spec declares as an object without members
  returns `unit` (about 75 operations): checked live, KV, D1, Queues and
  R2 return `null` or `{}`. Other methods keep a JSON value, since some
  return data the spec does not declare (setting an R2 bucket lock returns
  its rules).
- Runners: `cloudflare-api-lwt`, with curl or cohttp backends natively and
  a `fetch` one in Workers; `cloudflare-api-eio`; `cloudflare-api-async`.
  Retries with backoff, timeouts, pagination, and streamed request and
  response bodies, with idle timeouts: a body may take any time while it
  moves, and one that stalls or is left unread is aborted (its connection
  and thread released), never cut short silently.
- Pagination follows each operation's own parameters (cursor, page token,
  page number or offset, recorded by the generator) and every
  `result_info` shape (`cursor`, `cursors.after`, `next_cursor`,
  `next_page_token`); operations paged in their request body fail loudly
  instead of returning one page.
- Eio and the cohttp backend report a server's early answer to a request
  body (e.g. a 401 to a large upload) instead of a broken pipe, and do not
  retry it: the response is read while the body is written.
- Clients (`Client` in each runner) holding credentials, base URL,
  timeout, retry policy, logger and User-Agent; credentials from
  `CLOUDFLARE_API_TOKEN` (or `CLOUDFLARE_API_KEY` and `CLOUDFLARE_EMAIL`,
  or `CLOUDFLARE_API_USER_SERVICE_KEY`) and `CLOUDFLARE_BASE_URL`; user
  service keys; request logging (`~log`, or `CLOUDFLARE_LOG=debug|info`);
  a `User-Agent`; `Retry-After` as an HTTP date and `retry-after-ms`,
  waited for exactly up to `max_retry_after` (60 s), beyond which the
  request fails instead of retrying early;
  custom retry predicates.
- The REST services and `Cloudflare_runtime.RUNNER` take a runner's
  client (`Cloudflare_services_lwt.Kv.v ~account_id ~namespace_id
  client`), whose settings apply to every request, streams included.

- Retries follow openapi-gen's rules per API (`Cloudflare_runtime.Api`
  has `retry_rules`: 409 and every method retried, as Cloudflare's SDKs,
  unchanged); a rate-limited request fails with `Rate_limited` (around the
  `Api` error, with the server's delay and `cf-ray`), and calls take
  `?idempotent` (`~idempotent:false`: no retry after a failure that may
  have been performed). `Retry.t.retryable` is gone. Runners have
  `exchange`, `sleep` and `now`; `Log.Response` has the rate-limit
  headers.

- From openapi-gen: redirects are followed (a new `Log.Redirect` event),
  `?follow_redirects`; `Api.pacing` (none, unchanged); `Client.t` holds
  its own pacing (`Client.of_config` and `Client.config` unchanged);
  `Status` errors have `code`, `param` and `details`.

- From openapi-gen: `Api.log_redact` (`Log.default_redact`: secrets in
  query parameters are replaced in log events); a response body cut short
  is a transport error with the cohttp and Eio runners too.

- From openapi-gen's review fixes: multipart boundaries start with
  `ocaml-openapi-` (tests updated); redirects only to http(s), libcurl
  limited to HTTP and HTTPS; `Cloudflare_eio.Error` and
  `Cloudflare_async.Error` (as `Cloudflare_lwt.Error`); uploads with a
  failing or wrong-length source fail at once; several `Link` headers.

### Services

- `cloudflare-services`: KV, R2, D1, Queues and Workers AI, each with one
  interface, implemented over the REST API for any runner, with the same
  names everywhere: `Cloudflare_services_lwt.Kv` (`cloudflare-services-lwt`),
  `Cloudflare_services_eio.Kv`, `Cloudflare_services_async.Kv`, and over
  Worker bindings `Cloudflare_worker.Kv` (likewise `R2`, `D1`, `Queues`,
  `Ai`). Service bindings, rate limiting and Analytics Engine are
  `Cloudflare_worker.Service`, `Rate_limit` and `Analytics_engine`.
- The REST implementations expose their client, identifiers and the
  operations they run (`Kv.get_op`, `D1.query_op`, `Queues.send_op`, ...),
  to drop down to the generated API; one signature per service
  (`Cloudflare_services_rest.Kv.S`, ...) for every runner.
- R2 through the binding: multipart uploads, ranged and conditional reads,
  writes with checksums and preconditions, and full object details
  (`Cloudflare_worker.R2.head_object`, `get_object`, `put_object`, `Multipart`).
- Workers AI: typed models (text generation, embeddings), any model as
  JSON, binary outputs, and streamed text (with a function to stop it
  early).
- Streams can be given up on: `Cloudflare_services_lwt.R2.get_stream`
  returns the download (`close`), `stream_text` a `close` function (for
  the binding, it cancels the model's stream), and the JS streams of the
  Eio Workers' REST R2 close their download when cancelled
  (`Cloudflare_stream.of_lwt_stream ~on_cancel`).

### Workers

- `cloudflare-worker`: Workers in OCaml, compiled with js_of_ocaml or
  wasm_of_ocaml:
  - handlers (fetch, scheduled, queue, email, tail), requests, responses,
    streams, the Cache API, WebSockets;
  - Durable Objects implemented in OCaml (storage, SQL, alarms,
    hibernatable WebSockets), Workflows, Containers;
  - RPC: typed methods shared by callers and implementations, service
    bindings, and typed calls to TypeScript Workers (generated from their
    sources);
  - HTMLRewriter, email (receiving, forwarding, replying and sending,
    checked on the edge), tail Workers, Analytics Engine, rate limiting.
  - TCP sockets (`cloudflare-worker.socket`, `connect` from
    `cloudflare:sockets`), with TLS and STARTTLS; Hyperdrive's `connect`
    returns them.
- Bindings generated from the Workers runtime's TypeScript declarations
  (`cloudflare-gen-workers`): Vectorize, Hyperdrive, Workflows, Secrets Store,
  Images, Browser Rendering, Workers for Platforms, AI Search, Media,
  Stream, Artifacts, Agent Memory, Analytics Engine SQL, Pipelines,
  Containers, and more, as `Cloudflare_worker_bindings.Vectorize` and so on
  (`cloudflare-worker.bindings`); in direct style with Eio,
  `Cloudflare_worker_eio_bindings.Vectorize`. Every module the packages
  install is prefixed (`Cloudflare_html_rewriter`,
  `Cloudflare_email_message`, ...).
- `cloudflare-worker.eio`: Workers and Durable Objects in direct style,
  with Eio: handlers, bindings, REST, streams, TCP sockets, WebSockets,
  the Cache API, RPC and service bindings, AI streaming;
  `cloudflare-worker.eio.flow`: streams and sockets as Eio flows;
  `cloudflare-worker.eio.bindings`: the generated bindings, HTMLRewriter,
  Workflows, Email, Tail and rate limiting in direct style.
  REST R2 streams too (`Rest.R2.get_stream`, `put_stream`), as JS streams.
- `worker-bundle` turns compiled OCaml into a Worker; `cloudflare-gen-env
  --wrangler` generates the Worker's typed environment from its wrangler
  configuration, in the Worker's own project (its TypeScript extractor
  and `bindings.json` are built in).

### Tools

- `cloudflare-gen`: the generators (`gen/gen-api.sh`, `gen/gen-workers.sh`) and `cloudflare-gen-env`.
