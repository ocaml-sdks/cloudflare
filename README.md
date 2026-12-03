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

## Getting started

The packages are not released yet: pin them from this repository and from
[openapi-gen](https://github.com/ocaml-sdks/openapi-gen) (the generator, the
runtime and the runners, for any OpenAPI specification). Workers built
with wasm_of_ocaml need js_of_ocaml and wasm_of_ocaml from master for now
(the `--effects=double-translation` mode, see below).

```sh
opam pin add -n git+https://github.com/ocaml-sdks/openapi-gen.git
opam pin add -n git+https://github.com/ocaml-sdks/cloudflare.git
opam install openapi-lwt-curl          # the REST API, natively
# Workers:
for p in js_of_ocaml-compiler js_of_ocaml js_of_ocaml-ppx js_of_ocaml-lwt wasm_of_ocaml-compiler; do
  opam pin add -n "$p" "git+https://github.com/ocsigen/js_of_ocaml.git#master"
done
opam install cloudflare-worker openapi-lwt-js cloudflare-gen wasm_of_ocaml-compiler
```

**Calling the REST API** (natively, with the curl backend). `dune`:

```dune
(executable
 (name main)
 (libraries cloudflare-api-lwt openapi-lwt-curl cloudflare-api.zones lwt.unix))
```

`main.ml`, listing your zones (`CLOUDFLARE_API_TOKEN=... dune exec ./main.exe`):

```ocaml
let () =
  let auth = Cloudflare_runtime.Token (Sys.getenv "CLOUDFLARE_API_TOKEN") in
  Lwt_main.run
    (let open Lwt.Syntax in
     let+ zones = Cloudflare_lwt.all ~auth (Cloudflare_api_zones.list ()) in
     List.iter (fun (z : Cloudflare_api_zones.Zone.t) -> print_endline z.name) zones)
```

Each area of the API is a library (`cloudflare-api.dns`,
`cloudflare-api.workers`, …: see [the REST API guide](doc/rest-api.md)).

**A Worker**, here serving the values of a KV namespace. `wrangler.toml`:

```toml
name = "my-worker"
main = "_build/default/dist/index.js"
compatibility_date = "2026-11-01"

[[kv_namespaces]]
binding = "KV"
id = "local-kv"   # the namespace's id, to deploy
```

`worker.ml` (`Env` is generated, see below):

```ocaml
let () =
  Cloudflare_worker.run
    ~fetch:(fun req env _ctx ->
      let open Lwt.Syntax in
      let+ v = Cloudflare_worker.Kv.get (Env.kv env) (Cloudflare_worker.Request.path req) in
      Cloudflare_worker.Response.text (Option.value v ~default:"not found"))
    ()
```

`dune` (`worker-bundle` turns wasm_of_ocaml's output into a Worker
directory; for js_of_ocaml, see `examples/kv_counter/dune`):

```dune
(executable
 (name worker)
 (modes wasm)
 (libraries cloudflare-worker openapi-lwt-js lwt)
 (wasm_of_ocaml (flags (:standard --effects=double-translation))))

(rule
 (targets (dir dist))
 (deps worker.bc.wasm.js worker.bc.wasm.assets)
 (action (run %{bin:worker-bundle} worker.bc.wasm.js dist)))
```

`dune-project` needs `(using directory-targets 0.1)`, for the `dist`
directory. Then:

```sh
npm install --save-dev wrangler typescript
cloudflare-gen-env --wrangler wrangler.toml .   # env.ml, env.mli: typed bindings
dune build ./dist
npx wrangler dev                                # or: npx wrangler deploy
```

More in [Writing Workers](doc/workers.md) and the [examples](examples/).

## Packages

