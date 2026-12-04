# Writing Workers

A **Worker** is a program that Cloudflare runs on its servers, close to
the users, in response to events: HTTP requests, cron triggers, queue
messages, emails. Workers are usually written in JavaScript. The
`cloudflare-worker` package lets you write them in OCaml, compiled to
JavaScript with js_of_ocaml or to WebAssembly with wasm_of_ocaml.

This guide uses Lwt. [Workers with Eio](workers-eio.md) shows the same
in direct style.

## A first Worker

This Worker answers every request with a greeting:

```ocaml
let () =
  Cloudflare_worker.run
    ~fetch:(fun req _env _ctx ->
      Lwt.return (Cloudflare_worker.Response.text ("Hello from " ^ Cloudflare_worker.Request.path req)))
    ()
```

`Cloudflare_worker.run` registers the Worker's **handlers**, the
functions that the runtime calls for each event. A `fetch` handler takes
the request, the Worker's **environment** and its execution context, and
returns a response. The environment holds the Worker's **bindings**: the
KV namespaces, databases, secrets and other resources that the Worker's
configuration gives it access to.

Call `run` once, at the end of the program's initialisation. A Worker
that does not call it fails to start.

## Building and bundling

Build the program with js_of_ocaml or wasm_of_ocaml, then turn the output
into a directory that wrangler can run, with `worker-bundle`. These
`dune` rules do both, for the two compilers:

```dune
(executable
 (name worker)
 (modes js wasm)
 (libraries cloudflare-worker openapi-lwt-js lwt)
 (js_of_ocaml (flags (:standard --effects=disabled)))
 (wasm_of_ocaml (flags (:standard --effects=disabled))))

(rule
 (targets (dir dist))
 (deps worker.bc.wasm.js worker.bc.wasm.assets)
 (action (run %{bin:worker-bundle} worker.bc.wasm.js dist)))

(rule
 (targets (dir dist-js))
 (deps worker.bc.js)
 (action (run %{bin:worker-bundle} worker.bc.js dist-js)))
```

The rules' targets are directories, so `dune-project` needs
`(using directory-targets 0.1)`. Without it, dune reports "Unexpected
list". `dist/` then holds the WebAssembly Worker and `dist-js/` the
JavaScript one. Point wrangler's `main` at `dist/index.js`, the
**entry point**: it loads the OCaml program, waits for its
initialisation, and passes each event to its handlers.

**The effects mode.** The libraries use no effect handlers. A Worker
that uses none either, such as a Lwt Worker, builds with
`--effects=disabled`, with both compilers. A Worker that uses them, such
as one written with Eio, builds with `--effects=cps`. With
`--effects=jspi`, effect handlers fail inside request handlers.
`--effects=double-translation` would make an Eio Worker faster under
wasm_of_ocaml, since only the code that runs under an effect handler
pays for it, but no released wasm_of_ocaml accepts it yet (6.5.0 refuses
it).

`examples/kv_counter` and `examples/do_counter` are complete Workers,
with their `dune` and `wrangler.toml` files.

## The typed environment

`cloudflare-gen-env`, from the `cloudflare-gen` package, reads the
Worker's wrangler configuration and writes an `Env` module, with one
function per binding. Run it in the Worker's directory:

```sh
npm install --save-dev wrangler typescript
cloudflare-gen-env --wrangler wrangler.toml .
```

For a configuration with a KV namespace `COUNTS`, the generated
`env.mli` reads:

```ocaml skip
type t = Cloudflare_worker.env

val counts : t -> Cloudflare_worker.Kv.t
(** KV namespace [COUNTS]. *)
```

`cloudflare-gen-env` runs `wrangler types`, then reads its output with
the project's TypeScript compiler: hence the two npm packages. Bindings
that have an OCaml implementation get their OCaml type: KV, R2, D1,
queue producers, Durable Object namespaces, services, Workers AI,
Analytics Engine, rate limiters, and the
[generated bindings](generated-bindings.md). A variable becomes a
string, and any other binding a raw JavaScript value.

Without `Env`, `Cloudflare_worker.Kv.of_env env "COUNTS"` gives the same
namespace, and `Cloudflare_worker.var env "NAME"` reads a variable or a
secret.

## Requests and responses

`Request` reads the request: its method, path, query parameters, headers
and body. `Response` builds the answer: text, bytes, JSON or a stream.
This handler stores a note sent as JSON, and answers with a 400 when the
body does not decode:

