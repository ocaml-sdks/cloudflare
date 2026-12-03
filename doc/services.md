# Services: one interface, two ways in

KV, R2, D1, Queues and Workers AI can be reached in two ways: through a
Worker's bindings, or through the REST API, from anywhere. Each service
has one OCaml interface, implemented both ways, so code written against
the interface runs in a Worker and natively alike.

| Service | Interface | Bindings | REST API |
|---|---|---|---|
| KV | `Cloudflare_kv.S` | `Cloudflare_worker.Kv` | `Cloudflare_services_lwt.Kv` |
| R2 | `Cloudflare_r2.S` | `Cloudflare_worker.R2` | `Cloudflare_services_lwt.R2` |
| D1 | `Cloudflare_d1.S` | `Cloudflare_worker.D1` | `Cloudflare_services_lwt.D1` |
| Queues | `Cloudflare_queues.Producer` | `Cloudflare_worker.Queues` | `Cloudflare_services_lwt.Queues` |
| Workers AI | `Cloudflare_ai.S` | `Cloudflare_worker.Ai` | `Cloudflare_services_lwt.Ai` |

The interfaces are in the `cloudflare-services` package, as the
libraries `cloudflare-services.kv`, `.r2`, `.d1`, `.queues` and `.ai`.
The bindings are in `cloudflare-worker`. The REST implementations with Lwt are
in `cloudflare-services-lwt`, and work wherever `Cloudflare_lwt` does,
natively and in Workers. `Cloudflare_services_eio` and
`Cloudflare_services_async` have the same modules, for Eio and Async.
[Workers with Eio](workers-eio.md) has them over bindings, in direct
style.

## Code that runs everywhere

Each interface has an `Io` module: the I/O library of the
implementation. Code that uses only `Io` works with any implementation.
This counter is a functor over `Cloudflare_kv.S`:

```ocaml
module Visits (Kv : Cloudflare_kv.S) = struct
  let ( let* ) = Kv.Io.bind

  let count kv path =
    let key = "visits:" ^ path in
    let* n = Kv.get kv key in
    let n = 1 + Option.value ~default:0 (Option.bind n int_of_string_opt) in
    let* () = Kv.put kv key (string_of_int n) in
    Kv.Io.return n
end
```

