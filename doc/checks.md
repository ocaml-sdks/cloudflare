# Checks

What has been checked, how, and when. The programs are in `checks/`,
`test/` and `examples/`.

## In CI, on every push

- **Unit tests** (`dune test`): decoding, encoding and request building
  against fixtures. `test/test_untagged.ml` covers untagged unions, both
  generated and synthetic. `test/test_multipart.ml` builds the requests
  of a Worker upload, an Images upload, a DNS import, a Markdown
  conversion and an urlencoded body, and checks that they parse byte for
  byte with the WHATWG `FormData` parser. `test/test_service_ops.ml` pins
  the requests of the REST services, and `test/test_ai_rest.ml` the
  requests of Workers AI, the decoding of both output formats and the
  parser of streamed events. `gen/test` runs the generator on a small
  synthetic specification, with recursive types, unions sharing a case,
  and members of types sent in requests, and decodes and encodes with the
  result.
- **The examples of the guides.** Those of `rest-api.md`, `services.md`
  and `generator.md` type-check in a native toplevel, through mdx. Those
  of `workers.md`, `workers-eio.md`, `durable-objects.md` and
  `generated-bindings.md` are extracted with `ocaml-mdx pp` and compiled
  as bytecode against `cloudflare-worker` (`doc/examples/dune`). Both run
  under `dune build @doc/runtest`. The README's quick start is compiled
  from `test/readme/`.
- **Runners against failures.** openapi-gen's `checks/robust`, in its
  own CI, checks retries, `Retry-After`, timeouts, streamed bodies and
  early answers against a fault-injection server, with every runner:
  httpc, curl, cohttp, fetch in node, Eio and Async. Here,
  `checks/robust_check` checks Cloudflare's instances of the runners: the
  response envelope, the `CLOUDFLARE_*` settings, and services through a
  client. CI runs it natively, with all four native runners, and checks
  that they behave the same, case by case.
- **The example Workers** (`checks/examples_run.sh`) run under `wrangler
  dev`, with local storage and no account, under both compilers. Their
  answers are compared with `checks/examples_run.expected`: `kv_counter`,
  `do_counter`, `notes` (D1, KV, R2 and a queue), `notes_eio` and
  `chat_room` (a Durable Object with WebSockets).
- **Generated code.** Running `gen/gen-api.sh` and `gen/gen-workers.sh`
  leaves `api/` and `worker/generated/` unchanged.
- **The documentation** builds without warnings, apart from a known one
  about `openapi-lwt-js`.

## The REST API, live

The checks used read-only or test resources: a test zone,
the KV namespace `ocaml-cloudflare-kv-check`, the R2 bucket
`ocaml-cloudflare-r2-check`, the D1 database `ocaml-cloudflare-d1-check`
and the queue `ocaml-cloudflare-queue-check`. On 2026-11-27, their names
started with `cfgen-`.

- **Natively, with Lwt** (2026-11-27): DNS records with offset and cursor pagination;
  error decoding (404, 9106); TLS rejection of bad certificates, on
  badssl.com, with both the curl and cohttp backends
  (`checks/client_check`); the KV, R2 and D1 scenarios.
- **With Eio and Async** (`checks/live_check`, 2026-11-28): DNS
  pagination, TLS rejections on badssl.com, and 64 MiB through R2, with
  and without a length. Peak memory was 23 MiB with Eio, and about
  70 MiB with Async, mostly Async itself. The KV, R2, D1 and Queues
  scenarios ran with Lwt, Eio and Async (`native`, `native_eio` and
  `native_async` in `checks/{kv,r2,d1,queue}_check`).
- **Streaming through R2** (`checks/stream_rest`): 64 MiB up and back
  natively, byte for byte, with a peak memory of 23–24 MiB with curl and
  cohttp; 8 MiB from a Worker, under both compilers. A 20 MB streamed
  upload with a bad token gets its 401 from a Worker too (2026-11-29).
- **Queues:** pushing and pulling over REST (queue
  `ocaml-cloudflare-queue-check`).
- **Zone settings** (`dev/tools/zone_settings`,
  `dev/tools/decode_items`): all 56 settings of a real zone decode, as a
  union of 67 tagged cases. One needed an override: `proxy_read_timeout`
  comes as a string. 8 are not in the specification, and decode to
  `Other` with their `id`: `ech`, `minify`, `mobile_redirect`,
  `pq_keyex` and others.
