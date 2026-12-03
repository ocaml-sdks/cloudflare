# Checks

What has been checked, and how.


**In CI**, besides `dune test`: `checks/examples_run.sh` runs the example
Workers under `wrangler dev` (local storage, no account), with both
compilers, and compares what they answer with
`checks/examples_run.expected`: `kv_counter`, `do_counter`, `notes` (D1,
KV, R2, a queue), `notes_eio` and `chat_room` (a Durable Object with
WebSockets).

All of these were run on 2026-11-27, with read-only or test resources
(zone `vouillon.org`, KV namespace `ocaml-cloudflare-kv-check`, R2 bucket
`ocaml-cloudflare-r2-check`, D1 database `ocaml-cloudflare-d1-check`, queue
`ocaml-cloudflare-queue-check`; their names then started with `cfgen-`):

- **REST, natively:**
  - DNS records with offset and cursor pagination;
  - error decoding (404, 9106);
  - TLS rejection of bad certificates (badssl.com), for both the curl and
    cohttp backends (`checks/client_check`);
  - the KV, R2 and D1 scenarios.
- **Bindings, in local workerd:** the KV, R2 and D1 scenarios, and
  streaming (25 MB), under both js_of_ocaml and wasm_of_ocaml. Also the
  rest of the R2 binding (`r2_extra_check`, 2026-11-28): multipart uploads,
  ranges, preconditions and checksums.
- **REST, from inside Workers:** the KV, R2 and D1 scenarios, under both
  compilers.
- **Worker-only APIs, in local workerd** (2026-11-28), under both
  compilers: Durable Objects (`do_check`), service bindings and the Cache
  API (`svc_check`), Analytics Engine and rate limiting (`ai_check`), and
  initialisation failures (`init_check`), WebSockets (`ws_check`), and
  TCP sockets against a local echo server, with TLS and Hyperdrive
  (`socket_check`).
- **Workers AI, live** (2026-11-28): natively over REST, and from a Worker
  through the binding and over REST.
- **On Cloudflare's edge**, re-checked on 2026-11-28 with the current
  entry point (top-level `await`, `WorkerEntrypoint` default export).
  Release builds: wasm 130 KiB gzipped, 22 ms startup; js 83 KiB, 14 ms.
  Right after a deploy, some routes answer with error 1042 for a few
  seconds, and cron triggers take a few minutes to start.
  - the KV Worker's routes, `waitUntil`, and a cron trigger;
  - the KV scenario through the binding and through REST;
  - streaming with real R2 (10 MB), last checked on 2026-11-27, with the
    earlier entry point.
- **Worker features on the edge** (2026-11-28, wasm builds, temporary
  Workers deleted after):
  - Durable Objects (`do_check`): the same results as locally. The only
    exception is `fetch` to `localhost:1`, which gets a response there.
  - WebSockets, with real hibernation (`ws_check`).
  - Workflows (`wf_check`): a retried step, sleep, an event, a
    non-retryable failure, termination.
  - HTMLRewriter (`html_check`).
  - Service bindings and the Cache API (`svc_check`); the cache works on
    `workers.dev`.
  - Typed RPC to a TypeScript Worker (`rpc_check`).
  - Not on the edge:
    - tail Workers and Containers need the Workers Paid plan;
    - email needs Email Routing on a zone.
- **`dune test`:** fixture tests of decoding, encoding and request
  building.
- **Runners against failures** (openapi-gen's `checks/robust`, in its
  CI): retries, `Retry-After`, timeouts, streamed bodies and early answers,
  against a fault-injection server, with every runner (curl, cohttp, fetch
  in node, Eio, Async). Here, `checks/robust_check` checks Cloudflare's
  instances (the response envelope, the `CLOUDFLARE_*` settings, services
  through a client), natively and in Workers.
- **Streaming through R2's REST API** (`checks/stream_rest`): 64 MiB up and
  back natively, byte-identical, with a peak memory of 23–24 MiB with curl
  and cohttp; 8 MiB from a Worker, under both compilers. A 20 MB streamed
  upload with a bad token gets its 401 from a Worker too (2026-11-29).
- **Eio and Async, live** (`checks/live_check`, 2026-11-28): DNS
  pagination, TLS rejections on badssl.com, 64 MiB through R2 with and
  without a length (peak memory 23 MiB with Eio, about 70 MiB with Async,
  mostly Async itself); the KV, R2, D1 and Queues scenarios with Lwt, Eio
  and Async (`native`, `native_eio`, `native_async` in
  `checks/{kv,r2,d1,queue}_check`); Workers AI once each with Eio and
  Async (`checks/ai_check`).
- **The guides' examples** (`doc/rest-api.md`) type-check under
  `dune test`, through mdx.
- **The examples on the edge** (2026-12-01, release wasm builds, temporary
  resources deleted after): `notes`, `notes_eio` (all routes, the KV cache,
  the queue consumer) and `chat_room` (two users; messages still delivered
  after 30 s idle, long enough for the object to hibernate).
- **Zone settings, live** (`dev/tools/zone_settings`, `dev/tools/decode_items`):
  all 56 settings of a real zone decode, a union of 67 tagged cases. One
  needed an override (`proxy_read_timeout` comes as a string). 8 are not
  in the spec and decode to `Other` with their `id`: `ech`, `minify`,
  `mobile_redirect`, `pq_keyex` and others.

A benchmark compared jsont with yojson for decoding natively, in
js_of_ocaml and in wasm_of_ocaml (`dev/notes/decode-benchmark.md`). jsont
is not faster inside Workers; it was chosen for its single codec
description and its error locations.
