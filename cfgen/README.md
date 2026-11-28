# OCaml bindings for Cloudflare

- **The whole Cloudflare REST API**, generated from Cloudflare's OpenAPI
  specification, with its documentation: 144 areas, 3,686 operations.
- **One API to run it**, with Lwt (natively, and inside Workers), Eio or
  Async.
- **Cloudflare Workers in OCaml**, compiled with js_of_ocaml or
  wasm_of_ocaml, with Lwt or Eio:
  - handlers;
  - Durable Objects, Workflows and Containers;
  - RPC and service bindings, including typed calls to TypeScript Workers;
  - WebSockets, HTMLRewriter, email, tail Workers;
  - bindings for some twenty runtime APIs, most generated from the
    runtime's TypeScript declarations.
- **KV, R2, D1, Queues and Workers AI** with one interface each,
  implemented both over Worker bindings and over the REST API.

## Quick start

Calling the REST API (natively, with the curl backend):

```ocaml
let () =
  let auth = Cloudflare_runtime.Token (Sys.getenv "CLOUDFLARE_API_TOKEN") in
  Lwt_main.run
    (let open Lwt.Syntax in
     let+ zones = Cloudflare_lwt.all ~auth (Cloudflare_api_zones.list ()) in
     List.iter (fun (z : Cloudflare_api_zones.Zone.t) -> print_endline z.name) zones)
```

A Worker (built with wasm_of_ocaml or js_of_ocaml, then bundled with
`worker-bundle`; see `examples/*/dune`):

```ocaml
let () =
  Cloudflare_worker.run
    ~fetch:(fun req env _ctx ->
      let open Lwt.Syntax in
      let+ v = Cloudflare_worker.Kv.get (Env.kv env) (Cloudflare_worker.Request.path req) in
      Cloudflare_worker.Response.text (Option.value v ~default:"not found"))
    ()
```

## Packages

