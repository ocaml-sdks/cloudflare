## 0.1.0

First release. OCaml bindings for Cloudflare's REST API, and Cloudflare
Workers written in OCaml.

### The REST API

- `cloudflare-api` covers the whole REST API: 144 areas and 3,687
  operations, generated from Cloudflare's OpenAPI specification, with
  their documentation. Each area is a library, such as
  `cloudflare-api.dns`.
- Types are as precise as the specification allows: records with a
  `make` function, unions, recursive types, dates as Ptime values, and
  64-bit integers that work under js_of_ocaml and wasm_of_ocaml. Request
  bodies can be JSON, forms or multipart forms, such as Worker script
  uploads.
- Decoding is lenient, like that of Cloudflare's Go SDK, and
  `gen/overrides.json` corrects the specification where the live API
  differs from it.
- To clear a member, such as a DNS record's comment, `Some None` sends
  `null`: `make` takes the value, and a record update sends `null`,
  `{ (make ...) with comment = Some None }`.

### Running requests

- `Cloudflare_lwt`, `Cloudflare_eio` and `Cloudflare_async` send
  requests with Lwt, Eio and Async. Lwt runs natively, with libcurl or
  cohttp, and in Workers, with `fetch`. They come from
  [openapi-gen](https://github.com/ocaml-sdks/openapi-gen).
- Lists are followed page by page, whatever the operation's kind of
  pagination: cursor, page token, page number, offset or `Link` header.
- Failed requests are retried as Cloudflare's SDKs do, rate limits
  included, with `Retry-After` honoured. Requests time out, and redirects
  are followed.
- Request and response bodies can be streamed. A body that stalls is
  aborted, never cut short silently.
- Errors decode Cloudflare's error bodies, and print as one line, in
  plain text: a JSON value that does not decode or encode, in a request,
  a KV value, a queue message or a Worker's response, gives jsont's
  message with the path to the value, without the colours jsont adds in
  a terminal.
- A client holds the credentials and settings, and every function of a
  runner takes one first: `Cloudflare_lwt.all client op`. `Client.from_env`
  reads `CLOUDFLARE_API_TOKEN`, or the legacy global key, or a user
  service key. `CLOUDFLARE_LOG=debug` logs every request, with secrets
  removed. `items` gives the items of a list as they are needed, and
  `bound client` binds the functions to a client.
### Analytics through GraphQL

- `cloudflare-api.graphql` sends queries to the GraphQL Analytics API
  with the same runners, written as documents or as typed queries of
  [graphql-select](https://github.com/ocaml-sdks/graphql-gen). It has a
  few of the schema's types, written by hand: the roots, an account and
  the invocations of its Workers, a zone and its daily HTTP traffic.
- Cloudflare's retry rules treat the GraphQL API's `budget` errors as
  rate limits.

### Services

- `cloudflare-services` gives KV, R2, D1, Queues and Workers AI one
  interface each, with two implementations: over the REST API, for Lwt,
  Eio and Async, and over a Worker's bindings. Code written against the
  interface runs in both places. The REST implementations are one library
  per service and runner, such as `cloudflare-services-lwt.kv`, whose
  module is `Cloudflare_kv_lwt`.
- JSON helpers for KV and Queues, R2 multipart uploads, ranges,
  preconditions and checksums, and Workers AI models with typed inputs,
  binary outputs and streamed text.
- Each REST service exposes the operations it runs, to drop down to the
  generated API.

### Workers

- `cloudflare-worker` writes Workers in OCaml, compiled with js_of_ocaml
  or wasm_of_ocaml:
  - handlers for `fetch`, `scheduled`, `queue`, `email` and `tail`
    events;
  - requests, responses, streams, the Cache API and WebSockets;
  - Durable Objects with storage, SQL, alarms and hibernating
    WebSockets; Workflows; Containers;
  - typed RPC between Workers, and to TypeScript Workers;
  - HTMLRewriter, email, Analytics Engine, rate limiting, and TCP
    sockets with TLS.
- `cloudflare-worker.eio` writes the same Workers in direct style, with
  Eio.
- Bindings generated from the Workers runtime's TypeScript declarations:
  Vectorize, Hyperdrive, Secrets Store, Images, Browser Rendering,
  Workers for Platforms, AI Search, Stream, Pipelines and more.
- `cloudflare-gen-env` generates a Worker's typed environment from its
  wrangler configuration, and `worker-bundle` turns compiled OCaml into a
  Worker.
- Examples: `notes`, a JSON API on D1, KV, R2 and a queue; `notes_eio`,
  the same with Eio; `chat_room`, a Durable Object with WebSockets.