Natively, apply it to the REST implementation. A namespace is made from
its identifiers and a client, which holds the credentials and settings
(see [The REST API](rest-api.md#clients-credentials-and-logging)):

```ocaml
module Rest_visits = Visits (Cloudflare_services_lwt.Kv)

let count_visit ~account_id ~namespace_id path =
  let client = Cloudflare_lwt.Client.from_env () in
  Rest_visits.count (Cloudflare_services_lwt.Kv.v ~account_id ~namespace_id client) path
```

In a Worker, `Visits (Cloudflare_worker.Kv)` uses the Worker's KV binding
instead. With Eio, `Visits (Cloudflare_services_eio.Kv)` runs in direct
style:

```ocaml
module Eio_visits = Visits (Cloudflare_services_eio.Kv)

let count_visit_eio conn ~account_id ~namespace_id path =
  let client = Cloudflare_eio.Client.from_env conn in
  Eio_visits.count (Cloudflare_services_eio.Kv.v ~account_id ~namespace_id client) path
```

Code that is not generic can still use any Lwt implementation, binding
or REST: it then works with `Cloudflare_kv.S with type 'a Io.t = 'a Lwt.t`.

The interfaces cover what both ways support. Each implementation has a
few more functions of its own, listed below.

## KV

`get`, `put`, `delete` and `list` read and write values, which are byte
strings. `get_with_metadata` also returns the metadata stored with a
value. The implementations also have JSON helpers, `get_json` and
`put_json`, and `fold_keys`, which goes over all the keys of a namespace:

```ocaml
let all_keys kv =
  Cloudflare_services_lwt.Kv.fold_keys kv ~prefix:"visits:"
    (fun acc (k : Cloudflare_kv.key) -> Lwt.return (k.name :: acc))
    []
```

`Cloudflare_kv.Make` gives these helpers to any other implementation of
`Cloudflare_kv.S`.

KV is eventually consistent: a read just after a write or a delete can
still see the old value. `list` takes a `limit` between 10 and 1000,
because the REST API rejects smaller ones.

## R2

`head`, `get`, `put`, `delete` and `list` work on objects held in
memory, as strings. For large objects, each implementation streams in
its own terms: JavaScript streams in Workers, `Lwt_stream`s with Lwt,
flows with Eio and pipes with Async. This copies an object to a local
file without holding it in memory:

```ocaml
let download bucket key file =
  let open Lwt.Syntax in
  let* o = Cloudflare_services_lwt.R2.get_stream bucket key in
  match o with
  | None -> Lwt.return false
  | Some (_info, d) ->
      let+ () = Lwt_io.with_file ~mode:Output file (fun oc -> Lwt_stream.iter_s (Lwt_io.write oc) d.body) in
      true
```

`examples/r2_copy` copies files both ways.

Sizes are floats, since they can exceed the 31-bit integers of
wasm_of_ocaml.

The binding, `Cloudflare_worker.R2`, has more:

- `put_with_metadata`, for custom metadata;
- `head_object`, with everything R2 knows about an object: version,
  upload time, storage class, checksums, HTTP and custom metadata;
- `get_object` and `get_object_stream`, which read a range of bytes, or
  only if a condition holds on the etag or upload time;
- `put_object` and `put_object_stream`, with metadata, a checksum that R2
  verifies, and a condition;
- `Multipart`, for uploads in parts of at least 5 MiB, except the last.

## D1

D1 is a SQLite database. `all` and `first` decode rows with a jsont
codec, `run` runs a statement, and `batch` runs several statements in
one transaction:

```ocaml
type user = { id : float; name : string }

let user_jsont =
  Jsont.Object.map (fun id name -> { id; name })
  |> Jsont.Object.mem "id" Jsont.number ~enc:(fun u -> u.id)
  |> Jsont.Object.mem "name" Jsont.string ~enc:(fun u -> u.name)
  |> Jsont.Object.finish

let users_named db name =
  Cloudflare_services_lwt.D1.all ~params:[ Text name ] db user_jsont "SELECT id, name FROM users WHERE name = ?"
```

A row is decoded from a JSON object whose members are the columns.
Numbers such as row ids are floats, since they can exceed the integers
of wasm_of_ocaml.

## Queues

Producers send text or JSON messages, one at a time with `send` or by
batches of at most 100 with `send_batch`. `send_json` encodes a value
with a codec:

```ocaml
let notify queue user = Cloudflare_services_lwt.Queues.send_json queue user_jsont user
```

The binding can also send raw bytes, with `send_bytes`.

There are two kinds of consumers. A Worker consumes a queue with a
`queue` handler (see [Writing Workers](workers.md#other-events)).
Elsewhere, a program pulls messages over the REST API, then acknowledges
them:

```ocaml
let consume queue =
  let open Lwt.Syntax in
  let module Q = Cloudflare_services_lwt.Queues in
  let* messages = Q.pull ~batch_size:10 queue in
  List.iter (fun (m, _) -> print_endline (Cloudflare_queues.json user_jsont m).name) messages;
  Q.ack queue (List.map snd messages)
```

Both kinds of consumers get the same message type.
`Cloudflare_queues.json` decodes its body. Its `attempts` counts
deliveries, starting at 1.

## Workers AI

`run` runs a model, described by a `Cloudflare_ai.Model.t`: its name and
the codecs of its input and output. `Text_generation` and `Embeddings`
describe the common models; `run_json` runs any model with JSON input
and output, and `run_bytes` those whose output is binary, such as speech:

```ocaml
let ask ai question =
  let open Lwt.Syntax in
  let module Tg = Cloudflare_ai.Text_generation in
  let+ out =
    Cloudflare_services_lwt.Ai.run ai
      (Tg.model "@cf/ibm-granite/granite-4.0-h-micro")
      (Tg.input ~max_tokens:100 [ { role = "user"; content = question } ])
  in
  out.response
```

Text generation decodes both output formats: older models answer with
`{"response": …}`, newer ones with OpenAI's chat completions.

`stream_text` gives the generated text as the model produces it, chunk
by chunk. It is outside the interface, and each implementation returns
it in its own terms: an `Lwt_stream` with Lwt, a callback with Eio, a
pipe with Async.

Calls to Workers AI are billed, including from `wrangler dev`, where the
binding always reaches Cloudflare.

## Below the services: the generated operations

The REST implementations are built on the generated REST API, and give
access to it. Each exposes its client, its identifiers, such as
`account_id` and `namespace_id`, and the operations it runs:
`Kv.get_op`, `D1.query_op`, `Queues.send_op`, and so on. An operation is
a record, so you can change it before running it with the runner's
`Client.run`. This reads a value with its response headers:

```ocaml
let get_with_headers kv key =
  let op = { (Cloudflare_services_lwt.Kv.get_op kv key) with response = Cloudflare_runtime.Raw } in
  Cloudflare_lwt.Client.run (Cloudflare_services_lwt.Kv.client kv) op
```

The client also runs any other operation, for instance from
`Cloudflare_api_kv`. Every instance has the same signature,
`Cloudflare_services_rest.Kv.S` for KV, whatever its I/O library.
