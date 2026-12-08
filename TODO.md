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

- **openapi-gen's main.** CI is pinned at openapi-gen d9b396e, 37
  commits behind main, whose generator names acronyms and path
  parameters with a default differently. Move the pin, regenerate, and
  review what changes in `api/` and `worker/generated/`. Then
  `gen/update-spec.sh` can use `openapi-gen-diff`, which openapi-gen now
  installs, instead of `dev/tools/api_diff`, its copy.
- **The Analytics API from graphql-gen.** `cloudflare-api.graphql` has
  the roots, an account and `workersInvocationsAdaptive`, a zone and
  `httpRequests1dGroups`, written by hand. graphql-gen, with a keep list,
  is to write them instead. Its rate limits: 300 queries over 5 minutes
  per token (a 429), or `budget` errors with account-based limits.
- **R2's `object_key`** has `allowReserved` in Cloudflare's
  specification, but `/` is sent as `%2F`. Check against R2 before
  honouring it, since it changes `api/`.
- **Host policies** for Cloudflare's endpoints, once the transport has
  them: HTTP/2 for the REST API, pools of HTTP/1.1 connections for R2.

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