```ocaml
type note = { title : string; body : string }

let note_jsont =
  Jsont.Object.map (fun title body -> { title; body })
  |> Jsont.Object.mem "title" Jsont.string ~enc:(fun n -> n.title)
  |> Jsont.Object.mem "body" Jsont.string ~enc:(fun n -> n.body)
  |> Jsont.Object.finish

let notes req env _ctx =
  let open Lwt.Syntax in
  let module W = Cloudflare_worker in
  match (W.Request.meth req, W.Request.query req "id") with
  | "PUT", Some id -> (
      let* body = W.Request.body req in
      match Cloudflare_runtime.decode_json note_jsont body with
      | Error msg -> Lwt.return (W.Response.text ~status:400 msg)
      | Ok note ->
          let+ () = W.Kv.put_json (Env.kv env) note_jsont id note in
          W.Response.make ~status:204 "")
  | "GET", Some id -> (
      let+ note = W.Kv.get_json (Env.kv env) note_jsont id in
      match note with
      | Some note -> W.Response.json note_jsont note
      | None -> W.Response.text ~status:404 "no such note")
  | _ -> Lwt.return (W.Response.text ~status:400 "expected GET or PUT, with ?id=")
```

JSON goes through [jsont](https://erratique.ch/software/jsont) codecs,
such as `note_jsont`. `Cloudflare_runtime.decode_json` gives a one-line
error with the path of the bad value, such as `Expected string but found
number (at .title)`, fit for a 400 response. `Request.json` decodes the
body too, but raises on failure: use it when a bad body is not the
client's error.

## Outgoing requests and the Cache API

`Cloudflare_worker.fetch` sends a request. `Cache` keeps responses in
the data centre, keyed by URL. This handler serves a page from the cache,
and fetches it on a miss:

```ocaml
let cached_fetch req _env _ctx =
  let open Lwt.Syntax in
  let module W = Cloudflare_worker in
  let cache = W.Cache.default () in
  let* hit = W.Cache.match_ cache req in
  match hit with
  | Some response -> Lwt.return response
  | None ->
      let* response = W.fetch (W.Request.make "https://example.com/") in
      let+ () = W.Cache.put cache req (W.Response.clone response) in
      response
```

A body can be read only once, and `Cache.put` reads it: cache a clone,
and send the original. A network failure of `fetch` raises
`Cloudflare_lwt.Error`. An HTTP error status is a response like any
other.

## Streams

A **stream** is a JavaScript `ReadableStream` of bytes, wrapped as a
`Cloudflare_stream.t`, from the library `cloudflare-worker.stream`. A stream can go from a source to a response
without its bytes entering OCaml's memory. This handler serves an R2
object that way:

```ocaml
let serve_file req env _ctx =
  let open Lwt.Syntax in
  let module W = Cloudflare_worker in
  let+ o = W.R2.get_stream (Env.files env) (W.Request.path req) in
  match o with
  | Some (_info, body) -> W.Response.stream body
  | None -> W.Response.text ~status:404 "not found"
```

`Cloudflare_stream` also reads streams chunk by chunk (`iter`, `fold`,
`to_string`), and makes them from OCaml: `of_chunks` takes a function
that produces the next chunk on demand, and `of_lwt_stream` an Lwt stream.

## Calling the REST API

In a Worker, `Cloudflare_lwt` sends REST API requests with `fetch`: link
`openapi-lwt-js`. This handler reads the API token from the Worker's
secret `CLOUDFLARE_API_TOKEN`, and lists the zones of the account:

```ocaml
let zones _req env _ctx =
  let open Lwt.Syntax in
  let client = Cloudflare_lwt.Client.from_env ~getenv:(Cloudflare_worker.var env) () in
  let+ zones = Cloudflare_lwt.Client.all client (Cloudflare_api_zones.list ()) in
  Cloudflare_worker.Response.text
    (String.concat "\n" (List.map (fun (z : Cloudflare_api_zones.Zone.t) -> z.name) zones))
```

`examples/dns_records` runs the same code natively and in a Worker.

## KV, R2, D1, Queues and Workers AI

`Cloudflare_worker.Kv`, `R2`, `D1`, `Queues` and `Ai` use the Worker's
bindings. They implement the interfaces of [Services](services.md), so
code written against those runs natively too. `examples/notes` uses four
of them: a JSON API on D1, with a KV cache, R2 attachments
and a queue.

## Other events

Besides `fetch`, `run` takes a `scheduled` handler, called by cron
triggers, and a `queue` handler, which consumes batches of queue
messages:

```ocaml
let () =
  Cloudflare_worker.run
    ~scheduled:(fun event _env _ctx ->
      print_endline ("cron: " ^ event.cron);
      Lwt.return ())
    ~queue:(fun batch _env _ctx ->
      let module B = Cloudflare_worker.Queue_batch in
      List.iter
        (fun m ->
          match (B.message m).body with
          | `Text s -> print_endline s; B.ack m
          | _ -> B.retry ~delay_seconds:60 m)
        (B.messages batch);
      Lwt.return ())
    ()