- **Dates:** DNS records' `modified_on` decodes as a `Ptime.t`.
- **GraphQL Analytics** (`checks/graphql_check`, 2026-12-04, again on
  2026-12-10 with the generated modules, with a token
  that has Account Analytics: Read and Zone Analytics: Read): the typed
  query of the guide, with the account's cost and budget, then a zone's
  daily traffic, and on 2026-12-10 the requests of KV and R2 each day,
  then filters and orders as columns, with an `isPreview_in` in base64,
  and a zone's requests of the last day by status and its firewall's
  events; on 2026-12-11, each of the other datasets for the SDK's
  services, grouped by day: Cloudflare accepts each query, the zone's
  hourly traffic and DNS queries had rows, and the other datasets had
  none. A selection of `__typename` alone gave no rows, in both datasets
  that had some.
  The documents that graphql-select prints are accepted,
  the invocations and the days of the last week decode, `uint64` values
  arrive as JSON numbers, and an account that the token cannot see gives
  an `authz` error. `test/test_graphql.ml` pins the document and the
  retry rules' verdicts.
- **Stable names:** regenerating from the specification of a week
  earlier renamed only types whose schemas Cloudflare had renamed or
  changed. From a month earlier, the only renames without a change in the
  specification were 4 numbered alternatives (`Storage_config_4` and
  `_5`) of a union whose other alternatives had changed
  (`openapi-gen-diff`).

## Workers, locally

These ran in local workerd, through `wrangler dev`, under both
js_of_ocaml and wasm_of_ocaml.

- **Services through bindings** (2026-11-27): the KV, R2 and D1
  scenarios, and streaming 25 MB. The same scenarios over REST from a
  Worker.
- **R2's extras** (`r2_extra_check`, 2026-11-28): multipart uploads, ranges,
  preconditions and checksums. wrangler's simulation enforces checksums,
  preconditions (including `"*"` etags) and the minimum part size, and
  rejects ranges that start past the end. It leaves the storage class
  empty.
- **Queues** (`queue_check`): the Worker producer and consumer with text,
  JSON, bytes, a batch and a retry.
- **Durable Objects** (`do_check`, 2026-11-28): isolation between objects,
  persistence across requests, ids, a value of 2^40+1 (exact under
  wasm), an exception raised in the object, `fetch`, storage listing,
  SQL including a rolled-back transaction and an SQL error, and an alarm
  firing.
- **Service bindings and the Cache API** (`svc_check`, 2026-11-28): a Worker bound to
  itself; `fetch`, methods (including 2^40+1, and an exception raised by
  a method), calls from JavaScript, an unknown method, and the Cache API.
- **Typed RPC to TypeScript** (`rpc_check`, an OCaml Worker and a
  TypeScript Worker in one `wrangler dev` session): an inferred return
  type, an optional argument, interface arguments and results, a tagged
  union, an inferred array, an exception thrown in TypeScript, and
  `fetch` through the same binding.
- **Workflows** (`wf_check`, driven by `run.sh`): a step that fails once
  and succeeds when retried, a sleep, waiting for an event sent through
  the binding, the typed output, a non-retryable failure (the instance
  ends with `WorkflowFatalError`), and terminating an instance.
- **Containers** (`container_check`, with Docker building a BusyBox HTTP
  server): the first request starts the container, a GET reaches its
  port 8080, `exec` returns stdout, stderr and an exit code of 3, and
  `inspect` and `destroy` work.
- **WebSockets** (`ws_check`, with `client.mjs` run by Node, 2026-11-28):
  text and binary echo, closing with a code, a chat room broadcasting to two
  clients, the auto-response, tags and attachments, a client leaving, an
  OCaml client through a stub, and hibernation itself: after 15 s idle,
  workerd answers with a new instance, and the attachment survived.
  Accepted sockets get `binaryType = "arraybuffer"`: with workerd's
  default, `Blob`, a binary message read came out empty.
- **HTMLRewriter** (`html_check`): text replacement with escaping,
  removing an element and keeping only its content, attributes, renaming
  a tag, end tags, `:not()` selectors, comments, the doctype and the end
  of the document, a handler that waits, streamed content, a handler that
  raises (the body fails, with a readable log), and an invalid selector.
