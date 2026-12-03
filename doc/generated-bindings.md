# Generated Worker bindings

Besides KV, R2, D1, Queues and Workers AI, a Worker can be bound to many
other Cloudflare products: Vectorize indexes, Hyperdrive databases,
Images, AI Search, and more. Their OCaml bindings are generated from the
TypeScript declarations of the Workers runtime, with the documentation
of each function. They are the library `cloudflare-worker.bindings`,
module `Cloudflare_worker_bindings`.

## Using a generated binding

This handler searches a Vectorize index for the three vectors nearest
to a query vector:

```ocaml
module V = Cloudflare_worker_bindings.Vectorize

let nearest env vector =
  let open Lwt.Syntax in
  let+ found = V.query (Env.vectors env) vector ~options:(V.Query_options.make ~top_k:3. ()) in
  Cloudflare_worker.Response.text
    (String.concat "\n" (List.map (fun (m : V.Match.t) -> Printf.sprintf "%s %.3f" m.id m.score) found.matches))
```

Each binding module has an `of_env` function, like
`Cloudflare_worker.Kv`, and `cloudflare-gen-env` gives each binding of the
wrangler configuration its type in `Env`: here `Env.vectors env` is a
`V.t`.

The modules follow the TypeScript declarations:

- A class becomes an abstract type `t`, with functions for its methods
  and its properties.
- A method that returns a promise returns an Lwt promise.
- An optional parameter becomes an optional argument, such as
  `~options` above.
- An interface becomes a record, with a jsont codec and a `make`
  function, such as `V.Query_options.make`.
- A union becomes a variant, and `T | null` an option.
- Numbers are floats, and byte arrays, such as `ArrayBuffer` or
  `Uint8Array`, are OCaml strings.

Values cross into JavaScript through their JSON encoding. Typed arrays of
numbers, such as Vectorize's `Float32Array` vectors, are therefore
`float list`s.

Where TypeScript has several signatures for one method, each gets its own
function. For example, Browser Rendering's `quickAction(action: "pdf", …)`
becomes `pdf`, alongside `screenshot` and the other actions.

Other bindings are simpler. A Secrets Store secret has one function:

```ocaml
let api_key env = Cloudflare_worker_bindings.Secrets_store.get (Env.api_key env)
```

and `Hyperdrive.connect` opens a [TCP socket](workers.md#tcp-sockets) to
the database, through Hyperdrive's connection pool:

```ocaml
let database env = Cloudflare_worker_bindings.Hyperdrive.connect (Env.hyperdrive env)
```

## The bindings

| Module of `Cloudflare_worker_bindings` | Product |
|---|---|
| `Vectorize` | Vectorize |
| `Hyperdrive` | Hyperdrive |
| `Workflow`, with `Instance` | Workflows |
| `Secrets_store` | Secrets Store |
| `Send_email` | Email, sending |
| `Images`, with `Hosted`, `Handle`, `Transformer`, `Transformation_result` | Images |
| `Browser_run` | Browser Rendering |
| `Dispatch_namespace` | Workers for Platforms |
| `Ai_search`, with `Instance`, `Items`, `Item`, `Jobs`, `Job` | AI Search |
| `Media`, with `Transformer`, `Generator`, `Result` | Media Transformations |
| `Stream`, with `Videos`, `Video_handle`, `Captions`, `Downloads`, `Watermarks` | Stream |
| `Artifacts`, with `Repo` | Artifacts |
| `Agent_memory`, with `Profile` | Agent Memory |
| `Analytics_sql` | Analytics Engine SQL |
| `Pipeline` | Pipelines |
| `Hello_world` | The runtime's example binding |
| `Container`, with `Exec_process` | Containers, from `Cloudflare_durable_object.State.container` |
| `Incoming_email` | A received email, from `Cloudflare_email.handle` |
| `Trace_item` | What a tail Worker receives, from `Cloudflare_tail.handle` |

Some modules have submodules for the other classes they return, such as
`Workflow.Instance` for a Workflow's instances. Objects that are not part
of a listed class, and types that the generator cannot translate, are
raw JavaScript values.

Types that already have OCaml bindings are used as they are: a
`Fetcher` is a `Cloudflare_worker.Service.t`, a `ReadableStream` a
`Cloudflare_stream.t`, and a `Socket` a `Cloudflare_socket.t`.

With Eio, `Cloudflare_worker_eio_bindings` has the same modules in direct
style (see [Workers with Eio](workers-eio.md#the-rest-of-the-workers-api)).

KV, R2, D1, Queues, Durable Objects and Workers AI stay hand-written.
Their TypeScript methods are overloaded on literal arguments or generic,
so that none of KV's five methods translates as it is. Their bindings
also share interfaces with the REST implementations (see
[Services](services.md)).

## Adding or updating a binding

`gen/workers/bindings.json` lists the bindings to generate. The entry of
Vectorize reads:

```json
{
  "module": "vectorize",
  "class": "Vectorize",
  "prefix": "Vectorize",
  "title": "Vectorize: vector search indexes, through a [vectorize] binding.",
  "overrides": {
    "VectorizeIndexInfo.processedUpToDatetime": { "kw": "string" },
    "VectorizeIndexInfo.processedUpToMutation": { "kw": "string" }
  }
}
```

- `module` names the OCaml module, and `class` the TypeScript class it
  binds. The types that the class uses become submodules, named after
  their TypeScript names without `prefix`.
- `handles` lists the other classes that become submodules with
  functions, such as `{"WorkflowInstance": "Instance"}`.
- `overloads` names each signature of an overloaded method, or skips it
  with `null`.
- `overrides` corrects the declarations, as `gen/overrides.json` does for
  the REST API. Vectorize declares these two members as numbers, but they
  are a date and an identifier: TypeScript never checks declarations at
  run time, so such errors go unnoticed there.
- `externals`, at the top of the file, maps TypeScript types to existing
  OCaml modules.

`gen/gen-workers.sh` then regenerates `worker/generated/` from
`bindings.json` and the runtime's declarations,
`gen/workers/types/runtime.d.ts`. These come from `wrangler types
--include-env=false`. The script reads them with the TypeScript compiler,
so it needs `npm ci --prefix gen/workers/extract` first. The output is
committed, and CI checks that it is what the script produces.

Methods with rest parameters or callbacks are not generated, and neither
are overloads that `bindings.json` does not name. Each module's
documentation lists what it leaves out; currently, nothing is left out.

After adding or removing a binding, update the Eio wrappers as well:
`dune build @worker/eio/bindings/runtest` fails, and `dune promote`
updates their rules.
