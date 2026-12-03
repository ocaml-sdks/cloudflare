# RPC, Durable Objects, Workflows and Containers

Workers can call each other, keep state, and run for longer than a
request. This guide covers the libraries for that:

- `Cloudflare_rpc` (library `cloudflare-worker.rpc`) and
  `Cloudflare_worker.Service`, for calls between Workers;
- `Cloudflare_durable_object` (`cloudflare-worker.durable-object`), for
  objects with their own storage;
- `Cloudflare_workflow` (`cloudflare-worker.workflow`), for programs that
  survive restarts;
- the `Container` binding, for containers attached to Durable Objects.

The examples use Lwt. [Workers with Eio](workers-eio.md#durable-objects-in-direct-style)
shows Durable Objects in direct style.

## Typed methods

An **RPC method** is a function of a Worker or a Durable Object that
other Workers can call. You describe a method once, with its name and
the jsont codecs of its argument and result:

```ocaml
let greet = Cloudflare_rpc.Method.v "greet" Jsont.string Jsont.string
```

The same value serves the callers, with `call`, and the implementation,
with `implement`, so both sides agree on the types. Arguments and results
travel as JavaScript values, built from their JSON encoding. A
JavaScript Worker can therefore call an OCaml method as
`stub.greet("Ada")`, and OCaml can call JavaScript methods.

## Calling another Worker

A **service binding** connects a Worker to another one, without going
through the Internet. `Cloudflare_worker.Service.fetch` sends a request to
the other Worker's `fetch` handler, and `Service.call` calls one of its
methods:

```ocaml
let ask_greeter env =
  let open Lwt.Syntax in
  let greeter = Cloudflare_worker.Service.of_env env "GREETER" in
  let+ greeting = Cloudflare_worker.Service.call greeter greet "Ada" in
  Cloudflare_worker.Response.text greeting
```

A Worker written in OCaml exposes its methods with `run ~methods`. An
implementation gets the Worker's environment and context, then the
argument:

```ocaml
let () =
  Cloudflare_worker.run
    ~methods:[ Cloudflare_rpc.implement greet (fun (_env, _ctx) name -> Lwt.return ("Hello, " ^ name)) ]
    ()
```

An exception raised by a method reaches the caller as
`Cloudflare_lwt.Error (Runtime msg)`, with the exception in the message.
`call_js` and `implement_js` take and return raw JavaScript values, for
methods whose types jsont cannot describe.

### Typed calls to TypeScript Workers

When a service binding points to a Worker written in TypeScript,
`cloudflare-gen-env` can generate OCaml functions for its methods. Pass
the target Worker's wrangler configuration after your own:

```sh
cloudflare-gen-env --wrangler wrangler.toml . ../calc/wrangler.toml
```

For a binding `CALC` to a Worker whose entrypoint class `Calc` has a
method `add(a: number, b: number)`, `Env` then has a module `Calc` with
`add : Calc.t -> float -> float -> float Lwt.t`:

```ocaml
let sum env =
  let open Lwt.Syntax in
  let+ s = Env.Calc.add (Env.calc env) 2. 3. in
  Cloudflare_worker.Response.text (Printf.sprintf "%g" s)
```

The types come from the target's TypeScript source, including the types
that TypeScript infers. Interfaces become records, tagged unions become
variants, and types imported from the target's other modules are
followed. Types from libraries become JSON values. Every function returns
an Lwt promise, since RPC calls are asynchronous. `Env.Calc.service`
gives the plain `Service.t`, for `fetch`.

A binding to a Worker written in OCaml stays an untyped `Service.t`:
share the `Method.t` values between the two Workers instead.

## Durable Objects

A **Durable Object** is an instance of a class, identified by a name or
an id, with its own storage. Cloudflare runs each object in a single
place, and while the object reads or writes its storage, no other call
reaches it. An object can therefore hold state that many requests
share, consistently. The class is written in OCaml, in the same program
as the Worker that calls it.

This counter, from `examples/do_counter`, keeps one count per name. No
increment is lost, unlike a counter in KV:

```ocaml
module D = Cloudflare_durable_object

let increment = D.Method.v "increment" Jsont.int Jsont.int

let () =
  D.define "Counter" (fun state _env ->
      let storage = D.State.storage state in
      D.instance
        ~methods:
          [ D.implement increment (fun by ->
                let open Lwt.Syntax in
                let* n = D.Storage.get storage Jsont.int "count" in
                let n = Option.value n ~default:0 + by in
                let+ () = D.Storage.put storage Jsont.int "count" n in
                n) ]
        ())

let count req env _ctx =
  let open Lwt.Syntax in
  let counter = D.Namespace.get_by_name (Env.counter env) (Cloudflare_worker.Request.path req) in
  let+ n = D.Stub.call counter increment 1 in
  Cloudflare_worker.Response.text (string_of_int n)
```

`define` implements the class `Counter`: its function is called when an
object starts, and returns the object's handlers. Call it before
`Cloudflare_worker.run`. A caller gets a **stub** for an object from the
class's namespace, with `get_by_name` or `get` and an id, then calls its
methods with `Stub.call` or sends it requests with `Stub.fetch`.

The class needs two more things. The wrangler configuration declares it,
with a binding for its namespace and a migration that creates it:

```toml
[[durable_objects.bindings]]
name = "COUNTER"
class_name = "Counter"

[[migrations]]
tag = "v1"
new_sqlite_classes = ["Counter"]
```

And the bundle exports it, since JavaScript classes must be exported by
name: `worker-bundle --durable-object Counter worker.bc.wasm.js dist`.

Several objects can share one isolate, and so the OCaml program's global
variables. Keep an object's state in the closure of the function given to
`define`.

### Storage, SQL and alarms

`D.State.storage` gives the object's storage:

- **Key-value**: `Storage.get`, `put`, `delete` and `list`, with values
  encoded by jsont codecs.
- **SQL**: `Storage.Sql.exec` runs a query and decodes its rows with a
  codec, and `Sql.run` runs a statement. Both are synchronous, and take
  parameters like D1's. `transaction_sync` runs a function in a
  transaction, rolled back if the function raises.
- **Alarms**: `set_alarm` asks for the object's `alarm` handler to be
  called at a given time, in milliseconds since the epoch. Each object
  has at most one alarm, and a failed alarm is retried.

This handler keeps a log of messages in SQL:

```ocaml
let entry_jsont =
  Jsont.Object.map Fun.id |> Jsont.Object.mem "text" Jsont.string ~enc:Fun.id |> Jsont.Object.finish

let log storage text =
  ignore (D.Storage.Sql.run storage "CREATE TABLE IF NOT EXISTS log (text TEXT NOT NULL)");
  ignore (D.Storage.Sql.run ~params:[ Text text ] storage "INSERT INTO log (text) VALUES (?)");
  D.Storage.Sql.exec storage entry_jsont "SELECT text FROM log"
```

`D.State.block_concurrency_while` holds back other events until a
function terminates, for instance while the object loads its state.

An exception escaping a handler fails the call: the runtime logs it, and
an OCaml caller gets `Cloudflare_lwt.Error (Runtime msg)`.

### WebSockets that hibernate

A Durable Object can accept WebSockets so that they **hibernate**: the
object is evicted from memory while the connections stay open, and the
next message starts a new instance. Accept the socket with
`State.accept_websocket` rather than `Websocket.accept`, and give the
instance its WebSocket handlers. This room broadcasts each message to
everyone in it:

```ocaml
let room state =
  let module Ws = Cloudflare_worker.Websocket in
  let fetch _req =
    let client, server = Ws.pair () in
    D.State.accept_websocket state server;
    Lwt.return (Cloudflare_worker.Response.websocket client)
  in
  let message _from msg =
    List.iter (fun ws -> Ws.send ws msg) (D.State.websockets state);
    Lwt.return ()
  in
  D.instance ~fetch ~websocket:(D.websocket_handlers message) ()

let () = D.define "Room" (fun state _env -> room state)
```

Since a new instance may get the next event, per-connection state goes
in the socket's **attachment**: `Websocket.set_attachment` stores a small
value with the socket, and `attachment` reads it back. `accept_websocket
~tags` labels sockets, for `State.websockets ~tag`.
`State.set_websocket_auto_response` answers a given message, such as a
ping, without waking the object up.

`examples/chat_room` is a complete chat server: hibernating WebSockets,
a history in SQL, an alarm that deletes old messages, and an RPC method.

## Workflows

A **Workflow** is a program made of steps, which Cloudflare runs
durably: it survives restarts, retries failed steps, and can sleep or
wait for an event for days. `Cloudflare_workflow` writes Workflows in
OCaml:

```ocaml
module Step = Cloudflare_workflow.Step

let () =
  Cloudflare_workflow.define "Order" ~params:Jsont.string ~output:Jsont.string (fun _env event step ->
      let open Lwt.Syntax in
      let item = event.payload in
      let* reserved = Step.do_ step "reserve" Jsont.string (fun _ -> Lwt.return ("reserved " ^ item)) in
      let* () = Step.sleep step "cool down" "1 minute" in
      let* approval = Step.wait_for_event step "approval" ~type_:"approved" Jsont.string in
      Step.do_ step "ship" Jsont.string (fun _ ->
          Lwt.return (reserved ^ ", approved by " ^ approval.payload)))
```

After a sleep, an event or a restart, the runtime runs the function
again from the start. Steps that have completed return their stored
result instead of running again, which is why each step has a codec.
Outside steps, the function must therefore be deterministic: no clock,
no randomness, no I/O.

`Step.do_ ~retries` sets how often a failing step is retried, and how
long to wait between attempts. Raising `Cloudflare_workflow.Non_retryable
msg` fails the instance at once.

The class is declared in a `[[workflows]]` section of the wrangler
configuration, and exported with `worker-bundle --workflow Order`.
Instances are created and driven through the Workflow binding,
`Cloudflare_worker_bindings.Workflow`:

```ocaml
let start env item =
  let module Wf = Cloudflare_worker_bindings.Workflow in
  let params = Result.get_ok (Jsont.Json.encode Jsont.string item) in
  Lwt.map Wf.Instance.id (Wf.create (Env.order env) ~options:(Wf.Create_options.make ~params ()))
```

`Wf.get` finds an instance by id. Its `send_event` sends it an event,
`status` reports how it is doing, and `terminate` stops it.

## Containers

A Durable Object class declared in a `[[containers]]` section of the
wrangler configuration has a container: `D.State.container` gives it, as
a `Cloudflare_worker_bindings.Container.t`. The object can start the
container, send requests to its ports, and run commands in it:

```ocaml
let run_in_container state =
  let open Lwt.Syntax in
  let module C = Cloudflare_worker_bindings.Container in
  let c = Option.get (D.State.container state) in
  if not (C.running c) then C.start c;
  let* p = C.exec c [ "uname"; "-a" ] in
  let+ out = C.Exec_process.output p in
  Cloudflare_worker.Response.text out.stdout
```

`C.get_tcp_port c 8080.` gives a `Service.t` whose `fetch` reaches the
container's port 8080. A server just started may need a moment before it
accepts connections. `destroy` stops the container. Containers need
Docker locally, and the Workers Paid plan on Cloudflare.