```

A message that the handler neither acknowledges nor retries is
acknowledged if the handler succeeds, and retried if it fails.
`print_endline` writes to the Worker's logs.

The third argument of each handler is the **execution context**.
`Cloudflare_worker.wait_until ctx p` keeps the Worker alive until `p`
terminates, after the response is sent: use it for work the response
does not wait for, such as logging to another service.

[Email](#email) and [tail Workers](#tail-workers) have handlers of their
own, registered by their libraries.

## When a handler fails

An exception that escapes a `fetch` handler is logged, and the client
gets a 500. One that escapes a `scheduled` or `queue` handler is logged
and fails the invocation, so a queue batch is retried.

An OCaml exception never reaches JavaScript as it is: it would be
unreadable there, an array under js_of_ocaml and an opaque
`WebAssembly.Exception` under wasm_of_ocaml. The libraries turn it into
a JavaScript `Error` named `OCamlException`, whose message is
`Printexc.to_string` of the exception. This applies to handlers,
`wait_until` and the streams that OCaml produces. A callback that you
wrap yourself with `Js.wrap_callback` does not get this treatment.

**At startup.** The entry point waits for the OCaml program's
initialisation before taking any request. If initialisation raises, or
never calls `run`, the Worker fails to start, rather than failing each
request. The logs show the exception, or "Top-level await in module is
unsettled" when `run` was never called.

Workers forbid random numbers, timers and I/O during initialisation,
outside any handler. Do these inside handlers, including seeding
`Random`.

## WebSockets

A WebSocket server makes a pair of sockets, answers the request with one
end, and keeps the other. This one echoes every message:

```ocaml
let echo _req _env _ctx =
  let module Ws = Cloudflare_worker.Websocket in
  let client, server = Ws.pair () in
  Ws.accept server;
  Ws.on_message server (fun msg -> Ws.send server msg; Lwt.return ());
  Lwt.return (Cloudflare_worker.Response.websocket client)
```

Messages are `Text of string` or `Binary of string`. The `on_message`,
`on_close` and `on_error` handlers are called one at a time, in order.
`send_json` and `json` send and decode JSON messages.

A Worker can be a client too: `Websocket.connect url` sends the request
with `Upgrade: websocket`. Its `~fetch` argument sends it elsewhere, such
as to a Durable Object.

In a Durable Object, sockets can **hibernate**: the object is evicted
from memory while the connections stay open, and the next message wakes
it up. See [Durable Objects](durable-objects.md#websockets-that-hibernate).

## HTMLRewriter

`Cloudflare_html_rewriter` (library `cloudflare-worker.html-rewriter`)
rewrites HTML as it streams through the Worker, with CSS selectors. This
handler fetches a page, marks its outgoing links `nofollow`, and removes
its scripts:

```ocaml
let rewrite req _env _ctx =
  let open Lwt.Syntax in
  let module H = Cloudflare_html_rewriter in
  let rewriter =
    H.create ()
    |> H.on "a[href^='http:']" ~element:(fun a ->
           H.Element.set_attribute a "rel" "nofollow";
           Lwt.return ())
    |> H.on "script" ~element:(fun s -> H.Element.remove s; Lwt.return ())
  in
  let+ page = Cloudflare_worker.fetch req in
  H.transform rewriter page
```

Handlers can also wait, for instance for a `fetch`: the rewriter
suspends the stream until they are done. Inserted content is `Text`,
which is escaped, `Html`, inserted as it is, or a `Stream`. `on_document`
adds handlers for the doctype, comments, text and end of the whole
document.

An exception in a handler makes the response body fail. On Cloudflare,
the status and headers are already sent by then, so the client sees a
200 with a body cut short. `wrangler dev` answers with a 500 instead.

## Email

A Worker can receive the emails that Cloudflare's Email Routing sends
it. `Cloudflare_email` (library `cloudflare-worker.email`) registers the
`email` handler. This one rejects spam, and forwards the rest:

```ocaml
let () =
  Cloudflare_email.handle (fun msg _env _ctx ->
      if Cloudflare_email.header msg "subject" = Some "spam" then (
        Cloudflare_worker_bindings.Incoming_email.set_reject msg "no, thanks";
        Lwt.return ())
      else Lwt.map ignore (Cloudflare_email.forward msg "me@example.com"))