- **Email** (`email_check`, with messages delivered through wrangler
  dev's local trigger, `POST /cdn-cgi/local/email`): reading the headers
  and the raw message, rejecting (a 400 with the reason), forwarding with
  an extra header, replying, and `send_message`.
- **Tail Workers** (`tail_check`, a JavaScript producer and the OCaml
  tail Worker in one session): the event and the logs arrive, with levels
  and structured arguments. wrangler dev reports no exceptions, an `ok`
  outcome even when the producer throws, and no script name, so those
  fields are unchecked.
- **TCP sockets** (`socket_check`, 2026-11-28; `run.sh` starts `echo_server.py` on
  port 8821 and wrangler dev on port 8822): writing in pieces,
  half-closing, reading the echo and the server's trailer, the end of the
  stream, and closing; all 256 byte values, and 256 KiB arriving in
  several chunks; `readable` after a `read`, as a response body; closing
  with a read pending, and writing afterwards; a refused connection
  (`127.0.0.1:1`): `opened`, `closed`, reads, writes, and invalid
  addresses; `localhost` and `127.0.0.1`; TLS from the start, and
  STARTTLS with a right and a wrong `expected_server_hostname`;
  `start_tls` on a plain socket; and `Hyperdrive.connect`, with a local
  Hyperdrive configuration pointing to the echo server. With
  `sslmode=disable`, the default, wrangler dev then connects directly,
  without its proxy.
- **Analytics Engine and rate limiting** (`ai_check`, 2026-11-28, with
  `wrangler-local.toml`, the configuration without the AI binding): the
  limiter allows 3 calls per key, then refuses. The local Analytics
  Engine accepts everything, even invalid points.
- **Generated bindings** (`gen_check`): Hyperdrive and Secrets Store
  through local bindings; Hello World (set, then get), Email (send),
  Pipelines (send), Artifacts (create, get, info, list and delete),
  Stream (list videos and watermarks) and Images (`info` of a PNG), also
  through local bindings; Vectorize and Workflows against JavaScript
  mocks shaped as documented, which check the encoding of arguments and
  the decoding of results, including `Float32Array` vectors.
- **Initialisation failures** (`init_check`, 2026-11-28). Under wasm_of_ocaml, an
  exception gives `Fatal error: exception Failure("…")`, then "Top-level
  await in module is unsettled". Under js_of_ocaml, it gives
  `OCamlException: OCaml exception during initialisation:
  Failure("…")`; `worker-bundle` wraps the output so that the raw
  exception, an array shown as "[object Array]", becomes a JavaScript
  `Error`. When `run` is never called: "Top-level await in module is
  unsettled". A wasm module that cannot be instantiated, such as one
  using a library whose primitives have no wasm implementation in dev
  builds, gives its `LinkError`: the shim reports it, since workerd fires
  no `unhandledrejection` event during startup.
- **Exceptions crossing into JavaScript** (`exn_check`): from handlers,
  `wait_until` and stream producers, as `OCamlException` errors.

## Live services from Workers and natively

- **Workers AI** (`ai_check`, 2026-11-28): text generation (granite 4.0
  micro), embeddings, a sentiment model through `run_json`, and an
  unknown model; natively over REST, and from a Worker through the
  binding and over REST, under both compilers, with the same results.
  Streamed text (7 chunks) and `run_bytes` (speech from
  `@cf/deepgram/aura-1`, an MP3) were checked the same three ways. Once
  each with Eio and Async too. Some model names work over REST but not
  through the binding: `@cf/meta/llama-3.1-8b-instruct` still answers
  over REST, but the binding maps it to a deprecated variant (error
  5028).
- **Vectorize** (`vec_check`, 2026-11-28): a 32-dimension index, the
  minimum, created for the check and deleted after, through `wrangler
  dev`'s remote binding, under both compilers: upsert, then describe;
  query, with values and metadata, and filtered on an indexed metadata
  field; `query_by_id`, `get_by_ids` with a missing id, and delete.
  Mutations apply asynchronously, and `describe` can show them before
  queries do. This check found that `processedUpToDatetime` and
  `processedUpToMutation` are a date and an identifier, not numbers as
  declared. `wrangler types` calls every Vectorize binding
  `VectorizeIndex`, the beta API's name, so `cloudflare-gen-env` maps it
  to the current binding.

## On Cloudflare's edge

- **The KV Worker** (re-checked on 2026-11-28, with the current entry
  point: top-level `await`, and a `WorkerEntrypoint` default export): its
  routes, `waitUntil`, and a cron trigger; the KV scenario through the
  binding and through REST. Release builds: wasm 130 KiB gzipped and
  22 ms startup, js 83 KiB and 14 ms. Right after a deploy, some routes
  answer with error 1042 for a few seconds, and cron triggers take a few
  minutes to start.
- **Streaming with R2** (10 MB), last checked on 2026-11-27, with the
  earlier entry point.
- **Worker features** (2026-11-28, wasm builds, temporary Workers deleted
  after): Durable Objects (`do_check`), with the same results as locally,
  except that `fetch` to `localhost:1` gets a response there; WebSockets
  with real hibernation (`ws_check`); Workflows (`wf_check`): a retried
  step, a sleep, an event, a non-retryable failure and termination;
  HTMLRewriter (`html_check`), where a handler that raises cuts the body
  short after a 200; service bindings and the Cache API (`svc_check`), the
  cache working on `workers.dev`; typed RPC to a TypeScript Worker
  (`rpc_check`).
- **Email** (2026-11-29, with Email Routing on a test zone sending to
  a temporary `email_check` Worker): receiving, rejecting, replying,
  forwarding and sending. There, `forward` gives no result, although the
  runtime's declarations promise one, so `Cloudflare_email.forward`
  returns an option.
- **The examples** (2026-12-01, release wasm builds, temporary resources
  deleted after): `notes`, `notes_eio` (all routes, the KV cache, the
  queue consumer) and `chat_room` (two users; messages still delivered
  after 30 s idle, long enough for the object to hibernate).
- **Not on the edge:** tail Workers and Containers need the Workers Paid
  plan.

## Workers with Eio

Checked on 2026-11-28, in local workerd and on Cloudflare's edge, wasm
with double translation and js with CPS: the KV, R2 and D1 scenarios
through the bindings (`eio_worker_check`); the KV scenario over REST,
live; overlapping requests with sequential and parallel fetches; a
request woken by another one through an `Eio.Promise`, which then
fetches; an exception in a handler (500).

Locally also: a streamed response, a 1 MiB upload read as an Eio flow,
1 MiB through R2 streams, the Cache API, RPC methods and `fetch` through
a binding of the Worker to itself, a WebSocket echo server with a Node
client and a client of it from the Worker, AI streaming through the
binding and over REST, a TCP socket to an echo server, the R2 binding's
object options and a multipart upload, and Eio flows over a request
body, R2 streams and a socket (`eio_flow_check`). `eio_bindings_check`
runs HTMLRewriter, a Workflow, an email handler, sending email,
Hyperdrive, Hello World and rate limiting in direct style, and
`eio_tail_check` a tail Worker, fed by `tail_check/producer`.

`do_eio_check` runs the scenario of `do_check` and the coordination of
requests inside an object, in local workerd and on the edge, wasm and
js. On the edge, the coordination worked in all 10 tries: requests to
one object reach the same instance, whatever the isolate of their
callers. Outside an object, the waiter and the resolver were in the same
isolate in 2 tries out of 15, and it worked both times. In the others
they were in different isolates, which share no memory, and `/wait`
timed out after 4 s. Edge release builds: wasm 170 KiB gzipped and 24 ms
startup, js 120 KiB and 16 ms.

Under wasm_of_ocaml, a dev build of a Worker that links cstruct fails to
start with a `LinkError`: `Import #15 "env"
"caml_check_alignment_bigstring": imported function does not match the
expected type`.

## Other findings

- **JSON decoding:** a benchmark compared jsont with yojson natively, in
  js_of_ocaml and in wasm_of_ocaml (`dev/notes/decode-benchmark.md`).
  jsont is not faster inside Workers. It was chosen for its single
  description of each codec, and its error locations.
- **Effects:** with `--effects=jspi`, effect handlers fail inside request
  handlers. The Workers are built with `--effects=disabled`, and the Eio
  ones with `--effects=cps`; CI builds them with the released compilers.