| Package | Contents |
|---|---|
| `cloudflare-api` | `Cloudflare_runtime`, plus one library per area of the API: `cloudflare-api.dns` (`Cloudflare_api_dns`), `cloudflare-api.zones`, … (144 areas, 3,686 operations) |
| `cloudflare-api-lwt` | `Cloudflare_lwt`: `run`, `fold_pages`, `all`, … (`openapi-lwt` for Cloudflare's API). Link one of the three backends below |
| `openapi-lwt-curl` | Native backend: libcurl (ocurl), each transfer in a thread of its own (from openapi-gen) |
| `openapi-lwt-cohttp` | Native backend: cohttp-lwt-unix. With OpenSSL 4, needs ssl ≥ 0.8.1 (from openapi-gen) |
| `openapi-lwt-js` | `fetch` backend, for js_of_ocaml and wasm_of_ocaml (from openapi-gen) |
| `cloudflare-api-eio` | `Cloudflare_eio`: the same with Eio, natively (`openapi-eio`: cohttp-eio, TLS from tls-eio) |
| `cloudflare-api-async` | `Cloudflare_async`: the same with Async (`openapi-async`: libcurl, each transfer in a thread of its own) |
| `cloudflare-services-lwt` | `Cloudflare_services_lwt`: KV, R2, D1, Queues and Workers AI over the REST API, with Lwt (natively and in Workers) |
| `cloudflare-services-eio` | `Cloudflare_services_eio`: KV, R2, D1, Queues and Workers AI over the REST API, with Eio |
| `cloudflare-services-async` | `Cloudflare_services_async`: the same with Async |
| `cloudflare-services` | The service interfaces (`Cloudflare_kv.S`, `Cloudflare_r2.S`, `Cloudflare_d1.S`, `Cloudflare_queues`, `Cloudflare_ai.S`), and their REST implementations as functors over a runner (`Cloudflare_services_rest`) |
| `cloudflare-worker` | `Cloudflare_worker` (handlers, requests, responses, `fetch`, Cache API, WebSockets, and the `Kv`, `R2`, `D1`, `Queues`, `Ai`, `Service`, `Rate_limit` and `Analytics_engine` bindings), `Cloudflare_stream` (`.stream`), `Cloudflare_durable_object` (`.durable-object`), `Cloudflare_workflow` (`.workflow`), `Cloudflare_html_rewriter` (`.html-rewriter`), `Cloudflare_rpc` (`.rpc`), `Cloudflare_email` (`.email`), `Cloudflare_email_message` (`.email-message`), `Cloudflare_tail` (`.tail`), `Cloudflare_socket` (`.socket`), the 19 generated runtime bindings (`.generated`), optional direct-style Eio support (`.eio`, `.eio.durable-object`, `.eio.flow`, `.eio.bindings`), `Cloudflare_js` (`.js`, helpers for writing bindings), and `worker-bundle` |
| `cloudflare-gen` | The generators (`gen/gen-api.sh`, on the `openapi-gen` library; `gen/gen-workers.sh`, i.e. `cloudflare-gen-workers`) and `cloudflare-gen-env` (typed Worker environments) |

`openapi-lwt-js` and `cloudflare-worker` need js_of_ocaml >= 6.4.0,
the first release with `Js_of_ocaml.Fetch`, `Js_of_ocaml.Promise` and
`Js_of_ocaml_lwt.Promise`. Building wasm Workers as the checks do
(`--effects=double-translation`) needs wasm_of_ocaml from master for now:
6.5.0 does not accept that mode for wasm. CI pins master for this.

## Documentation

[The API documentation](https://ocaml-sdks.github.io/cloudflare/) comes
from the code (`dune build @doc`, published from `main` by CI), including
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

- `api/`: the generated REST API, one directory and library per area.
- `runtime/`: `Cloudflare_runtime` (`Openapi_runtime` and `Openapi_runner`
  with Cloudflare's base URL, envelope, credentials, settings and logs); `runtime/lwt/`,
  `runtime/eio/`, `runtime/async/`: `Cloudflare_lwt`, `Cloudflare_eio`
  and `Cloudflare_async`, the instances of openapi-gen's runners for
  Cloudflare's API.
- `services/`: KV, R2, D1, Queues and Workers AI.
  - `{kv,r2,d1,queues,ai}/`: the interfaces (`Cloudflare_kv.S`, ...).
  - `rest/`: their REST implementations, as functors over a runner.
  - `lwt/`, `eio/`, `async/`: the instances (`Cloudflare_services_lwt`, ...).
- `worker/`: Workers in OCaml.
  - `Cloudflare_worker` (handlers, requests, responses, the Cache API,
    WebSockets, and the KV, R2, D1, Queues, Workers AI, service, rate
    limiting and Analytics Engine bindings);
  - `stream/`, `rpc/`, `durable_object/`, `workflow/`, `html_rewriter/`,
    `email/`, `email_message/`, `tail/`, `socket/`;
  - `generated/`: the bindings generated from the runtime's declarations;
  - `eio/`: `Cloudflare_worker_eio`, Workers in direct style;
  - `js/`: `Cloudflare_js`, helpers for bindings;
  - `bundle/` (`worker-bundle`), `shim/` (the loader shim), `env/`
    (`cloudflare-gen-env`) and `gen-env.sh`.
- `gen/`: the generators and their inputs.
  - `gen-api.sh` regenerates `api/` from `spec/openapi.json`,
    `overrides.json` (corrections to the spec) and `groups.json`;
    `update-spec.sh` updates the spec, regenerates, and summarizes the
    changes;
    `gen-workers.sh` regenerates `worker/generated/` from
    `workers/bindings.json` and `workers/types/runtime.d.ts`.
  - `test/`: the generator on a small synthetic spec (recursive types,
    unions sharing a case, members of types sent in requests), checked by
    decoding and encoding with the generated module.
  - `src/`: the code, on the `openapi-gen` library.
    `cloudflare_profile.ml` (Cloudflare's profile), `main.ml`
    (`cloudflare-gen`: one library per area); `ts_schema.ml`,
    `workers_emit.ml`, `workers_gen.ml` (`cloudflare-gen-workers`, also
    used by `cloudflare-gen-env`).
  - `workers/extract/`: the TypeScript-to-JSON extractor.
- `examples/`: small programs to start from. Their dune files use the
  packages' public names and `%{bin:worker-bundle}`, so they build outside
  this repository too, with the packages installed: the project's
  `dune-project` then needs `(using directory-targets 0.1)` (for the
  bundle). Their wasm builds use `--effects=double-translation`:
  wasm_of_ocaml from master, see above.
  - `dns_records`: the same code natively and in a Worker (the DNS
    records of a zone, through the REST API);
  - `kv_counter`: a Worker with a typed environment, counting visits in
    Workers KV through its binding;
  - `notes`: a JSON API on D1, with a KV read cache, R2 attachments and a
    queue of events (runs locally with `wrangler dev`, no account needed);
    `notes_eio`, the same in direct style with Eio (needs eio_js), asking
    the cache and the database concurrently;
  - `do_counter`: exact counters with a Durable Object written in OCaml;
  - `chat_room`: chat rooms, one Durable Object each, with hibernatable
    WebSockets, SQLite history, an alarm and an RPC method (`client.mjs`
    connects two users);
  - `zone_report`: the DNS records of each zone counted by type, read
    concurrently with Eio (native);
  - `r2_copy`: copying files to and from R2, streamed, with Lwt (native).
- `checks/`: what the [checks](doc/checks.md) run, locally, live and on
  the edge:
  - `robust_check`: Cloudflare's instances of the runners (envelope,
    settings from the environment, services through a client) against
    `fault_server.py` (retries and timeouts: openapi-gen's
    `checks/robust`);
  - `live_check`, `client_check`: the live API (Eio and Async; clients,
    read-only);
  - `{kv,r2,d1,queue,ai}_check`: the service scenarios, through bindings
    and REST; `r2_extra_check`: the R2 binding's extras;
  - `do_check`, `svc_check`, `ws_check`, `rpc_check`, `wf_check`,
    `container_check`: Durable Objects, service bindings and the Cache
    API, WebSockets, typed RPC, Workflows, Containers;
  - `html_check`, `email_check`, `tail_check`, `socket_check`,
    `vec_check`, `gen_check`, `stream_check`, `stream_rest`,
    `init_check`, `exn_check`;
  - `eio_*_check`, `do_eio_check`: the same with Eio.
- `doc/`: the guides (Markdown, also built as odoc pages).
- `test/`: unit tests. `dev/`: development tools (`tools/`, `doccheck/`)
  and `notes/` (decoding benchmark, wasm integers).

## Development

The generator, the runtime and the runners are in
[openapi-gen](https://github.com/ocaml-sdks/openapi-gen): pin it (as in
Getting started), or, to work on both, put a checkout of it in this
directory (it is ignored by git), e.g. a symbolic link to a sibling
checkout, which dune then builds with the rest:

```sh
git clone https://github.com/ocaml-sdks/openapi-gen.git ../openapi-gen
ln -s ../openapi-gen openapi-gen
```

CI pins openapi-gen to a commit (in `.github/workflows/ci.yml` and
`spec-update.yml`): bump it together with the code that needs it.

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
