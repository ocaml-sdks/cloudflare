# Workers with Eio

`Cloudflare_worker_eio` (library `cloudflare-worker.eio`) writes Workers
in **direct style**: handlers are plain functions that return their
result, not Lwt promises. They run in Eio fibers, which
[eio_js](https://github.com/ocaml-multicore/eio_js) schedules on
JavaScript's event loop. This guide assumes you have read
[Writing Workers](workers.md): the concepts are the same, only the style
changes.

The library is built only when eio_js is installed
(`opam install js_of_ocaml-eio`). Without it, `cloudflare-worker`
installs without its Eio libraries.

## A first Worker in direct style

This Worker serves the values of a KV namespace:

```ocaml
module W = Cloudflare_worker_eio

let () =
  W.run
    ~fetch:(fun req env _ctx ->
      match W.Kv.get (Env.kv env) (W.Request.path req) with
      | Some v -> W.Response.text v
      | None -> W.Response.text ~status:404 "not found")
    ()
```

`W.Kv.get` waits for the value and returns it. `W.Kv.t` is the same type
as `Cloudflare_worker.Kv.t`, so the `Env` module that `cloudflare-gen-env`
generates works unchanged.

Build such Workers with `--effects=cps`, with both compilers.
`--effects=jspi` cannot work, since eio_js resumes fibers from JavaScript
callbacks. Once a wasm_of_ocaml release accepts it,
`--effects=double-translation` will be faster: only the code that runs
under an effect handler pays for it.

## Doing several things at once

Each event runs in its own group of fibers, and Eio's functions work
inside it. This handler asks a KV cache and a D1 database at the same
time, so the request takes as long as the slower of the two, not both:

```ocaml
type note = { id : float; title : string }

let note_jsont =
  Jsont.Object.map (fun id title -> { id; title })
  |> Jsont.Object.mem "id" Jsont.number ~enc:(fun n -> n.id)
  |> Jsont.Object.mem "title" Jsont.string ~enc:(fun n -> n.title)
  |> Jsont.Object.finish

let get_note env id =
  let cached, stored =
    Eio.Fiber.pair
      (fun () -> W.Kv.get_json (Env.kv env) note_jsont ("note:" ^ id))
      (fun () -> W.D1.first ~params:[ Text id ] (Env.db env) note_jsont "SELECT id, title FROM notes WHERE id = ?")
  in
  match (cached, stored) with
  | Some n, _ | None, Some n -> W.Response.json note_jsont n
  | None, None -> W.Response.text ~status:404 "no such note"
```

`examples/notes_eio` is a complete Worker built this way.

**Requests and I/O.** The Workers runtime ties each I/O operation to the
request that performs it. eio_js resumes the fibers of a request in that
request's own context, even when another request wakes them, for
instance by resolving an `Eio.Promise`. Their I/O is still done on
behalf of their own request. With Lwt, such a request would do its I/O
on behalf of the request that woke it, and that I/O would be cancelled
when the waking request ends.

Waiting does not keep a request alive, though. The runtime cancels a
request that has no I/O of its own pending, whatever it waits for. To
coordinate requests, use a Durable Object: inside one, a request can
wait on an `Eio.Promise` that another request resolves.

## What the library covers

`Cloudflare_worker_eio` has direct-style versions of most of
`Cloudflare_worker`:

- handlers: `run ~fetch ~scheduled ~queue ~methods`, `wait_until`;
- requests and responses, `fetch`, the Cache API;
- `Stream`, for JavaScript streams: `reader`, `iter`, `fold`,
  `to_string`, `of_chunks`;
- `Websocket`, whose event handlers run in new groups of fibers;
- `Socket`, for TCP connections;
- `Rpc` and `Service`, for RPC methods and service bindings;
- `Kv`, `R2`, `D1`, `Queues` and `Ai` through the bindings, including
  R2's streams, ranged reads and multipart uploads, and AI's streamed
  text.

`await` waits for a JavaScript promise. `await_lwt` waits for an Lwt
promise, to call Lwt code, and `to_lwt` turns direct-style code into an
Lwt promise, to give it to an Lwt API.

Direct-style functions must be called from fibers, that is, from
handlers. Outside a fiber, during initialisation for example, waiting
raises `Effect.Unhandled`.

## Services, through bindings or REST

The service modules implement the interfaces of [Services](services.md)
with `Io` in direct style. Code written against those interfaces runs
with them unchanged. `W.Rest` has the same services over the REST API,
built on a `Cloudflare_lwt.Client.t`:

```ocaml
let rest_kv env =
  let client = Cloudflare_lwt.Client.from_env ~getenv:(Cloudflare_worker.var env) () in
  W.Rest.Kv.v ~account_id:"<account id>" ~namespace_id:"<namespace id>" client
```

`W.run_op` runs any operation of the generated REST API.

## Durable Objects in direct style

`Cloudflare_durable_object_eio` (library
`cloudflare-worker.eio.durable-object`) has the API of
[`Cloudflare_durable_object`](durable-objects.md), with direct-style
stubs, storage, alarms and handlers. This is the counter of
`examples/do_counter`, in direct style:

```ocaml
module D = Cloudflare_durable_object_eio

let increment = D.Method.v "increment" Jsont.int Jsont.int

let () =
  D.define "Counter" (fun state _env ->
      let storage = D.State.storage state in
      D.instance
        ~methods:
          [ D.implement increment (fun by ->
                let n = Option.value (D.Storage.get storage Jsont.int "count") ~default:0 + by in
                D.Storage.put storage Jsont.int "count" n;
                n) ]
        ())

let count req env _ctx =
  let counter = D.Namespace.get_by_name (Env.counter env) (W.Request.path req) in
  W.Response.text (string_of_int (D.Stub.call counter increment 1))
```

The function given to `define` runs outside any fiber, so it cannot
wait. Load the object's state lazily, or with `State.init`, which runs a
function in a new group of fibers before any event reaches the object.

## The rest of the Workers API

`cloudflare-worker.eio.bindings` wraps, in direct style, each module
whose functions return Lwt promises. `Cloudflare_worker_eio_bindings.Vectorize`
is `Cloudflare_worker_bindings.Vectorize` with the same types, but each
function that returned `'a Lwt.t` returns `'a`, and each callback is a
direct-style function, run in a new group of fibers. The library covers
the [generated bindings](generated-bindings.md) that have such
functions, and `Html_rewriter`, `Email`, `Tail`, `Rate_limit` and
`Workflow_entrypoint`, the direct-style `Cloudflare_workflow`. Modules
without Lwt functions, such as `Hyperdrive`, need no wrapper.

## Eio flows

`Cloudflare_worker_eio_flow` (library `cloudflare-worker.eio.flow`) turns
streams and sockets into Eio flows, and back: `of_stream`, `to_stream`
and `of_socket`. It is a library of its own because Eio's flows use
cstruct, which has a problem under wasm_of_ocaml: its C primitives have
no WebAssembly implementation.

- `Cstruct.create`, `Cstruct.blit*`, `Cstruct.to_string`, and the Eio
  functions that use them, such as `Eio.Buf_read`, fail at run time with
  "not implemented". `Cloudflare_worker_eio_flow` avoids them, and its
  `new_buffer` and `buffer_to_string` replace `Cstruct.create` and
  `Cstruct.to_string`.
- In dune's dev profile, which compiles each module to its own wasm
  module, a Worker that links cstruct does not start at all. Build such
  Workers in release mode. The `wasm` branch of
  [ocaml-wasm/ocaml-cstruct](https://github.com/ocaml-wasm/ocaml-cstruct)
  adds the missing primitives.

`cloudflare-worker.eio` itself does not link cstruct.
