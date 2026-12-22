# OCaml bindings for Cloudflare

This repository lets you use Cloudflare from OCaml, in two ways:

- **Call Cloudflare's REST API**, from a native program or from a Worker.
  All of it is covered, area by area, generated from
  Cloudflare's OpenAPI specification, with their documentation. You send
  the requests with Lwt, Eio or Async.
- **Write Cloudflare Workers in OCaml**, compiled to JavaScript with
  js_of_ocaml or to WebAssembly with wasm_of_ocaml, with Lwt or Eio.
  Workers can use Durable Objects, Workflows, Containers, RPC,
  WebSockets, HTMLRewriter, email, TCP sockets and some twenty other
  runtime APIs.

KV, R2, D1, Queues and Workers AI have one interface each, with two
implementations: one over a Worker's bindings, one over the REST API.
Code written against the interface runs in both places.

The generator, the runtime and the runners that send the requests are a
separate project, [openapi-gen](https://github.com/ocaml-sdks/openapi-gen),
which works with any OpenAPI specification.

## Getting started

The packages are not released yet. Pin them from this repository, from
openapi-gen and graphql-gen, and from navette, whose `navette-kit`
openapi-gen's runtime uses:

```sh
opam pin add -n navette-kit.0.1 git+https://github.com/ocaml-sdks/navette.git
opam pin add -n git+https://github.com/ocaml-sdks/openapi-gen.git
opam pin add -n git+https://github.com/ocaml-sdks/graphql-gen.git
opam pin add -n git+https://github.com/ocaml-sdks/cloudflare.git
opam install cloudflare-api-lwt openapi-lwt-curl
```

### Calling the REST API

This program lists your zones. Its `dune` file:

```dune
(executable
 (name main)
 (libraries cloudflare-api-lwt openapi-lwt-curl cloudflare-api.zones lwt.unix))
```

and `main.ml`:

```ocaml
let () =
  let client = Cloudflare_lwt.Client.make (Cloudflare_runtime.Token (Sys.getenv "CLOUDFLARE_API_TOKEN")) in
  Lwt_main.run
    (let open Lwt.Syntax in
     let+ zones = Cloudflare_lwt.all client (Cloudflare_api_zones.list ()) in
     List.iter (fun (z : Cloudflare_api_zones.Zone.t) -> print_endline z.name) zones)
```

Run it with `CLOUDFLARE_API_TOKEN=... dune exec ./main.exe`.
`Cloudflare_api_zones.list` describes the request, and
`Cloudflare_lwt.all` sends it, following the pages of the list.
`openapi-lwt-curl` sends requests with libcurl. Each area of the API is a
library: `cloudflare-api.dns`, `cloudflare-api.workers`, and so on.
[The REST API guide](doc/rest-api.md) shows the rest.

### Writing a Worker

This Worker answers each request with the value stored under its path in
a KV namespace. It is compiled with wasm_of_ocaml. Install it, and the
Worker packages:

```sh
opam install cloudflare-worker openapi-lwt-js cloudflare-gen wasm_of_ocaml-compiler
```

The Worker's configuration, `wrangler.toml`, declares a KV namespace
under the name `KV`:

```toml
name = "my-worker"
main = "_build/default/dist/index.js"
compatibility_date = "2026-11-01"

[[kv_namespaces]]
binding = "KV"
id = "local-kv"   # the namespace's id, to deploy
```

`worker.ml` registers a `fetch` handler, which is called for each
request:

```ocaml
let () =
  Cloudflare_worker.run
    ~fetch:(fun req env _ctx ->
      let open Lwt.Syntax in
      let+ v = Cloudflare_worker.Kv.get (Env.kv env) (Cloudflare_worker.Request.path req) in
      Cloudflare_worker.Response.text (Option.value v ~default:"not found"))
    ()
```

`Env` is generated from `wrangler.toml`: `Env.kv env` is the KV
namespace, with its OCaml type. The `dune` file compiles the Worker with
wasm_of_ocaml, then `worker-bundle` turns the output into a directory
that wrangler can run:

```dune
(executable
 (name worker)
 (modes wasm)
 (libraries cloudflare-worker openapi-lwt-js lwt)
 (wasm_of_ocaml (flags (:standard --effects=disabled))))

(rule
 (targets (dir dist))
 (deps worker.bc.wasm.js worker.bc.wasm.assets)
 (action (run %{bin:worker-bundle} worker.bc.wasm.js dist)))
```

The Worker uses no effect handlers, so it is compiled with
`--effects=disabled`. A Worker written with Eio needs `--effects=cps`.
`dune-project` needs `(using directory-targets 0.1)`, since `dist` is a
directory. Then generate `Env`, build, and run the Worker locally:

```sh
npm install --save-dev wrangler typescript
cloudflare-gen-env --wrangler wrangler.toml .   # writes env.ml and env.mli
dune build ./dist
npx wrangler dev                                # or: npx wrangler deploy
```

[Writing Workers](doc/workers.md) explains each step, and
[examples/](examples/) has complete Workers to start from.

## Packages

| Package | What it has |
|---|---|
| `cloudflare-api` | The REST API: one library per area, such as `cloudflare-api.dns` (module `Cloudflare_api_dns`), and `Cloudflare_runtime` |
| `cloudflare-api-lwt` | `Cloudflare_lwt`, which runs operations with Lwt. Link a backend with it: `openapi-lwt-curl` or `openapi-lwt-cohttp` natively, `openapi-lwt-js` in a Worker |
| `cloudflare-api-eio` | `Cloudflare_eio`, which runs operations with Eio, natively |
| `cloudflare-api-async` | `Cloudflare_async`, which runs operations with Async. Link its backend with it: `openapi-async-curl` |
| `cloudflare-services` | The interfaces of KV, R2, D1, Queues and Workers AI |
| `cloudflare-services-lwt`, `-eio`, `-async` | Their implementations over the REST API, one library per service (`cloudflare-services-lwt.kv` and so on) |
| `cloudflare-worker` | Workers in OCaml, their bindings, and `worker-bundle` |
| `cloudflare-gen` | The generators, and `cloudflare-gen-env`, which generates a Worker's `Env` module |

The `openapi-lwt-*` backends come from openapi-gen. `openapi-lwt-js` and
`cloudflare-worker` need js_of_ocaml 6.4.0 or later.

## Documentation

The [API documentation](https://ocaml-sdks.github.io/cloudflare/) is
generated from the code, and includes the REST API's documentation. The
guides:

- [The REST API](doc/rest-api.md): sending requests, pagination, errors,
  retries, streaming, Eio and Async.
- [Writing Workers](doc/workers.md): handlers, building, the typed
  environment, streams, WebSockets, HTMLRewriter, email, TCP sockets.
- [Workers with Eio](doc/workers-eio.md): Workers in direct style.
- [RPC, Durable Objects, Workflows and Containers](doc/durable-objects.md).
- [Services](doc/services.md): KV, R2, D1, Queues and Workers AI, through
  bindings or the REST API.
- [Generated Worker bindings](doc/generated-bindings.md): Vectorize,
  Hyperdrive, Images and the other bindings generated from the runtime's
  TypeScript declarations.
- [The generator](doc/generator.md): how the REST API bindings are
  generated, and how to update them.
- [Checks](doc/checks.md): what has been tested, and where.

## Development

To work on this repository and openapi-gen or graphql-gen together, put
a checkout of each in this directory, for example as a symbolic link.
Git ignores them, and dune builds them with the rest:

```sh
git clone https://github.com/ocaml-sdks/openapi-gen.git ../openapi-gen
ln -s ../openapi-gen openapi-gen
git clone https://github.com/ocaml-sdks/graphql-gen.git ../graphql-gen
ln -s ../graphql-gen graphql-gen
```

A graphql-gen checkout must not hold its own link to openapi-gen, or
dune sees each of openapi-gen's libraries twice.

CI pins openapi-gen and graphql-gen to commits, in
`.github/workflows/ci.yml` and `spec-update.yml`. Bump them together with
the code that needs them.

The repository's directories:

- `api/`: the generated REST API, one library per area;
- `runtime/`: `Cloudflare_runtime`, and the runners `Cloudflare_lwt`,
  `Cloudflare_eio` and `Cloudflare_async`;
- `services/`: KV, R2, D1, Queues and Workers AI;
- `worker/`: the Worker libraries, `worker-bundle` and
  `cloudflare-gen-env`;
- `gen/`: the generators, Cloudflare's OpenAPI specification and its
  corrections;
- `examples/`: programs to start from, natively and in Workers;
- `checks/`: the programs that the [checks](doc/checks.md) run;
- `doc/`: the guides;
- `test/`: unit tests;
- `dev/`: development tools and notes.

## Not done yet

- **Some generated bindings are only type-checked**: Browser Rendering,
  AI Search, Media, Agent Memory, Analytics Engine SQL and Workers for
  Platforms. Checking them needs account resources, and some calls are
  billed.
- **Tail Workers and Containers are only checked locally**: on
  Cloudflare's edge, they need the Workers Paid plan.
- **Workers compiled with wasm_of_ocaml need a loader shim**
  (`worker/shim/`). A prototype on a js_of_ocaml branch, `loader-hooks`,
  removes the need for it.
- **Eio Workers compiled with wasm_of_ocaml use `--effects=cps`**, which
  makes all of the program's code slower. `--effects=double-translation`
  only slows down the code that runs under an effect handler, but no
  released wasm_of_ocaml accepts it yet.
