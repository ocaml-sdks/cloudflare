# Services: one interface, two ways in

KV, R2, D1, Queues and Workers AI, over Worker bindings or the REST API.


Each signature has an implementation over Worker bindings
(`Cloudflare_worker.Kv`, ..., in `cloudflare-worker`) and one over the
REST API, with the same module names for every I/O library:
`Cloudflare_services_lwt.Kv` (`cloudflare-services-lwt`, which works
anywhere `Cloudflare_lwt` does), `Cloudflare_services_eio.Kv` and
`Cloudflare_services_async.Kv` (see [Eio and Async](rest-api.md#eio-and-async)). Code written against the signature, and
its `Io` submodule (the implementation's I/O library), runs with any of
them; code that uses Lwt directly constrains it
(`S with type 'a Io.t = 'a Lwt.t`). Each signature covers what both ways
support.

- **KV** (`Cloudflare_kv.S`): `get`, `get_with_metadata`, `put`, `delete`
  and `list`. The instances also have `get_json`, `put_json` (values as
  JSON, with a codec) and `fold_keys` (all keys, following cursors):
  `Cloudflare_kv.Ext`, which `Cloudflare_kv.Make` derives from any
  implementation of `S`.
  - `list` limits must be between 10 and 1000, because the REST API rejects
    smaller ones.
  - KV is eventually consistent. A read just after a delete can still see
    the old value, and on the edge so can the binding's `list`.
- **R2** (`Cloudflare_r2.S`): `head`, `get`, `put ?content_type`, `delete`,
  `list ?prefix ?delimiter`.
  - Custom metadata exists only on the binding (`put_with_metadata`).
    Streaming is outside the signature, in each implementation's own
    terms: `Cloudflare_worker.R2` (JS streams), `Cloudflare_services_lwt.R2` (`Lwt_stream`),
    `Cloudflare_services_eio.R2` (flows), `Cloudflare_services_async.R2`
    (pipes).
  - The binding also has:
    - `head_object`, with everything R2 knows about an object
      (`object_info`): version, HTTP etag, upload time, storage class,
      checksums, HTTP metadata (content type, language, disposition and
      encoding, cache control and expiry) and custom metadata;
    - `get_object` and `get_object_stream`, with a `range` (offset and
      length, or a suffix) and a precondition (`only_if`: etag matches or
      not, uploaded before or after). The result tells a missing object
      from a failed precondition;
    - `put_object` and `put_object_stream`, with HTTP and custom metadata,
      a checksum (MD5 or SHA-1, -256, -384, -512) and a precondition. A
      body that does not match its checksum is rejected; a failed
      precondition stores nothing and gives `None`;
    - `Multipart`: create, resume by key and upload id, upload parts (as
      bytes or streams), complete, abort. Parts other than the last must be
      at least 5 MiB.
  - Sizes and times are floats, since they can exceed wasm_of_ocaml's
    31-bit ints. Times are milliseconds since the Unix epoch.
  - `checks/r2_extra_check` checks these locally, under both compilers
    (2026-11-28). wrangler's simulation enforces checksums, preconditions
    (including `"*"` etags) and the minimum part size, and rejects ranges
    starting past the end. It leaves the storage class empty.
- **D1** (`Cloudflare_d1.S`): `all` and `first` decode rows with a jsont
  codec, plus `run` and `batch` (one transaction).
  - REST accepts typed parameters, although the spec only declares
    strings.

- **Queues** (`Cloudflare_queues.Producer`): `send` and `send_batch` of
  text or JSON payloads, over the binding (`Cloudflare_worker.Queues`, plus
  `send_bytes`) or REST (`Cloudflare_services_lwt.Queues`). The instances
  also have `send_json` and `send_batch_json`, with a codec
  (`Cloudflare_queues.Producer_ext`, `Make_producer`), and
  `Cloudflare_queues.json codec message` decodes a received message.
  - Consumers are a Worker `queue` handler (`Cloudflare_worker.run ~queue`,
    with `Queue_batch` for per-message `ack`/`retry`), or an HTTP pull
    consumer (`Cloudflare_services_lwt.Queues.pull`/`ack`).
  - Both give the same message type, whose `attempts` starts at 1. The REST
    API counts previous attempts from 0; `Cloudflare_services_lwt.Queues` adds 1.
  - `checks/queue_check` checks the Worker producer and consumer locally
    (text, JSON, bytes, a batch, a retry), and REST push and pull live
    (queue `ocaml-cloudflare-queue-check`).

- **Workers AI** (`Cloudflare_ai.S`): `run` with a `Model.t` (a name and
  jsont codecs for its input and output), `run_json` for any model, and
  `run_bytes` for binary outputs (images, audio).
  - It works over the binding (`Cloudflare_worker.Ai`) or REST (`Cloudflare_services_lwt.Ai`,
    `POST /accounts/{id}/ai/run/{model}`).
  - `Text_generation` (chat messages, `max_tokens`, `seed`) and
    `Embeddings` cover common tasks. Text generation decodes both output
    formats: `{"response": …}` (older models) and OpenAI's chat completions
    (`choices[0].message.content`, newer ones).
  - `Cloudflare_worker.Ai.stream_text` and `Cloudflare_services_lwt.Ai.stream_text` stream generated
    text, chunk by chunk (`string Lwt_stream.t`), from the model's
    server-sent events (`Cloudflare_ai.Text_stream`). They're outside
    `Cloudflare_ai.S`, so each implementation has its own:
    `Cloudflare_services_eio.Ai.stream_text` (a callback),
    `Cloudflare_services_async.Ai.stream_text` (a pipe), and in Workers
    with Eio, `Cloudflare_worker_eio.Ai.stream_text` and
    `Rest.Ai.stream_text` (pull functions).
  - Calls are billed, also from `wrangler dev`, where the binding is
    always remote.
  - `checks/ai_check` ran live on 2026-11-28: text generation (granite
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

**Dropping down to the generated layer.** The REST implementations expose
what they are built on: their client (`client`), their identifiers
(`account_id`, `namespace_id`, `bucket`, ...), and the operations they run
(`Kv.get_op`, `put_op`, `delete_op`, `list_op`, `D1.query_op`,
`batch_op`, `Queues.send_op`, `pull_op`, `ack_op`, `R2.get_op`,
`Ai.model_op`, ...). An operation can be changed (other headers, query
parameters, response decoding) and run with the runner's `Client.run`, as
can any other operation of the generated API (`Cloudflare_api_kv`, ...):

```ocaml
let kv = Cloudflare_services_lwt.Kv.v ~account_id ~namespace_id client in
(* The value with its response headers, with no retries. *)
let op = { (Cloudflare_services_lwt.Kv.get_op kv key) with response = Cloudflare_runtime.Raw } in
Cloudflare_lwt.Client.run ~retry:Cloudflare_lwt.no_retry (Cloudflare_services_lwt.Kv.client kv) op
```

The signatures are `Cloudflare_services_rest.Kv.S` and the others, shared
by every instance; `test/test_service_ops` pins the requests.

`checks/{kv,r2,d1,queue,ai}_check/check.ml` is one scenario per service, run
through each implementation and in each environment (see [Checks](checks.md)).
