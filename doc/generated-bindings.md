# Generated Worker bindings

Bindings to Workers runtime APIs, generated from the runtime's TypeScript declarations.


`cloudflare-gen-workers` (`gen/gen-workers.sh`) generates bindings from the Workers
runtime's TypeScript declarations (`gen/workers/types/runtime.d.ts`, extracted
to JSON by `gen/workers/extract/extract.mjs`). `gen/workers/bindings.json` lists
the modules; they are committed in `worker/generated/`
(`cloudflare-worker.bindings`). There are 19 of them:

| Module | Binding |
|---|---|
| `Cloudflare_worker_bindings.Vectorize` | Vectorize |
| `Cloudflare_worker_bindings.Hyperdrive` | Hyperdrive |
| `Cloudflare_worker_bindings.Workflow` (`Instance`) | Workflows |
| `Cloudflare_worker_bindings.Secrets_store` | Secrets Store |
| `Cloudflare_worker_bindings.Send_email` | Email (sending) |
| `Cloudflare_worker_bindings.Images` (`Hosted`, `Handle`, `Transformer`, `Transformation_result`) | Images |
| `Cloudflare_worker_bindings.Browser_run` | Browser Rendering |
| `Cloudflare_worker_bindings.Dispatch_namespace` | Workers for Platforms |
| `Cloudflare_worker_bindings.Ai_search` (`Instance`, `Items`, `Item`, `Jobs`, `Job`) | AI Search |
| `Cloudflare_worker_bindings.Media` (`Transformer`, `Generator`, `Result`) | Media Transformations |
| `Cloudflare_worker_bindings.Stream` (`Videos`, `Video_handle`, `Captions`, `Downloads`, `Watermarks`) | Stream |
| `Cloudflare_worker_bindings.Artifacts` (`Repo`) | Artifacts |
| `Cloudflare_worker_bindings.Agent_memory` (`Profile`) | Agent Memory |
| `Cloudflare_worker_bindings.Analytics_sql` | Analytics Engine SQL |
| `Cloudflare_worker_bindings.Pipeline` | Pipelines |
| `Cloudflare_worker_bindings.Hello_world` | the runtime's example binding |
| `Cloudflare_worker_bindings.Container` (`Exec_process`) | Containers (`Cloudflare_durable_object.State.container`) |
| `Cloudflare_worker_bindings.Incoming_email` | a received email (`Cloudflare_email.handle`) |
| `Cloudflare_worker_bindings.Trace_item` | what a tail Worker receives (`Cloudflare_tail.handle`) |

`cloudflare-gen-env` reads `bindings.json` too, so every generated binding
(including submodules, e.g. `Cloudflare_worker_bindings.Ai_search.Instance` for an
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
  - Other listed classes become submodules (e.g. `Cloudflare_worker_bindings.Workflow.Instance`).
  - Other objects with methods are raw JS values.
  - Submodules come in dependency order. A cyclic reference, or one from
    a submodule to the main class, is a raw JS value.
- **Externals:** types that already have OCaml bindings are used as is:
  `Fetcher` (`Cloudflare_worker.Service`), `Response`, `Request`
  (`Cloudflare_worker`), `ReadableStream` (`Cloudflare_stream`),
  `EmailMessage` (`Cloudflare_email_message`), and `Socket` (`Cloudflare_socket`,
  e.g. for `Cloudflare_worker_bindings.Hyperdrive.connect`).
- **Overloads:** `"overloads"` gives each signature of a method a name,
  or skips it (`null`). For example, Browser Rendering's
  `quickAction(action: "pdf", …)` becomes `pdf`, `screenshot`, ….
  - A parameter whose type is a single string literal is passed as a
    constant, not exposed.
  - `SendEmail.send` exposes both the builder form (`send`) and the raw
    `Cloudflare_email_message.t` form (`send_message`, constructed with
    `Cloudflare_email_message.make`).
- **Bytes:** `ArrayBuffer`, `ArrayBufferView` and `Uint8Array` values are
  OCaml strings (`Cloudflare_js.bytes_jsont`): `decode` accepts
  `ArrayBuffer`s, typed arrays and `DataView`s, and `encode` produces a JS
  `Uint8Array`.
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
- `checks/gen_check` checks, under both compilers in local workerd:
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
    class, which `checks/wf_check` provides. The mocks check argument
    encoding and result decoding, including `Float32Array` vectors.
- **Corrections:** `"overrides"` in `gen/workers/bindings.json` map
  `Decl.member` to a corrected type, as `gen/overrides.json` does for the
  OpenAPI spec. The first one came from the live Vectorize check:
  `VectorizeIndexInfo.processedUpToDatetime` and `processedUpToMutation`
  are declared as `number`, but they are an ISO 8601 date and a UUID.
  TypeScript never checks declarations at run time, so errors like this
  go unnoticed there.
- **Vectorize, live** (`checks/vec_check`, 2026-11-28): a 32-dimension
  index (Vectorize's minimum), created for the check and deleted after.
  Under both compilers, through `wrangler dev`'s remote binding:
  - upsert, then describe;
  - query (with values and metadata, and filtered on an indexed metadata
    field);
  - `query_by_id`, `get_by_ids` (with a missing id), and delete.
  - Mutations apply asynchronously, and `describe` can show them before
    queries do.
  - `wrangler types` calls every Vectorize binding `VectorizeIndex` (the
    beta API), so `cloudflare-gen-env` maps that to the v2 binding too.
- **CI** checks that `worker/generated/` is what `gen/gen-workers.sh`
  produces. It extracts `runtime.json` again with the TypeScript compiler
  (`npm ci --prefix gen/workers/extract`).
- **Hand-written bindings stay:** the KV, R2, D1, Queues, Durable Object
  and AI bindings are overloaded or generic in TypeScript (KV: 0 of 5
  methods translate as is). They also share interfaces with their REST
  implementations.