| Package | Contents |
|---|---|
| `cloudflare-api` | `Cloudflare_runtime`, plus one library per area of the API: `cloudflare-api.dns` (`Cloudflare_api_dns`), `cloudflare-api.zones`, … (144 areas, 3,686 operations) |
| `cloudflare-api-lwt` | `Cloudflare_lwt`: `run`, `fold_pages`, `all`. A dune virtual library: link one of the three backends below |
| `cloudflare-api-lwt-curl` | Native backend: libcurl (ezcurl) in Lwt's thread pool |
| `cloudflare-api-lwt-cohttp` | Native backend: cohttp-lwt-unix. With OpenSSL 4, needs ssl ≥ 0.8.1 |
| `cloudflare-api-lwt-js` | `fetch` backend, for js_of_ocaml and wasm_of_ocaml |
| `cloudflare-api-eio` | `Cloudflare_eio`: the same with Eio, natively (cohttp-eio, TLS from tls-eio) |
| `cloudflare-api-async` | `Cloudflare_async`: the same with Async (libcurl in Async's thread pool) |
| `cloudflare-services-lwt` | `Cloudflare_services_lwt`: KV, R2, D1, Queues and Workers AI over the REST API, with Lwt (natively and in Workers) |
| `cloudflare-services-eio` | `Cloudflare_services_eio`: KV, R2, D1, Queues and Workers AI over the REST API, with Eio |
| `cloudflare-services-async` | `Cloudflare_services_async`: the same with Async |
| `cloudflare-services` | The service interfaces (`Cloudflare_kv.S`, `Cloudflare_r2.S`, `Cloudflare_d1.S`, `Cloudflare_queues`, `Cloudflare_ai.S`), and their REST implementations as functors over a runner (`Cloudflare_services_rest`) |
| `cloudflare-worker` | `Cloudflare_worker` (handlers, requests, responses, `fetch`, Cache API), `Cloudflare_stream` (`.stream`), the binding implementations of the services (`.kv`, `.r2`, `.d1`, `.queues`, `.ai`), `Cloudflare_durable_object` (`.durable-object`), `Cloudflare_workflow` (`.workflow`), `Html_rewriter` (`.html-rewriter`), `Cloudflare_rpc` (`.rpc`), `Service_binding` (`.service`), `Analytics_engine_binding` (`.analytics-engine`), `Rate_limit_binding` (`.rate-limit`), the generated `Vectorize_binding`, `Hyperdrive_binding`, `Workflow_binding` and `Secrets_store_binding` (`.generated`), `Cloudflare_js` (`.js`, helpers for writing bindings), and `worker-bundle` |
| `cfgen` | The generators (`gen-api.sh`; `gen-workers.sh`, i.e. `cfgen-workers`) and `cfgen-env` (typed Worker environments) |

`cloudflare-api-lwt-js` and `cloudflare-worker` need js_of_ocaml >= 6.4.0,
the first release with `Js_of_ocaml.Fetch`, `Js_of_ocaml.Promise` and
`Js_of_ocaml_lwt.Promise`. Building wasm Workers as the examples do
(`--effects=double-translation`) needs wasm_of_ocaml from master for now:
6.5.0 does not accept that mode for wasm. CI pins master for this.

## Documentation

The API documentation comes from the code (`dune build @doc`), including
the REST API's, converted from the OpenAPI specification. The guides:

- [The REST API](doc/rest-api.md): running operations, retries, streaming,
  Eio and Async.
- [Writing Workers](doc/workers.md): building and bundling, the typed
  environment, WebSockets, HTMLRewriter, email, tail Workers.
- [RPC, Durable Objects, Workflows and Containers](doc/durable-objects.md).
- [Services](doc/services.md): KV, R2, D1, Queues and Workers AI, over
  bindings or REST.
- [Generated Worker bindings](doc/generated-bindings.md): Vectorize,
  Images, Browser Rendering, AI Search, Stream, … and how they are
  generated.
- [The generator](doc/generator.md): from the OpenAPI specification to
  OCaml.
- [Checks](doc/checks.md): what has been tested, locally, live and on the
  edge.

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
  `durable_object/`, `workflow/`, `html_rewriter/`, `email/`,
  `email_message/`, `tail/`, `socket/` (`Cloudflare_socket`, TCP
  sockets), `eio/` (`Cloudflare_worker_eio`, Workers in
  direct style, and `durable_object/`), `generated/`, `analytics_engine/`, `rate_limit/`, `js/`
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
  - `client_check`: clients against the live API, read-only (credentials
    and logging from the environment, pagination, KV through a client);
  - `{kv,r2,d1,queue}_check`: the service scenarios;
  - `r2_extra_check`: what the R2 binding has beyond the shared interface
    (multipart uploads, ranges, preconditions, checksums);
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
  - `eio_worker_check`, `do_eio_check`: Workers and Durable Objects with
    Eio;
  - `socket_check`: TCP sockets, against `echo_server.py`;
  - `vec_check`: Vectorize, against a real index;
  - `stream_check`.
- `doc/`: the guides (Markdown, also built as odoc pages).
- `test/`, `tools/decode_live`, `bench/`, `doccheck/`.

## Not done yet

- **Live checks of some generated bindings:** Browser Rendering, AI
  Search, Media, Agent Memory, Analytics Engine SQL and Workers for
  Platforms are only type-checked. They need account resources, and some
  calls are billed.
- **Edge checks needing the Workers Paid plan** (tail Workers, Containers)
  or Email Routing on a zone (email).
- **The wasm_of_ocaml loader shim** (`worker/shim/`). A prototype on a
  js_of_ocaml branch (`loader-hooks`) removes the need for it: a `load`
  hook, workerd detection, ES-module output, and rejecting on
  initialisation failures.
- **Released js_of_ocaml:** building wasm Workers with
  `--effects=double-translation` needs js_of_ocaml from master; CI pins
  it until a release has it.
