# Writing Workers

Cloudflare Workers in OCaml, compiled with js_of_ocaml or wasm_of_ocaml.

## Basics

```ocaml
let () =
  Cloudflare_worker.run
    ~fetch:(fun req env _ctx ->
      let open Lwt.Syntax in
      let* v = Cloudflare_worker.Kv.get (Env.kv env) (Cloudflare_worker.Request.path req) in
      Lwt.return (Cloudflare_worker.Response.text (Option.value ~default:"not found" v)))
    ()
```

- **Building:** build the program with js_of_ocaml or wasm_of_ocaml. A dune
  rule turns the output into a Worker directory with `worker-bundle` (see
  the [README](../README.md#getting-started), or
  `examples/kv_counter/dune` and `examples/do_counter/dune`: `dist/` is the
  wasm build, `dist-js/` the js build). The rule's target is a directory:
  `dune-project` needs `(using directory-targets 0.1)` (without it, dune
  says "Unexpected list"). The bundle includes the entry point
  and the wasm_of_ocaml loader shim (`worker/shim/`).
  - The entry point waits for OCaml initialisation with a top-level
    `await`. If initialisation fails, or never calls
    `Cloudflare_worker.run`, the Worker fails to start instead of failing
    each request. `checks/init_check` shows each case:
    - wasm, an exception: `Fatal error: exception Failure("…")`, then "Top-level
      await in module is unsettled".
    - js, an exception: `OCamlException: OCaml exception during
      initialisation: Failure("…")`. `worker-bundle` wraps js_of_ocaml output
      so that the raw exception (an array, shown as "[object Array]") becomes
      a JS `Error`.
    - `run` never called: "Top-level await in module is unsettled".
    - wasm, a module that cannot be instantiated (e.g. a library whose
      primitives have no wasm implementation, in dev builds): the
      `LinkError`. The shim reports it: the loader's own promise is not
      awaited, and workerd fires no `unhandledrejection` event during
      startup.
- **Typed environment:** `cloudflare-gen-env --wrangler wrangler.toml DIR` (from
  the `cloudflare-gen` package), run in the Worker's project directory, writes
  `env.ml`/`env.mli`, with typed accessors for the Worker's bindings, from
  `wrangler types`. Bindings with an OCaml implementation get their OCaml
  types (see "Other bindings" for the list); variables become strings. The
  project needs wrangler and TypeScript from npm
  (`npm install --save-dev wrangler typescript`): `cloudflare-gen-env` runs
  `wrangler types`, then its TypeScript extractor with the project's
  TypeScript. In this repository, `worker/gen-env.sh` does the same.
  `examples/kv_counter` and `examples/do_counter` use it.
- **`Cloudflare_worker`:** `run ~fetch ~methods ~scheduled ~queue`, `Request`
  and `Response` (bytes, text, JSON with jsont, streams; `Request.make` and
  the `Response` accessors for outgoing requests), `fetch`, `wait_until`,
  `var`, the Cache API (`Cache.default`, `open_`, `match_`, `put`,
  `delete`), WebSockets (see below), and built-in bindings (`Kv`, `R2`,
  `D1`, `Queues`, `Ai`, `Service`, `Rate_limit`, `Analytics_engine`). An
  exception escaping a handler is logged and answered with a 500.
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
  - `checks/exn_check` shows each case.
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
style, with Eio fibers scheduled by eio_js.

> **Not installable from opam yet.** eio_js (`js_of_ocaml-eio`,
> `eio_js_backend`) is not released, so `cloudflare-worker.eio` and its
> sublibraries are only built when it is installed by hand, e.g. pinned
> from <https://github.com/vouillon/eio_js> (branch `js-promise`), as CI
> does. Without it, `cloudflare-worker` installs without them, and the Eio
> checks are skipped.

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
- **Services:** `Kv`, `R2`, `D1`, `Queues` and `Ai` over the bindings (the
  same `t`s as `Cloudflare_worker.Kv` and the others, so `cloudflare-gen-env`'s typed
  environments work as they are), and `Rest.Kv`, `Rest.R2`, … over the
  REST API (`fetch`). Their `Io` is direct style, so code written against
  the service signatures runs with them: `checks/eio_worker_check` runs
  the KV, R2 and D1 scenarios of `checks/{kv,r2,d1}_check`.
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
  - `checks/do_eio_check` runs the scenario of `checks/do_check`
    (methods, ids, errors, `fetch`, storage, SQL, alarms) and this
    coordination, in local workerd and on the edge (wasm and js). On the
    edge, the coordination worked in all 10 tries: requests to one object
    reach the same instance, whatever the isolate of their callers.
- **Streams:** `Stream` reads and writes JavaScript streams from fibers
  (`reader`, `iter`, `fold`, `to_string`, `of_chunks`); `R2.get_stream` and
  `R2.put_stream` use them.
- **Also in direct style:** `Request.body` and `json`, `Response.body`;
  `Websocket` (event handlers run in new groups of fibers; `connect`);
  `Cache`; the Worker's own RPC methods (`Rpc.implement`, `run ~methods`)
  and service bindings (`Service`); `Ai.stream_text` and
  `Rest.Ai.stream_text`, which give the generated text piece by piece;
  TCP sockets (`Socket`); and the R2 binding's object details, ranged and
  conditional reads, writes with options, and multipart uploads (`R2`).
- **The rest of the Workers API:** `cloudflare-worker.eio.bindings` has
  a direct-style version of each module whose functions use Lwt: of the
  generated bindings (`Cloudflare_worker_eio_bindings.Vectorize`, `Cloudflare_worker_eio_bindings.Workflow`,
  `Cloudflare_worker_eio_bindings.Hyperdrive`, …) and of `Cloudflare_html_rewriter`,
  `Cloudflare_workflow` (Workflows written in OCaml), `Cloudflare_email`,
  `Cloudflare_tail` and `Cloudflare_worker.Rate_limit`. `Foo_eio` is `Foo` with its
  types, where each function returning `'a Lwt.t` returns `'a`, and each
  callback (handlers, Workflow steps) is a direct-style function, run in a
  new group of fibers for each call. They are generated at build time by
  `eio-wrap` (`worker/eio/wrap`) from the interfaces: after
  `gen/gen-workers.sh` adds or removes a binding, `dune build
  @worker/eio/bindings/runtest` fails and `dune promote` updates the
  rules. `checks/eio_bindings_check` runs HTMLRewriter, a Workflow, an
  email handler, sending email, Hyperdrive, Hello World and rate limiting
  in direct style, and `checks/eio_tail_check` a tail Worker (fed by
  `checks/tail_check/producer`).
- **CI** builds the Eio libraries and the Eio Workers (both compilers),
  with eio_js pinned from its `js-promise` branch until it is released.
- **Eio flows:** `Cloudflare_worker_eio_flow`
  (`cloudflare-worker.eio.flow`) turns streams and sockets into Eio flows
  and back (`of_stream`, `to_stream`, `of_socket`). It is a library of its
  own because Eio's flows link cstruct (see below);
  `checks/eio_flow_check` uses it.
- **Effects:** build with `--effects=cps` or `--effects=double-translation`.
  JSPI cannot work, since eio_js resumes fibers from JavaScript callbacks.
- **Limits.** Direct-style functions must be called from fibers
  (handlers): outside, waiting raises `Effect.Unhandled`.
  - Under wasm_of_ocaml, cstruct's C primitives are missing: cstruct
    implements them only in JavaScript, for js_of_ocaml (a fork,
    [ocaml-wasm/ocaml-cstruct](https://github.com/ocaml-wasm/ocaml-cstruct),
    branch `wasm`, adds them). So `Cstruct.create`, `Cstruct.blit*` and
    `Cstruct.to_string`, and the Eio functions that use them on flows
    (e.g. `Eio.Buf_read`), fail at run time ("not implemented");
    `Cloudflare_worker_eio_flow` avoids them, and its `new_buffer` and
    `buffer_to_string` replace `Cstruct.create` and `Cstruct.to_string`.
  - Worse, with separately compiled wasm modules (dune's dev profile), a
    Worker that links cstruct does not start: the cstruct module's
    imports cannot be resolved, and the Worker fails to start with a
    `LinkError` (`Import #15 "env" "caml_check_alignment_bigstring":
    imported function does not match the expected type`). Build Workers
    that use `Cloudflare_worker_eio_flow` in release mode for wasm.
    `cloudflare-worker.eio` itself does not link cstruct.
- **Checked** (2026-11-28, local workerd and Cloudflare's edge, wasm with
  double-translation and js with cps): the KV, R2 and D1 scenarios
  through the bindings; the KV scenario over REST (live); overlapping
  requests with sequential and parallel fetches; a request woken by
  another one through an `Eio.Promise`, which then fetches; an exception
  in a handler (500). Locally also: a streamed response, a 1 MiB upload
  read as an Eio flow, 1 MiB through R2 streams, the Cache API, RPC
  methods and `fetch` through a binding of the Worker to itself, a
  WebSocket echo server (with a node client) and a client of it from the
  Worker, AI streaming through the binding and over REST, a TCP socket to
  an echo server, the R2 binding's object options (metadata, checksum,
  ranges, conditions) and a multipart upload, and Eio flows over a
  request body, R2 streams and a socket (`checks/eio_flow_check`).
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
- `checks/ws_check` (run `client.mjs` with Node against `wrangler dev`)
  checks, under both compilers:
  - text and binary echo, and closing with a code;
  - a chat room broadcasting to two clients;
  - the auto-response;
  - tags and attachments;
  - a client leaving;
  - an OCaml client through the stub;
  - hibernation itself: after 15 s idle, workerd answers with a new
    instance, and the attachment survived.

## HTMLRewriter

`Cloudflare_html_rewriter` (`cloudflare-worker.html-rewriter`) rewrites HTML as it
streams through a Worker:
- `create () |> on selector ~element ~comments ~text |> on_document
  ~doctype ~comments ~text ~end_ |> transform response`;
- typed `Element`, `End_tag`, `Text_chunk`, `Comment`, `Doctype` and
  `Document_end`;
- inserted content is `Text` (escaped), `Html`, or a `Stream`.

Handlers return `unit Lwt.t`. The rewriter waits for those still running;
a handler whose thread has already terminated returns nothing to JS, so
synchronous handlers create no promise. Hand-written: the API is
callback-based, which `cloudflare-gen-workers` does not translate.

`checks/html_check` checks, under both compilers:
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

## Email

- **Receiving:** `Cloudflare_email.handle (fun msg env ctx -> …)`
  registers the Worker's `email` handler.
  - Messages are `Cloudflare_worker_bindings.Incoming_email.t` (generated): `from`, `to_`, `raw`,
    `set_reject`, `forward`, `reply` (with a builder) and `reply_message`.
  - `Cloudflare_email` adds `header`, `headers`, `raw_string`, and
    `forward ?headers`.
- **Sending:** `Cloudflare_worker_bindings.Send_email.send` (a builder) or `send_message` (an
  `Cloudflare_email_message.t`, a raw message). `Cloudflare_email_message.make` constructs the
  runtime's `EmailMessage` class: the entry point imports it from
  `cloudflare:email`, since OCaml can't import modules.
- `checks/email_check` checks, under both compilers, with messages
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
- After each invocation of that Worker, it receives `Cloudflare_worker_bindings.Trace_item.t`s
  (generated): the event, logs, uncaught exceptions, outcome, CPU and wall
  time.
- `checks/tail_check` (a JS producer and the OCaml tail Worker in one
  `wrangler dev` session) checks, under both compilers, that the event and
  the logs arrive, with levels and structured arguments.
- wrangler dev's simulation reports no exceptions (and an `ok` outcome)
  even when the producer throws, and no script name. Those fields are
  unchecked: tail Workers need the Workers Paid plan, which the test
  account doesn't have.

## TCP sockets

`Cloudflare_socket` (`cloudflare-worker.socket`) opens outgoing TCP
connections (`connect` from `cloudflare:sockets`), e.g. to a database:

```ocaml
let open Lwt.Syntax in
let s = Cloudflare_socket.connect "db.example.com:5432" in
let* () = Cloudflare_socket.write s request in
let* reply = Cloudflare_socket.read s in   (* the next chunk, or None *)
...
Cloudflare_socket.close s
```

- **Connecting:** `connect ?secure_transport ?allow_half_open
  "host:port"`, or `connect_to ~hostname ~port ()`. It returns at once;
  `opened` gives the addresses once connected, and fails if the
  connection does not succeed (e.g. refused). An invalid address raises
  right away.
- **Reading:** `read` (the next chunk of bytes), `read_all` (until the
  other end closes its side), or `readable`, a `Cloudflare_stream.t`,
  e.g. to send as a response body (also after some `read`s: it then has
  the rest).
- **Writing:** `write` (bytes as strings), `close_write` (a half close:
  the other end sees the end of its stream and can still answer), and
  `close` (both sides; a pending read fails). `closed` waits for
  the end.
- **TLS:** `` ~secure_transport:`On `` from the start, or `` `Starttls ``
  and then `start_tls ?expected_server_hostname`, which returns the new,
  encrypted socket.
- **Hyperdrive:** `Cloudflare_worker_bindings.Hyperdrive.connect` returns a
  `Cloudflare_socket.t` (`Socket` is an external of the generated
  bindings).
- **Failures** are `Cloudflare_lwt.Error (Runtime _)`. A refused
  connection fails `opened` and `closed` with the reason; reads then fail
  with "Stream was cancelled.". A failed TLS handshake (e.g. a
  certificate for another name) fails reads and writes with "internal
  error; reference = …", the reason being only in the Worker's logs.
- **The entry point** imports `connect` from `cloudflare:sockets` and
  sets `globalThis.__cloudflare_connect`, since OCaml can't import
  modules.
- **Local connections:** wrangler dev lets Workers connect to local
  addresses, `localhost` and `127.0.0.1` alike. Its network allows
  public and private addresses, loopback included. It trusts the CA
  certificates in `NODE_EXTRA_CA_CERTS`, so a local TLS server can use a
  certificate from a throwaway CA.
- `checks/socket_check` (`run.sh` starts `echo_server.py` on port 8821
  and wrangler dev on port 8822) checks, under both compilers:
  - writing in pieces, half-closing, reading the echo and the server's
    trailer, the end of the stream, and closing;
  - all 256 byte values, and 256 KiB arriving in several chunks;
  - `readable` after a `read`, as a response body;
  - closing with a read pending, and writing afterwards;
  - a refused connection (`127.0.0.1:1`): `opened`, `closed`, reads and
    writes, and invalid addresses;
  - `localhost` and `127.0.0.1`;
  - TLS from the start, and STARTTLS (with `expected_server_hostname`,
    and a wrong one);
  - `start_tls` on a plain socket;
  - `Cloudflare_worker_bindings.Hyperdrive.connect`, with a local Hyperdrive configuration
    pointing to the echo server (with `sslmode=disable`, the default,
    wrangler dev connects directly, without its proxy).

## Other bindings

- **Analytics Engine** (`Cloudflare_worker.Analytics_engine.write_data_point
  ?indexes ?blobs ?doubles`).
- **Rate limiting** (`Cloudflare_worker.Rate_limit.limit ?delta rl key`, `true` if
  within the limit).
- `checks/ai_check` checks both locally, under both compilers, with
  `wrangler-local.toml` (the configuration without the AI binding). The
  limiter allows 3 calls per key, then refuses. The local Analytics
  Engine accepts everything, even invalid points.
- **`cloudflare-gen-env` types:** KV, R2, D1, Queue (producer), Durable Object
  namespace, service (`Fetcher`, plus typed RPC modules for TypeScript
  Workers—see [RPC and Durable Objects](durable-objects.md)), AI, Analytics
  Engine, rate limiter, and all generated bindings from
  `gen/workers/bindings.json` (see
  [Generated Worker bindings](generated-bindings.md)). Any other binding is
  a raw JS value.
