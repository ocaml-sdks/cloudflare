# OCaml bindings for Cloudflare

This repository provides:
- the whole Cloudflare REST API, generated from Cloudflare's OpenAPI
  specification;
- one Lwt API to run it, natively and inside Cloudflare Workers compiled
  with js_of_ocaml or wasm_of_ocaml, plus Eio and Async ones (native);
- libraries for writing Workers in OCaml: handlers, Durable Objects
  (implemented in OCaml), RPC and service bindings, the Cache API, and
  bindings for Analytics Engine and rate limiting;
- KV, R2, D1, Queues and Workers AI with one interface each, implemented
  over both Worker bindings and the REST API.

## Packages

| Package | Contents |
|---|---|
| `cloudflare-api` | `Cloudflare_runtime`, plus one library per area of the API: `cloudflare-api.dns` (`Cloudflare_api_dns`), `cloudflare-api.zones`, … (144 areas, 3,653 operations) |
| `cloudflare-api-lwt` | `Cloudflare_lwt`: `run`, `fold_pages`, `all`. A dune virtual library: link one of the three backends below |
| `cloudflare-api-lwt-curl` | Native backend: libcurl (ezcurl) in Lwt's thread pool |
| `cloudflare-api-lwt-cohttp` | Native backend: cohttp-lwt-unix. With OpenSSL 4, needs ssl ≥ 0.8.1 |
| `cloudflare-api-lwt-js` | `fetch` backend, for js_of_ocaml and wasm_of_ocaml |
| `cloudflare-api-eio` | `Cloudflare_eio`: the same with Eio, natively (cohttp-eio, TLS from tls-eio) |
| `cloudflare-api-async` | `Cloudflare_async`: the same with Async (libcurl in Async's thread pool) |
| `cloudflare-services-eio` | `Cloudflare_services_eio`: KV, R2, D1, Queues and Workers AI over the REST API, with Eio |
| `cloudflare-services-async` | `Cloudflare_services_async`: the same with Async |
| `cloudflare-services` | The service interfaces (`Cloudflare_kv.S`, `Cloudflare_r2.S`, `Cloudflare_d1.S`, `Cloudflare_queues`, `Cloudflare_ai.S`) and their REST implementations (`.kv.rest`, `.r2.rest`, `.d1.rest`, `.queues.rest`, `.ai.rest`) |
| `cloudflare-worker` | `Cloudflare_worker` (handlers, requests, responses, `fetch`, Cache API), `Cloudflare_stream` (`.stream`), the binding implementations of the services (`.kv`, `.r2`, `.d1`, `.queues`, `.ai`), `Cloudflare_durable_object` (`.durable-object`), `Cloudflare_workflow` (`.workflow`), `Html_rewriter` (`.html-rewriter`), `Cloudflare_rpc` (`.rpc`), `Service_binding` (`.service`), `Analytics_engine_binding` (`.analytics-engine`), `Rate_limit_binding` (`.rate-limit`), the generated `Vectorize_binding`, `Hyperdrive_binding`, `Workflow_binding` and `Secrets_store_binding` (`.generated`), `Cloudflare_js` (`.js`, helpers for writing bindings), and `worker-bundle` |
| `cfgen` | The generators (`gen-api.sh`; `gen-workers.sh`, i.e. `cfgen-workers`) and `cfgen-env` (typed Worker environments) |

`cloudflare-api-lwt-js` and `cloudflare-worker` need js_of_ocaml >= 6.4.0,
the first release with `Js_of_ocaml.Fetch`, `Js_of_ocaml.Promise` and
`Js_of_ocaml_lwt.Promise`. Building wasm Workers as the examples do
(`--effects=double-translation`) needs wasm_of_ocaml from master for now:
6.5.0 does not accept that mode for wasm. CI pins master for this.

## Using the REST API

Operations describe a request and how to decode the response, with no I/O.
`Cloudflare_lwt` runs them:

```ocaml
let auth = Cloudflare_runtime.Token token

let print_records ~zone_name =
  let open Lwt.Syntax in
  let* zones = Cloudflare_lwt.all ~auth (Cloudflare_api_zones.list ~name:zone_name ()) in
  let zone = List.hd zones in
  let* records = Cloudflare_lwt.all ~auth (Cloudflare_api_dns.Records.list ~zone_id:zone.id ()) in
  List.iter (fun (r : Cloudflare_api_dns.Records.Dns_record_response.t) -> print_endline r.name) records;
  Lwt.return ()
```

- **Module paths** follow the API's groups: `dns.records` becomes
  `Cloudflare_api_dns.Records`, `dns.analytics.reports.bytimes` becomes
  `Cloudflare_api_dns.Analytics.Reports.Bytimes`, and an area's own
  operations sit at the top (`Cloudflare_api_zones.list`).
- **Results:** operations return the `result` of Cloudflare's response
  envelope, or a `'a Cloudflare_runtime.page` for paginated lists.
- **Failures** are Lwt failures with `Cloudflare_lwt.Error` (`Api` for API
  errors with their codes, `Unexpected`, `Transport`, `Runtime`).
- **Retries and timeouts:** as in Cloudflare's official SDKs, requests are
  retried on transport errors and on HTTP 408, 409, 429 and 5xx.
  - By default there are 2 retries, with exponential backoff and jitter,
    from 0.5 s up to 8 s.
  - A `Retry-After` header is honoured.
  - Each attempt times out after 60 s by default.
  - `run`, `fold_pages` and `all` take `?timeout`, `?retry` (e.g.
    `Cloudflare_lwt.no_retry`) and `?on_retry` (for logging).
  - `examples/robust_check` checks all this against a fault-injection
    server, natively (curl, cohttp) and in Workers (fetch, js and wasm).
- **Streaming large bodies:** `Cloudflare_lwt.download` streams a raw
  response body as a `string Lwt_stream.t`, and `Cloudflare_lwt.upload`
  streams a request body from one (with or without a length). Neither holds
  the body in memory.
  - Each backend streams: the curl one drives libcurl directly, with a
    bounded stream for backpressure; cohttp uses its body streams; `fetch`
    uses JS streams.
  - `R2_rest.get_stream` and `put_stream` build on them.
  - In a Worker, `Cloudflare_stream.of_lwt_stream` / `to_lwt_stream`
    connect REST streams to requests and responses.
  - `examples/stream_rest` streams 64 MiB through R2's REST API and back
    natively (byte-identical, peak memory 23–24 MiB with curl and cohttp),
    and 8 MiB from a Worker (js and wasm).
- **Same code natively and in a Worker:** `examples/lwt_demo/demo.ml` is
  linked with the curl backend in `native.ml` and with the fetch backend in
  `worker.ml`.

## Eio and Async

`Cloudflare_eio` and `Cloudflare_async` run the same operations natively,
with the same retries, timeouts and streaming as `Cloudflare_lwt`. All
three raise `Cloudflare_runtime.Error` (`Cloudflare_lwt.Error` is the same
exception), and share `Cloudflare_runtime.Retry`.

```ocaml
(* Eio: direct style; a client holds the network, the clock and TLS. *)
Eio_main.run @@ fun env ->
let client = Cloudflare_eio.make ~net:(Eio.Stdenv.net env) ~clock:(Eio.Stdenv.clock env) () in
let zones = Cloudflare_eio.all ~auth client (Cloudflare_api_zones.list ()) in
...

(* Async *)
let%bind zones = Cloudflare_async.all ~auth (Cloudflare_api_zones.list ()) in
...
```

- **Eio** (`cloudflare-api-eio`): cohttp-eio, with TLS from tls-eio,
  checking certificates against the system's CA certificates
  (`?authenticator` to change that). `make` seeds mirage-crypto's random
  number generator if needed.
  - Each request has its own connection, on a switch that is finished
    when the request is over.
  - `download ~auth client op f` calls `f` with the response; its body (an
    `Eio.Flow.source`) can only be read within `f`. `upload` reads its
    body from any `Eio.Flow.source`.
  - Uploads write the request themselves (through cohttp's IO functors
    and `Cohttp_eio.Private.IO`): cohttp-eio's client only sends a
    `Content-Length` with string bodies.
- **Async** (`cloudflare-api-async`): libcurl in Async's thread pool, as
  in `cloudflare-api-lwt-curl`. cohttp-async is not used: its only TLS
  path is async_ssl, which does not build against OpenSSL 4.
  - Catch errors with `Monitor.try_with ~extract_exn:true`.
  - A timed-out transfer is aborted (curl's progress callback), instead of
    running on in its thread.
  - Bodies are `string Pipe.Reader.t`s, with pushback. A download's
    `transfer` tells whether the body was complete.
- **Services:** `Cloudflare_services_eio` and `Cloudflare_services_async`
  (packages `cloudflare-services-eio`, `cloudflare-services-async`) give
  KV, R2, D1, Queues and Workers AI over the REST API:
  `Cloudflare_services_eio.Kv.v ~auth ~account_id ~namespace_id client`.
  R2 also streams: `get_stream`/`put_stream`, with flows (Eio) or pipes
  (Async).
  - The service interfaces (`Cloudflare_kv.S`, `Cloudflare_r2.S`,
    `Cloudflare_d1.S`, `Cloudflare_queues.Producer`, `Cloudflare_ai.S`)
    have an `Io` submodule, the I/O library of the implementation:
    `Cloudflare_lwt.Io` for `Kv_rest` and `Kv_binding`,
    `Cloudflare_eio.Io` (direct style), `Cloudflare_async.Io`. Code
    written against `S` and `S.Io` runs with every implementation
    (`examples/{kv,r2,d1,queue}_check/check.ml`).
  - Code that uses Lwt with a service must say so:
    `module F (K : Cloudflare_kv.S with type 'a Io.t = 'a Lwt.t)`.
  - The REST implementations are functors over a runner
    (`Cloudflare_runtime.RUNNER`), in `cloudflare-services.rest`, which
    does not depend on any I/O library. `Kv_rest` and the others are its
    Lwt instances, with the same interfaces as before.
- **Checks** (2026-11-28): `examples/robust_check` (`native_eio`,
  `native_async`, against `fault_server.py`); `examples/live_check`
  (DNS pagination, TLS rejections on badssl.com, 64 MiB through R2's
  REST API and back with and without a length, peak memory 23 MiB with
  Eio and about 70 MiB with Async, mostly Async itself); the KV, R2, D1
  and Queues scenarios live with Lwt, Eio and Async (`native`,
  `native_eio`, `native_async` in `examples/{kv,r2,d1,queue}_check`),
  and through the bindings in local workerd; the Workers AI scenario
  once each with Eio and Async (`examples/ai_check`).

## Writing Workers

```ocaml
let () =
  Cloudflare_worker.run
    ~fetch:(fun req env _ctx ->
      let open Lwt.Syntax in
      let* v = Kv_binding.get (Env.kv env) (Cloudflare_worker.Request.path req) in
      Lwt.return (Cloudflare_worker.Response.text (Option.value ~default:"not found" v)))
    ()
```

- **Building:** build the program with js_of_ocaml or wasm_of_ocaml. A dune
  rule turns the output into a Worker directory with `worker-bundle` (see
  any `examples/*/dune`: `dist/` is the wasm build, `dist-js/` the js
  build). The bundle includes the entry point and the wasm_of_ocaml loader
  shim (`worker/shim/`).
  - The entry point waits for OCaml initialisation with a top-level
    `await`. If initialisation fails, or never calls
    `Cloudflare_worker.run`, the Worker fails to start instead of failing
    each request. `examples/init_check` shows each case:
    - wasm, an exception: `Fatal error: exception Failure("…")`, then "Top-level
      await in module is unsettled".
    - js, an exception: `OCamlException: OCaml exception during
      initialisation: Failure("…")`. `worker-bundle` wraps js_of_ocaml output
      so that the raw exception (an array, shown as "[object Array]") becomes
      a JS `Error`.
    - `run` never called: "Top-level await in module is unsettled".
- **Typed environment:** `worker/gen-env.sh wrangler.toml DIR` writes
  `env.ml`/`env.mli`, with typed accessors for the Worker's bindings, from
  `wrangler types`. Bindings with an OCaml implementation get their OCaml
  types (see "Other bindings" for the list); variables become strings.
- **`Cloudflare_worker`:** `run ~fetch ~scheduled`, `Request` and
  `Response` (bytes, text, JSON with jsont, streams; `Request.make` and
  the `Response` accessors for outgoing requests), `fetch`, `wait_until`,
  `var`, the Cache API (`Cache.default`, `open_`, `match_`, `put`,
  `delete`), and WebSockets (see below). An exception escaping a handler is logged and answered with a
  500.
- **`Cloudflare_stream`:** JS `ReadableStream`s with Lwt (`iter`, `fold`,
  `to_string`, `of_chunks`). Streams can be passed through without
  entering OCaml memory, e.g. from R2 to a response.
- **Exceptions:** OCaml exceptions never reach JavaScript as raw OCaml
  values. Raw, they are unreadable there: an array under js_of_ocaml, an
  opaque `WebAssembly.Exception` under wasm_of_ocaml.
  - They become JS `Error`s named `OCamlException`, with
    `Printexc.to_string` as the message (`Cloudflare_stream.js_error_of_exn`,
    `promise_of_lwt`).
  - This is applied to handlers, `wait_until` and stream producers.
  - `examples/exn_check` shows each case.
  - An exception escaping a raw `Js.wrap_callback` is still opaque; fixing
    that needs js_of_ocaml/wasm_of_ocaml (or `Promise.error_of_exn`) to
    produce a JS `Error`.
- **Global scope:** Workers forbid random number generation, timers and
  I/O at global scope, i.e. during OCaml module initialisation. Seed
  `Random` inside handlers (`Cloudflare_lwt` seeds its retry jitter
  lazily).
- **Effects mode:** use `--effects=double-translation` for wasm_of_ocaml
  Workers. With JSPI, effect handlers fail inside request handlers.
  js_of_ocaml builds use `--effects=disabled`.
  - Released wasm_of_ocaml (6.5.0) only accepts `disabled`, `cps`, `jspi`
    and `native` for wasm. Double-translation is on master
    (js_of_ocaml commit 4fd1fbb61b).
  - The libraries themselves use no effect handlers. A program that
    doesn't either can build with `--effects=disabled` and released
    wasm_of_ocaml: the KV Worker passes its checks that way.

## Workers with Eio

`Cloudflare_worker_eio` (`cloudflare-worker.eio`) writes Workers in direct
style, with Eio fibers scheduled by eio_js (`js_of_ocaml-eio`, not yet
released: the library and `examples/eio_worker_check` are skipped without
it).

```ocaml
module W = Cloudflare_worker_eio

let () =
  W.run
    ~fetch:(fun req env _ctx ->
      match W.Kv.get (W.Kv.of_env env "KV") (Cloudflare_worker.Request.path req) with
      | Some v -> Cloudflare_worker.Response.text v
      | None -> Cloudflare_worker.Response.text ~status:404 "not found")
    ()
```

- **Handlers** (`run ~fetch ~scheduled ~queue`), `wait_until`, `fetch`,
  `await` (JS promises) and `await_lwt` (Lwt code) are in direct style.
  Each handler call runs in its own group of fibers.
- **Services:** `Kv`, `R2`, `D1`, `Queue` and `Ai` over the bindings (the
  same `t`s as `Kv_binding` and the others, so `cfgen-env`'s typed
  environments work as they are), and `Rest.Kv`, `Rest.R2`, … over the
  REST API (`fetch`). Their `Io` is direct style, so code written against
  the service signatures runs with them: `examples/eio_worker_check` runs
  the KV, R2 and D1 scenarios of `examples/{kv,r2,d1}_check`.
- **Requests and I/O contexts.** Workers tie I/O to the request that does
  it. eio_js resumes the fibers of a request in that request's own
  context, even when another request wakes them, e.g. through an
  `Eio.Promise`: their I/O is still done on behalf of their own request.
  With Lwt, such a request's `fetch` runs on behalf of the request that
  woke it, and is cancelled when that request ends.
  - Waiting is not enough to stay alive: a request with no I/O of its own
    pending is cancelled as hung, whatever it waits for. Use Durable
    Objects to coordinate requests.
- **Durable Objects:** `Cloudflare_durable_object_eio`
  (`cloudflare-worker.eio.durable-object`) calls and implements them in
  direct style: the API of `Cloudflare_durable_object` with direct-style
  stubs, storage, alarms, methods (`implement`) and handlers. `create`
  runs outside any fiber: load state with `State.init`.
  - Inside an object, requests can coordinate: one waits on an
    `Eio.Promise` of the object, another resolves it, and the woken one
    then fetches and writes to storage on its own behalf. It is not
    cancelled as hung while waiting.
  - `examples/do_eio_check` runs the scenario of `examples/do_check`
    (methods, ids, errors, `fetch`, storage, SQL, alarms) and this
    coordination, in local workerd (wasm and js).
- **Effects:** build with `--effects=cps` or `--effects=double-translation`.
  JSPI cannot work, since eio_js resumes fibers from JavaScript callbacks.
- **Not yet:** RPC methods of the Worker itself, streams
  (`Cloudflare_stream`), WebSockets outside Durable Objects, and Workers
  AI's `stream_text` are Lwt only. Direct-style functions must be called
  from fibers (handlers): outside, waiting raises `Effect.Unhandled`.
- **Checked** (2026-11-28, local workerd and Cloudflare's edge, wasm with
  double-translation and js with cps): the KV, R2 and D1 scenarios
  through the bindings; the KV scenario over REST (live); overlapping
  requests with sequential and parallel fetches; a request woken by
  another one through an `Eio.Promise`, which then fetches; an exception
  in a handler (500).
  - On the edge, the waiter and the resolver were in the same isolate in
    2 tries out of 15; it worked both times. In the others they were in
    different isolates, which share no memory (`/wait` times out after
    4 s). Edge release builds: wasm 170 KiB gzipped, 24 ms startup; js
    120 KiB, 16 ms.

## WebSockets

`Cloudflare_worker.Websocket`:
- **Server:** `pair ()` gives `(client, server)`. Answer with
  `Response.websocket client`, then `accept server` and handle its events
  (`on_message`, `on_close`, `on_error`, called one at a time, in order).
- **Client:** `connect url` sends a request with `Upgrade: websocket`
  through any `fetch` function, e.g. a Durable Object's `Stub.fetch`.
  `of_response` takes the socket from a response.
- **Messages** are `Text of string | Binary of string`.
  - Accepted sockets get `binaryType = "arraybuffer"`. workerd's default is
    `Blob`, whose content can only be read asynchronously; a binary
    message read from a Blob came out empty.
- **Hibernation, in Durable Objects:**
  - `State.accept_websocket ?tags` instead of `accept`, and
    `instance ~websocket:(websocket_handlers message)`.
  - The object can then be evicted while connections stay open. A new
    instance gets the next events, so per-connection state goes in the
    socket's attachment (`set_attachment`/`attachment`).
  - Also `State.websockets ?tag`, `State.tags`, and
    `State.set_websocket_auto_response` (e.g. `ping` → `pong` without
    waking the object up).
- `examples/ws_check` (run `client.mjs` with Node against `wrangler dev`)
  checks, under both compilers:
  - text and binary echo, and closing with a code;
  - a chat room broadcasting to two clients;
  - the auto-response;
  - tags and attachments;
  - a client leaving;
  - an OCaml client through the stub;
  - hibernation itself: after 15 s idle, workerd answers with a new
    instance, and the attachment survived.

## Email

- **Receiving:** `Cloudflare_email.handle (fun msg env ctx -> …)`
  registers the Worker's `email` handler.
  - Messages are `Incoming_email.t` (generated): `from`, `to_`, `raw`,
    `set_reject`, `forward`, `reply` (with a builder) and `reply_message`.
  - `Cloudflare_email` adds `header`, `headers`, `raw_string`, and
    `forward ?headers`.
- **Sending:** `Send_email_binding.send` (a builder) or `send_message` (an
  `Email_message.t`, a raw message). `Email_message.make` constructs the
  runtime's `EmailMessage` class: the entry point imports it from
  `cloudflare:email`, since OCaml can't import modules.
- `examples/email_check` checks, under both compilers, with messages
  delivered through wrangler dev's local trigger (`POST
  /cdn-cgi/local/email`):
  - reading the headers and the raw message;
  - rejecting (a 400 with the reason);
  - forwarding with an extra header;
  - replying;
  - `send_message`.

## Tail Workers

`Cloudflare_tail.handle (fun items env ctx -> …)` registers the `tail`
handler of a Worker named in another Worker's `tail_consumers`.
- After each invocation of that Worker, it receives `Trace_item.t`s
  (generated): the event, logs, uncaught exceptions, outcome, CPU and wall
  time.
- `examples/tail_check` (a JS producer and the OCaml tail Worker in one
  `wrangler dev` session) checks, under both compilers, that the event and
  the logs arrive, with levels and structured arguments.
- wrangler dev's simulation reports no exceptions (and an `ok` outcome)
  even when the producer throws, and no script name. Those fields are
  unchecked: tail Workers need the Workers Paid plan, which the test
  account doesn't have.

## Containers

A Durable Object class declared with `[[containers]]` has a container:
`Cloudflare_durable_object.State.container` gives a `Container_binding.t`
(generated), with which to:
- start it, or stop it with `destroy`;
- reach its ports (`get_tcp_port`, a `Service_binding.t`);
- run commands (`exec`: stdout and stderr as bytes, exit code);
- `inspect` it.

`examples/container_check` checks this in `wrangler dev`, which builds the
image (a BusyBox HTTP server) with Docker, under both compilers. Containers
need the Workers Paid plan on the edge, so they're checked locally only:
- the first request starts the container;
- a GET reaches its port 8080;
- `exec` returns stdout, stderr and an exit code of 3;
- `inspect` and `destroy` work.

## HTMLRewriter

`Html_rewriter` (`cloudflare-worker.html-rewriter`) rewrites HTML as it
streams through a Worker:
- `create () |> on selector ~element ~comments ~text |> on_document
  ~doctype ~comments ~text ~end_ |> transform response`;
- typed `Element`, `End_tag`, `Text_chunk`, `Comment`, `Doctype` and
  `Document_end`;
- inserted content is `Text` (escaped), `Html`, or a `Stream`.

Handlers return `unit Lwt.t`. The rewriter waits for those still running;
a handler whose thread has already terminated returns nothing to JS, so
synchronous handlers create no promise. Hand-written: the API is
callback-based, which `cfgen-workers` does not translate.

`examples/html_check` checks, under both compilers:
- text replacement, with escaping;
- removing an element, and keeping only its content;
- attributes, and renaming a tag;
- end tags, `:not()` selectors and comments;
- the doctype and the document end;
- a handler that waits, and streamed content;
- a handler that raises: the body fails, with a readable log. On the edge
  the status (200) is already sent, so the body is cut short where the
  handler failed;
- an invalid selector.

## Workflows

`Cloudflare_workflow` (`cloudflare-worker.workflow`) writes Workflows in
OCaml. These are durable programs made of steps: they survive restarts,
retry failed steps, and sleep or wait for events.

- **Defining a workflow:** `define "Order" ~params ~output (fun env event
  step -> …)`, with jsont codecs for the payload and the output.
- **Steps:**
  - `Step.do_ ?retries ?timeout step name codec f`;
  - `Step.sleep`, `Step.sleep_until`;
  - `Step.wait_for_event ?timeout step name ~type_ codec`.
  - Step results go through their codecs, because on replay the runtime
    returns the stored result instead of running the step again. Outside
    steps, the function must be deterministic.
- **Failing for good:** raising `Non_retryable msg` fails the instance at
  once (the runtime's `NonRetryableError`), also when a step raises it.
- **Exporting:** like Durable Objects, the class must be exported:
  `worker-bundle --workflow Order`.
- **Instances** are created and managed through the generated
  `Workflow_binding`.
- `examples/wf_check` (driven by `run.sh` against `wrangler dev`) checks,
  under both compilers:
  - a step that fails once and succeeds on its retry;
  - a sleep;
  - waiting for an event sent through the binding;
  - the typed output;
  - a non-retryable failure (the instance ends with `WorkflowFatalError`);
  - terminating an instance.

## Other bindings

- **Analytics Engine** (`Analytics_engine_binding.write_data_point
  ?indexes ?blobs ?doubles`).
- **Rate limiting** (`Rate_limit_binding.limit ?delta rl key`, `true` if
  within the limit).
- `examples/ai_check` checks both locally, under both compilers, with
  `wrangler-local.toml` (the configuration without the AI binding). The
  limiter allows 3 calls per key, then refuses. The local Analytics
  Engine accepts everything, even invalid points.
- **`cfgen-env` types:** KV, R2, D1, Queue (producer), Durable Object
  namespace, service (`Fetcher`), AI, Analytics Engine and rate limiter
  bindings. Any other binding is a raw JS value.

## Generated bindings

`cfgen-workers` (`gen-workers.sh`) generates bindings from the Workers
runtime's TypeScript declarations (`workers/types/runtime.d.ts`, extracted
to JSON by `workers/extract/extract.mjs`). `workers/bindings.json` lists
the modules; they are committed in `worker/generated/`
(`cloudflare-worker.generated`). There are 19 of them:

| Module | Binding |
|---|---|
| `Vectorize_binding` | Vectorize |
| `Hyperdrive_binding` | Hyperdrive |
| `Workflow_binding` (`Instance`) | Workflows |
| `Secrets_store_binding` | Secrets Store |
| `Send_email_binding` | Email (sending) |
| `Images_binding` (`Hosted`, `Handle`, `Transformer`, `Transformation_result`) | Images |
| `Browser_run_binding` | Browser Rendering |
| `Dispatch_namespace_binding` | Workers for Platforms |
| `Ai_search_binding` (`Instance`, `Items`, `Item`, `Jobs`, `Job`) | AI Search |
| `Media_binding` (`Transformer`, `Generator`, `Result`) | Media Transformations |
| `Stream_binding` (`Videos`, `Video_handle`, `Captions`, `Downloads`, `Watermarks`) | Stream |
| `Artifacts_binding` (`Repo`) | Artifacts |
| `Agent_memory_binding` (`Profile`) | Agent Memory |
| `Analytics_sql_binding` | Analytics Engine SQL |
| `Pipeline_binding` | Pipelines |
| `Hello_world_binding` | the runtime's example binding |
| `Container_binding` (`Exec_process`) | Containers (`Cloudflare_durable_object.State.container`) |
| `Incoming_email` | a received email (`Cloudflare_email.handle`) |
| `Trace_item` | what a tail Worker receives (`Cloudflare_tail.handle`) |

`cfgen-env` reads `bindings.json` too, so every generated binding
(including submodules, e.g. `Ai_search_binding.Instance` for an
`ai_search` binding) gets its OCaml type in `env.mli`.

- **Data types:** `Ts_schema` converts TypeScript types to JSON Schema,
  and the REST API's normaliser and emitter turn them into OCaml types
  with jsont codecs. This handles interfaces, type literals,
  intersections, `Partial`/`Pick`/`Omit`, `Exclude`, `Record`, generics
  (instantiated in place), and unions (tagged, untagged, or enums).
  - Values cross the JS boundary through their JSON encoding, so typed
    arrays become `float list`. `Cloudflare_js.decode` turns typed arrays
    into arrays.
- **Classes:** each listed class becomes an abstract type `t`, with its
  properties as getters and its methods as functions. A promise becomes
  `Lwt.t`, an optional parameter becomes `?label`, and `T | null` becomes
  `option`.
  - Other listed classes become submodules (e.g. `Workflow_binding.Instance`).
  - Other objects with methods (e.g. Hyperdrive's `Socket`) are raw JS
    values.
  - Submodules come in dependency order. A cyclic reference, or one from
    a submodule to the main class, is a raw JS value.
- **Externals:** types that already have OCaml bindings are used as is:
  `Fetcher` (`Service_binding`), `Response`, `Request`
  (`Cloudflare_worker`), and `ReadableStream` (`Cloudflare_stream`).
- **Overloads:** `"overloads"` gives each signature of a method a name,
  or skips it (`null`). For example, Browser Rendering's
  `quickAction(action: "pdf", …)` becomes `pdf`, `screenshot`, ….
  - A parameter whose type is a single string literal is passed as a
    constant, not exposed.
  - `SendEmail.send` exposes only the builder form: the other takes an
    `EmailMessage` instance, a JS class that OCaml can't construct.
- **Bytes:** `ArrayBuffer`, `ArrayBufferView` and `Uint8Array` values are
  OCaml strings (`Cloudflare_js.bytes_jsont`), right in results. In
  arguments, the JS side receives an array of numbers.
- **Promise-typed properties** (e.g. `ExecProcess.exitCode`) are Lwt
  getters.
- **Getters:** objects of runtime classes often keep their properties as
  getters on the prototype, which `JSON.stringify` skips: a container
  exec's `exitCode` decoded as 0 through lenient decoding. So
  `Cloudflare_js.decode` copies prototype getters into plain objects
  first.
- **Inherited members** (`extends`) are included.
- **Unions of object types** (e.g. Email's "at least one of `to`, `cc`,
  `bcc`") have all their properties, required where every alternative
  requires them.
- **Docs** come from the JSDoc comments, including `@param`, `@returns`
  and `{@link}`, which odoc would otherwise read as a code block.
- **Not generated:** methods with rest or callback parameters, and
  overloads with no name in `bindings.json`. Each module's documentation
  lists them. Currently, all methods are generated.
- `examples/gen_check` checks, under both compilers in local workerd:
  - Hyperdrive and Secrets Store through local bindings;
  - also through local bindings (route `/more`):
    - Hello World: set, then get;
    - Email: send;
    - Pipelines: send;
    - Artifacts: create, get, info, list and delete;
    - Stream: list videos and watermarks;
    - Images: `info` of a PNG;
  - Vectorize and Workflows against JS mocks shaped as documented. Real
    ones need account resources (a Vectorize index), or a Workflow
    class, which `examples/wf_check` provides. The mocks check argument
    encoding and result decoding, including `Float32Array` vectors.
- **Corrections:** `"overrides"` in `workers/bindings.json` map
  `Decl.member` to a corrected type, as `overrides.json` does for the
  OpenAPI spec. The first one came from the live Vectorize check:
  `VectorizeIndexInfo.processedUpToDatetime` and `processedUpToMutation`
  are declared as `number`, but they are an ISO 8601 date and a UUID.
  TypeScript never checks declarations at run time, so errors like this
  go unnoticed there.
- **Vectorize, live** (`examples/vec_check`, 2026-11-28): a 32-dimension
  index (Vectorize's minimum), created for the check and deleted after.
  Under both compilers, through `wrangler dev`'s remote binding:
  - upsert, then describe;
  - query (with values and metadata, and filtered on an indexed metadata
    field);
  - `query_by_id`, `get_by_ids` (with a missing id), and delete.
  - Mutations apply asynchronously, and `describe` can show them before
    queries do.
  - `wrangler types` calls every Vectorize binding `VectorizeIndex` (the
    beta API), so `cfgen-env` maps that to the v2 binding too.
- **CI** checks that `worker/generated/` is what `gen-workers.sh`
  produces. It extracts `runtime.json` again with the TypeScript compiler
  (`npm ci --prefix workers/extract`).
- **Hand-written bindings stay:** the KV, R2, D1, Queues, Durable Object
  and AI bindings are overloaded or generic in TypeScript (KV: 0 of 5
  methods translate as is). They also share interfaces with their REST
  implementations.

## RPC, service bindings and Durable Objects

`Cloudflare_rpc` (`cloudflare-worker.rpc`) describes a method once,
`Method.v name arg_codec result_codec`, for its callers (`call`) and its
implementation (`implement`). Arguments and results travel as JS values
(their JSON encoding), so JS code can call OCaml methods
(`stub.name(arg)`) and the other way round. `call_js`/`implement_js` take
raw JS values.

- **Service bindings** (`Service_binding`, `cloudflare-worker.service`):
  - `fetch` goes to the other Worker's `fetch` handler;
  - `call` calls its RPC methods. For an OCaml Worker, these are
    `Cloudflare_worker.run ~methods`, implemented with the Worker's `env`
    and `ctx`.
  - The entry point's default export is a `WorkerEntrypoint` class, with
    the methods on its prototype.
  - `examples/svc_check` binds a Worker to itself. It checks fetch,
    methods (including 2^40+1 and an exception raised by a method), JS
    calls, an unknown method, and the Cache API, under both compilers.
- **Calls on stubs** go through `Cloudflare_js.meth_call`
  (`o[m](...args)`). `Js.Unsafe.meth_call` uses
  `Function.prototype.apply`, which an RPC stub takes for a remote method
  named `apply`.

### Typed RPC to TypeScript Workers

`gen-env.sh wrangler.toml DIR target/wrangler.toml…` takes the
configurations of the Workers that service bindings point to. With them,
`wrangler types` types each such binding as
`Service<typeof import("…/src/index").default>`.
- `workers/extract/targets.mjs` extracts the target's TypeScript source.
  The checker infers unannotated parameter and return types; private
  members are skipped.
- `cfgen-env` then generates, in `env.ml`, a module with one function per
  RPC method of the target's entrypoint class (e.g.
  `Env.Calc.add : Calc.t -> float -> float -> float Lwt.t`). Its types
  come from the same generator as the runtime bindings.
  - Every function returns `Lwt.t`: RPC calls always return promises.
  - `fetch`, `queue` and the other handlers are not methods.
  - `Env.Calc.service` gives the plain `Service_binding.t`.
- Types imported from the target's other local modules are followed;
  types from libraries become JSON values. Bindings to OCaml Workers stay
  untyped `Service_binding.t`s: share `Cloudflare_rpc.Method`s between
  the two instead.
- `examples/rpc_check` (an OCaml Worker and a TypeScript Worker in one
  `wrangler dev` session) checks, under both compilers:
  - an inferred return type;
  - an optional argument;
  - interface arguments and results;
  - a tagged union;
  - an inferred array;
  - an exception thrown in TypeScript;
  - `fetch` through the same binding.

### Durable Objects

`Cloudflare_durable_object` (`cloudflare-worker.durable-object`) both calls
Durable Objects and implements them in OCaml.

- **Callers:** `Namespace` (`id_from_name`, `id_from_string`,
  `new_unique_id`, `get`, `get_by_name`) gives a stub. `Stub.fetch` sends
  it a request, and `Stub.call` calls a method.
- **Methods** are `Cloudflare_rpc` methods.
- **Implementation:** `define "Counter" (fun state env -> instance ~fetch
  ~alarm ~methods ())`, before `Cloudflare_worker.run`.
  - The class must also be exported by the bundle: `worker-bundle
    --durable-object Counter`, since JS classes are exported statically.
  - The JS class creates one OCaml instance per object, and puts the
    methods on its prototype on first use, where workerd's RPC looks for
    them.
  - Several objects can share an isolate, and so the OCaml globals: keep
    per-object state in the closure.
- **`State` and `Storage`:**
  - key-value storage (values through jsont);
  - alarms (times in ms, as floats);
  - SQL (`Storage.Sql.exec`/`run`, synchronous, with D1's parameter type;
    `transaction_sync` rolls back if its function raises);
  - `block_concurrency_while`, `wait_until`.
- **Errors:** an exception inside the object reaches an OCaml caller as
  `Cloudflare_lwt.Error (Runtime "Failure(...)")`, and workerd logs it.
- `examples/do_check` checks all this in local workerd, under both
  compilers:
  - isolation between objects;
  - persistence across requests;
  - ids;
  - a value of 2^40+1, exact under wasm;
  - an exception raised in the object;
  - fetch;
  - storage listing;
  - SQL, including a rolled-back transaction and an SQL error;
  - an alarm firing.

## KV, R2, D1, Queues and Workers AI: one interface, two ways in

Each signature has an implementation over Worker bindings
(`cloudflare-worker`) and one over the REST API (`cloudflare-services`,
which works anywhere `Cloudflare_lwt` does; with Eio and Async, see
`cloudflare-services-eio` and `cloudflare-services-async` in
[Eio and Async](#eio-and-async)). Code written against the signature, and
its `Io` submodule (the implementation's I/O library), runs with any of
them; code that uses Lwt directly constrains it
(`S with type 'a Io.t = 'a Lwt.t`). Each signature covers what both ways
support.

- **KV** (`Cloudflare_kv.S`): `get`, `get_with_metadata`, `put`, `delete`
  and `list`, plus `get_json`, `put_json` and `fold_keys` from `Make`.
  - `list` limits must be between 10 and 1000, because the REST API rejects
    smaller ones.
  - KV is eventually consistent. A read just after a delete can still see
    the old value, and on the edge so can the binding's `list`.
- **R2** (`Cloudflare_r2.S`): `head`, `get`, `put ?content_type`, `delete`,
  `list ?prefix ?delimiter`.
  - Custom metadata exists only on the binding (`put_with_metadata`).
    Streaming is outside the signature, in each implementation's own
    terms: `R2_binding` (JS streams), `R2_rest` (`Lwt_stream`),
    `Cloudflare_services_eio.R2` (flows), `Cloudflare_services_async.R2`
    (pipes).
  - Sizes are floats, since they can exceed wasm_of_ocaml's 31-bit ints.
- **D1** (`Cloudflare_d1.S`): `all` and `first` decode rows with a jsont
  codec, plus `run` and `batch` (one transaction).
  - REST accepts typed parameters, although the spec only declares
    strings.

- **Queues** (`Cloudflare_queues.Producer`): `send` and `send_batch` of
  text or JSON payloads, over the binding (`Queue_binding`, plus
  `send_bytes`) or REST (`Queue_rest`).
  - Consumers are a Worker `queue` handler (`Cloudflare_worker.run ~queue`,
    with `Queue_batch` for per-message `ack`/`retry`), or an HTTP pull
    consumer (`Queue_rest.pull`/`ack`).
  - Both give the same message type, whose `attempts` starts at 1. The REST
    API counts previous attempts from 0; `Queue_rest` adds 1.
  - `examples/queue_check` checks the Worker producer and consumer locally
    (text, JSON, bytes, a batch, a retry), and REST push and pull live
    (queue `cfgen-queue-check`).

- **Workers AI** (`Cloudflare_ai.S`): `run` with a `Model.t` (a name and
  jsont codecs for its input and output), `run_json` for any model, and
  `run_bytes` for binary outputs (images, audio).
  - It works over the binding (`Ai_binding`) or REST (`Ai_rest`,
    `POST /accounts/{id}/ai/run/{model}`).
  - `Text_generation` (chat messages, `max_tokens`, `seed`) and
    `Embeddings` cover common tasks. Text generation decodes both output
    formats: `{"response": …}` (older models) and OpenAI's chat completions
    (`choices[0].message.content`, newer ones).
  - `Ai_binding.stream_text` and `Ai_rest.stream_text` stream generated
    text, chunk by chunk (`string Lwt_stream.t`), from the model's
    server-sent events (`Cloudflare_ai.Text_stream`). They're Lwt-only,
    outside `Cloudflare_ai.S`.
  - Calls are billed, also from `wrangler dev`, where the binding is
    always remote.
  - `examples/ai_check` ran live on 2026-11-28: text generation (granite
    4.0 micro), embeddings, a sentiment model through `run_json`, and an
    unknown model. It ran natively over REST, and through the binding and
    over REST from a Worker (js and wasm), with identical results.
    Streamed text (7 chunks) and `run_bytes` (speech from
    `@cf/deepgram/aura-1`, an MP3) were also checked live, the same three
    ways, under both compilers. `test/test_ai_rest` checks the requests,
    the decoding of both output formats, and the event parser.
  - Model names can work over REST but not through the binding:
    `@cf/meta/llama-3.1-8b-instruct` still answers over REST, but the
    binding maps it to a deprecated variant (error 5028).

`examples/{kv,r2,d1,ai}_check/check.ml` is one scenario per service, run
through each implementation and in each environment (see "Checks" below).

## The generator

`gen-api.sh` regenerates `api/` from `spec/openapi.json` (pinned, see
`spec/VERSION`) and `overrides.json`. The output is committed, so building
the packages needs neither. CI checks that regenerating changes nothing.

- **Docs:** descriptions are Markdown, converted to odoc. All 49,865
  descriptions and summaries convert with no odoc warning (`doccheck/`).
  Operation docs include the request line, accepted token permissions,
  plan availability and `@param` for each parameter. Field docs include
  the spec's example value.
- **Schemas:**
  - `allOf` is flattened, merging properties defined in several branches.
  - `oneOf`/`anyOf` become variants when a tag can be inferred (a
    property with a one-value enum in every case), with an `Other`
    fallback for tags added later.
    - `Other` holds the unknown object's members, tag included, and encodes
      back to them.
    - jsont does not pass the tag to case decoders, so the generated tag
      codec records it on a stack (`Cloudflare_runtime.Tagged`), which
      nested unions use in LIFO order. This costs no measurable decoding
      time.
  - Unions of scalars collapse to the scalar.
  - **Untagged unions** (457) become variants with one constructor per
    alternative, plus `Other of Jsont.json`. Decoding
    (`Cloudflare_runtime.Untagged`) only tries alternatives of the value's
    kind (string, number, object, …), and an enum alternative only for one
    of its values.
    - For objects, it ranks the alternatives by member names: first those
      with all their required members and no unknown one, then those with
      their required members (most known members first), then the rest.
    - The first alternative that decodes wins.
    - `test/test_untagged.ml` covers generated and synthetic cases.
  - **Unions covering every JSON kind, and free-form objects** (330 types)
    stay `Jsont.json`.
- **Operations:** path, query and header parameters become labelled
  arguments.
  - Bodies are JSON with a codec, or raw bytes.
  - Operations that only take multipart bodies are skipped: 25.
- **Lenient decoding:** decoding follows the official Go SDK's leniency.
  A required scalar or list member decodes `null` or absence to its zero
  value, optional members accept both absent and `null`, enums have an
  `Other` case, and unknown members are ignored.
- **`overrides.json`:** corrections to the spec, found against the live
  API. Each is a JSON Merge Patch (RFC 7386) at a JSON pointer. For
  example:
  - a DNS record's `comment` is nullable;
  - deleting a missing R2 object returns `"result": null`;
  - D1 query parameters can be any JSON value, not only strings.

## Checks

All of these were run on 2026-11-27, with read-only or test resources
(zone `vouillon.org`, KV namespace `cfgen-kv-check`, R2 bucket
`cfgen-r2-check`, D1 database `cfgen-d1-check`, queue
`cfgen-queue-check`):

- **REST, natively:**
  - DNS records with offset and cursor pagination;
  - error decoding (404, 9106);
  - TLS rejection of bad certificates (badssl.com), for both the curl and
    cohttp backends;
  - the KV, R2 and D1 scenarios.
- **Bindings, in local workerd:** the KV, R2 and D1 scenarios, and
  streaming (25 MB), under both js_of_ocaml and wasm_of_ocaml.
- **REST, from inside Workers:** the KV, R2 and D1 scenarios, under both
  compilers.
- **Worker-only APIs, in local workerd** (2026-11-28), under both
  compilers: Durable Objects (`do_check`), service bindings and the Cache
  API (`svc_check`), Analytics Engine and rate limiting (`ai_check`), and
  initialisation failures (`init_check`), WebSockets (`ws_check`).
- **Workers AI, live** (2026-11-28): natively over REST, and from a Worker
  through the binding and over REST.
- **On Cloudflare's edge**, re-checked on 2026-11-28 with the current
  entry point (top-level `await`, `WorkerEntrypoint` default export).
  Release builds: wasm 130 KiB gzipped, 22 ms startup; js 83 KiB, 14 ms.
  Right after a deploy, some routes answer with error 1042 for a few
  seconds, and cron triggers take a few minutes to start.
  - the KV Worker's routes, `waitUntil`, and a cron trigger;
  - the KV scenario through the binding and through REST;
  - streaming with real R2 (10 MB), last checked on 2026-11-27, with the
    earlier entry point.
- **Worker features on the edge** (2026-11-28, wasm builds, temporary
  Workers deleted after):
  - Durable Objects (`do_check`): the same results as locally. The only
    exception is `fetch` to `localhost:1`, which gets a response there.
  - WebSockets, with real hibernation (`ws_check`).
  - Workflows (`wf_check`): a retried step, sleep, an event, a
    non-retryable failure, termination.
  - HTMLRewriter (`html_check`).
  - Service bindings and the Cache API (`svc_check`); the cache works on
    `workers.dev`.
  - Typed RPC to a TypeScript Worker (`rpc_check`).
  - Not on the edge:
    - tail Workers and Containers need the Workers Paid plan;
    - email needs Email Routing on a zone.
- **`dune test`:** fixture tests of decoding, encoding and request
  building.
- **Zone settings, live** (`tools/zone_settings`, `tools/decode_items`):
  all 56 settings of a real zone decode, a union of 67 tagged cases. One
  needed an override (`proxy_read_timeout` comes as a string). 8 are not
  in the spec and decode to `Other` with their `id`: `ech`, `minify`,
  `mobile_redirect`, `pq_keyex` and others.

`bench/` compares jsont with yojson for decoding natively, in js_of_ocaml
and in wasm_of_ocaml (`bench/RESULTS.md`). jsont is not faster inside
Workers; it was chosen for its single codec description and its error
locations.

## Layout

- `gen/`: the generators.
  - `markdown_odoc.ml`: Markdown to odoc.
  - `normalise.ml`: OpenAPI to an intermediate representation.
  - `emit.ml`: `.mli`/`.ml` output.
  - `overrides.ml`: applies `overrides.json`.
  - `main.ml`: `--tree` generates `api/`.
  - `ts_schema.ml`, `workers_emit.ml`, `workers_gen.ml`: `cfgen-workers`,
    Worker bindings from TypeScript declarations (`worker/generated/`),
    also used by `cfgen-env` for typed RPC.
- `api/`: the generated API, one directory and library per area.
- `runtime/`: `Cloudflare_runtime`; `runtime/lwt/`: `Cloudflare_lwt` and
  its backends; `runtime/eio/`: `Cloudflare_eio`; `runtime/async/`:
  `Cloudflare_async`.
- `services/{kv,r2,d1,queues,ai}/`: the signatures, with `rest/` and
  `binding/` implementations.
- `worker/`: `Cloudflare_worker`, `stream/`, `rpc/`, `service/`,
  `durable_object/`, `workflow/`, `html_rewriter/`, `generated/`, `analytics_engine/`, `rate_limit/`, `js/`
  (`Cloudflare_js`, helpers for bindings), `bundle/` (`worker-bundle`),
  `shim/`, `env/` (`cfgen-env`) and `gen-env.sh`.
- `workers/`: the Workers runtime declarations.
  - `types/runtime.d.ts`, from `wrangler types`.
  - `extract/`: the TypeScript-to-JSON extractor and a census of the
    methods.
  - `kv_test/`: the first, hand-written Brr KV binding.
  - `README.md`: notes on generating these bindings.
- `examples/`:
  - `lwt_demo`: one demo, natively and in a Worker;
  - `robust_check`: retries and timeouts against `fault_server.py`, with
    every runner;
  - `live_check`: Eio and Async against the live API;
  - `{kv,r2,d1,queue}_check`: the service scenarios;
  - `do_check`: Durable Objects;
  - `svc_check`: service bindings and the Cache API;
  - `ws_check`: WebSockets, with hibernation;
  - `ai_check`: Workers AI, Analytics Engine and rate limiting;
  - `init_check`: initialisation failures;
  - `gen_check`: the generated bindings;
  - `wf_check`: Workflows;
  - `html_check`: HTMLRewriter;
  - `container_check`: Containers (needs Docker);
  - `rpc_check`: typed RPC to a TypeScript Worker;
  - `email_check`: receiving and sending email;
  - `tail_check`: a tail Worker;
  - `vec_check`: Vectorize, against a real index;
  - `stream_check`.
- `test/`, `tools/decode_live`, `bench/`, `doccheck/`.

## Not done yet

- **Generated bindings not checked yet:** Browser Rendering, AI Search,
  Media, Agent Memory, Analytics Engine SQL and Workers for Platforms are
  only type-checked. They need remote resources, or more local setup. Generating their bindings from
  `workers/` is still to do, as are docs for bindings that have none
  (KV, R2, …).
- **The wasm_of_ocaml loader shim** (`worker/shim/`). A prototype on a
  js_of_ocaml branch (`loader-hooks`) removes the need for it: a `load`
  hook, workerd detection, ES-module output, and rejecting on
  initialisation failures.
