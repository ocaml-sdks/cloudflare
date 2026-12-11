# To do

The work planned on the Cloudflare SDK. A finished item is deleted from
this list: [CHANGES.md](CHANGES.md) says what was done. The work on the
generators and runners is in the lists of
[openapi-gen](https://github.com/ocaml-sdks/openapi-gen/blob/main/TODO.md)
and [graphql-gen](https://github.com/ocaml-sdks/graphql-gen/blob/main/TODO.md).

## Release

- **Release 0.1.0**, with openapi-gen and graphql-gen. It no longer
  waits for wasm_of_ocaml: Lwt Workers build with `--effects=disabled`
  and Eio Workers with `--effects=cps`, with the released compilers.
  Once a release accepts `--effects=double-translation`, move the Eio
  Workers to it, which is faster.

## Bindings

- **More of the Analytics API.** `gen/graphql.keep` names an account's
  datasets for the SDK's services, and a zone's traffic, firewall
  events, DNS queries, routed email and Workers. `checks/graphql_check`
  found rows in the hourly traffic and the DNS queries only: the other
  new datasets are queried, but their rows have not been decoded. A dataset that a program does not query costs it a few KB, but
  the whole schema takes minutes to build: a package of its own,
  `cloudflare-api.graphql-full`, would offer it to those who want it.
- **R2's `object_key`** has `allowReserved` in Cloudflare's
  specification, but `/` is sent as `%2F`. Check against R2 before
  honouring it, since it changes `api/`.
- **A cap on the connections to R2's S3 endpoint**, once the transport
  has one (an item of
  [openapi-gen's list](https://github.com/ocaml-sdks/openapi-gen/blob/main/TODO.md)),
  if the SDK ever talks to that endpoint: today R2's objects go through
  the REST API. The HTTP versions need nothing: libcurl negotiates
  HTTP/2 with the REST API and HTTP/1.1 with R2's S3 endpoint, by ALPN.

## Checks

- **`checks/robust_check`'s Worker variant**, `fetch` in workerd, is
  not run by CI.
- **`checks/robust` over TLS.** It runs over plain HTTP only. A run with
  TLS, a fault server with a self-signed certificate and each runner
  given its CA, would also cover logs at the debug level over TLS. With
  openapi-eio, the `tls.tracing` log source dumps decrypted records,
  tokens and bodies included, at the debug level: documented, not
  filtered by the runner.
- **Live checks of some generated bindings**: Browser Rendering, AI
  Search, Media, Agent Memory, Analytics Engine SQL, Workers for
  Platforms. They need account resources, and some calls are billed.
- **Checks at the edge that need the Workers Paid plan** (tail Workers,
  Containers) or Email Routing on a zone (email).

## Workers

- **The wasm_of_ocaml loader shim**, `worker/shim/`, which js_of_ocaml's
  `loader-hooks` prototype would remove.
- **`eio_wrap` as a package of its own**, once something besides the
  Workers bindings needs it: it writes direct-style Eio wrappers of any
  Lwt interface, and only the names of `await_lwt` and `to_lwt` are
  Cloudflare's, which would become options.