```

Call `handle` before `Cloudflare_worker.run`. Messages are
`Cloudflare_worker_bindings.Incoming_email.t`s, a
[generated binding](generated-bindings.md), from the library
`cloudflare-worker.bindings`. They also have `reply`, and
`raw` for the whole message as a stream.

To send email, use a `send_email` binding. The message is a raw RFC 5322
message, made with `Cloudflare_email_message.make`, from the library
`cloudflare-worker.email-message`:

```ocaml
let notify env text =
  let raw =
    String.concat "\r\n"
      [ "From: worker@example.com"; "To: me@example.com"; "Subject: Notification";
        "Message-ID: <notification@example.com>"; ""; text ]
  in
  Lwt.map ignore
    (Cloudflare_worker_bindings.Send_email.send_message (Env.mail env)
       (Cloudflare_email_message.make ~from:"worker@example.com" ~to_:"me@example.com" raw))
```

## Tail Workers

A **tail Worker** receives, after each invocation of other Workers, what
happened during it: the event, the logs, uncaught exceptions and the
outcome. The Workers to watch name it in their `tail_consumers`.
`Cloudflare_tail` (library `cloudflare-worker.tail`) registers its
handler. This one prints the exceptions:

```ocaml
let () =
  Cloudflare_tail.handle (fun items _env _ctx ->
      let module T = Cloudflare_worker_bindings.Trace_item in
      List.iter
        (fun item ->
          List.iter (fun (e : T.Trace_exception.t) -> prerr_endline e.message) (T.exceptions item))
        items;
      Lwt.return ())
```

## TCP sockets

`Cloudflare_socket` (library `cloudflare-worker.socket`) opens outgoing
TCP connections, for instance to a database. This function sends a
request and reads the answer until the server closes the connection:

```ocaml
let ask ~host request =
  let open Lwt.Syntax in
  let s = Cloudflare_socket.connect (host ^ ":7") in
  let* () = Cloudflare_socket.write s request in
  let* () = Cloudflare_socket.close_write s in
  let* answer = Cloudflare_socket.read_all s in
  let+ () = Cloudflare_socket.close s in
  answer
```

`connect` returns at once. If the connection fails, `opened` and
`closed` fail with the reason, and reads fail too. Failures are
`Cloudflare_lwt.Error (Runtime msg)`. `close_write` closes this side
only: the server sees the end of its input and can still answer.

- **Reading:** `read` gives the next chunk, `read_all` everything until
  the server closes its side. `readable` gives the incoming bytes as a
  stream, to pass on as a response body.
- **TLS:** `` connect ~secure_transport:`On `` uses TLS from the start. With
  `` `Starttls ``, `start_tls` upgrades the connection later and
  returns the new socket. A failed handshake makes reads and writes fail
  with "internal error", and the reason is only in the Worker's logs.
- **Hyperdrive:** `Cloudflare_worker_bindings.Hyperdrive.connect` gives a
  `Cloudflare_socket.t` connected to the database.

Cloudflare does not allow connections to port 25. Locally, `wrangler dev`
lets Workers connect to local addresses, and trusts the CA certificates
in `NODE_EXTRA_CA_CERTS`, which lets you test TLS against a local
server.

## Analytics Engine and rate limiting

`Cloudflare_worker` has two more bindings. `Analytics_engine` writes
data points to a dataset, which you then query with SQL. `Rate_limit`
counts requests per key, and says whether a request is within the limit
set in the configuration:

```ocaml
let limited req env _ctx =
  let open Lwt.Syntax in
  let module W = Cloudflare_worker in
  let ip = Option.value (W.Request.header req "cf-connecting-ip") ~default:"unknown" in
  let* ok = W.Rate_limit.limit (Env.limiter env) ip in
  W.Analytics_engine.write_data_point (Env.analytics env) ~indexes:[ ip ]
    ~blobs:[ W.Request.path req ] ~doubles:[ (if ok then 1. else 0.) ];
  Lwt.return
    (if ok then W.Response.text "welcome" else W.Response.text ~status:429 "slow down")
```

`write_data_point` returns at once, and the point is written in the
background.
