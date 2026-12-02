# Plan

What remains to be done, for this repository and for
[openapi-gen](https://github.com/vouillon/openapi-gen) (the generator, the
runtime and the runners). Updated 2026-12-02.

## Now

- [ ] **Push openapi-gen** (local commits, not pushed): 88e1c88 (Stripe's
  shapes: deepObject parameters and form fields, last-item cursors, names
  from the method and the path), 31171cd (fixes from the review). Their
  `doc/generator.md` and `CHANGES.md` entries are still to write.
- [ ] **Shared schemas** (openapi-gen). Each group's module has its own copy
  of every schema it reaches: Stripe's 1,538 components become 76,084 type
  modules (5,048 distinct), 4.2 million lines, 20 minutes and 3.5 GB to
  compile. Generate the component schemas once, in units of about 100
  (`Schemas_1`, ...; more costs quadratic typing time with OCaml 5.4), in
  dependency order, recursive ones together; groups refer to them through
  `Profile.external_schema` and keep aliases (`Github_api.Issues.Issue`);
  the library's main module aliases every schema. Port the mechanism of the
  gcloud branch (`gcloud-support`, `gen/src/main.ml` in ~/tmp/gcloud), with
  the same hook, and tell the gcloud session. Cloudflare's output must not
  change (cloudflare-gen does not use library mode).

## openapi-gen

### Specifications

- [ ] **Stripe, live**: with a test-mode key (list, create, update a
  customer; deepObject bodies; pages). Then maybe a `stripe` profile:
  `STRIPE_API_KEY` (or the secret key as a bearer token, as now from
  `bearerAuth`), `Stripe-Version`, backward pages (`ending_before`, the
  first item's id), and the `people`/`persons` name collision in Accounts
  (`get_people_2`).
- [ ] **GitHub**: a `github` profile sending `X-GitHub-Api-Version` and
  `Accept: application/vnd.github+json`; a way to set `Accept` per call
  (dated stargazers). Stargazers need credentials: check them live with a
  token.
- [ ] A 2xx response with a schema other than the chosen one (9 GitHub
  operations, e.g. `get_contributors_stats` answering 202 `{}` while it
  computes) fails to decode on that status. Type the response per status,
  or fall back to `Jsont.json`.

### Runtime and runners

- [ ] **HTTP transport** (notes: `ocaml_cloud_sdk_http_transport_architecture.md`):
  today every request opens a connection (TLS handshake included), there
  is no HTTP/2 and no per-host concurrency cap (GitHub's secondary limits).
  1. Measure what connection reuse would save (e.g. a paginated listing).
  2. A transport interface below the runners (which keep retries, logs,
     pages): a client handle owning the pool, streaming bodies,
     cancellation, per-host policies.
  3. Port the current backends to it, unchanged in behaviour (fetch stays
     as it is: no curl in JavaScript).
  4. A `Curl.Multi` worker-thread backend (pooling, HTTP/2, opt-in HTTP/3),
     with thin Lwt, Eio and Async bridges. The sketch in the notes is not
     compiled: check its `ocurl` calls against the version used.
  5. Maybe later: a pure-OCaml `httpun` + `h2` backend.
- [ ] Default API headers (`API.headers`) can override the body's
  `Content-Type` and the `User-Agent` (they are applied as credentials):
  apply them after those.
- [ ] `NAME_BASE_URL` is only read by `Client.from_env`, while `NAME_LOG`
  applies everywhere: decide, and document.
- [ ] Credentials the generated `Api` cannot express: HTTP basic, API keys
  in the query or a cookie, requirements made of several schemes (they fall
  back to `NAME_TOKEN`).
- [ ] Retrying 409 by default (as Cloudflare's SDKs): Google uses 409 for
  conflicts (gcloud overrides it). Maybe per API.

### Release

- [ ] Prepare 0.1.0 (it does not wait for wasm_of_ocaml): version
  constraints between the packages of both repositories, `dune-release`
  metadata, a dry run of opam-repository's checks (lint, lower bounds,
  each package alone). Stop before tagging or submitting.

## Coordination with the gcloud branch

The Google Cloud SDK (`~/tmp/gcloud`) depends on a worktree of this
repository (`~/tmp/cloudflare-gcloud`, branch `gcloud-support`, based on
a734d639, before the split): do not delete, rebase or move it. Its
additions to the generator and runtime are to be rebased onto openapi-gen
(tell that session before changing `Profile.t`, the normalise IR,
`Emit.generate`, `Openapi_runtime.op`/`make`, `Retry.t`, `IO`/`RUNNER`):
`op.base_url` (per-operation host), `path_reserved`, int64/uint64/base64
codecs, `Retry.t.body_delay`, profile fields `base_url`, `reserved_paths`,
`formats`, `external_schema`, `Prim (Scalar _)`, enum value docs,
`Custom_response`, `Emit.generate ?header`, a `canonical` hook. Already
told (2026-12-02) of the split and of the interface changes since.

## This repository

- [ ] **Release 0.1.0**: waits for a wasm_of_ocaml release with
  `--effects=double-translation` (CI pins js_of_ocaml master until then).
- [ ] R2's `object_key` has `allowReserved` in Cloudflare's spec, but `/` is
  sent as `%2F`: check against R2 before honouring it (it changes `api/`).
- [ ] `Markdown_odoc.code_span`: a code span ending with a backslash gives
  an odoc warning (seen in Google's docs); a fix could change Cloudflare's
  output.
- [ ] Publish the API documentation (odoc on GitHub Pages), for both
  repositories.
- [ ] `checks/robust_check`'s Worker variant (fetch in workerd) is not run
  by CI.
- [ ] Host policies for Cloudflare's endpoints once the transport has them
  (REST: HTTP/2; R2: HTTP/1.1 pools).
- [ ] From the README's "Not done yet":
  - live checks of some generated bindings (Browser Rendering, AI Search,
    Media, Agent Memory, Analytics Engine SQL, Workers for Platforms): they
    need account resources, and some calls are billed;
  - edge checks needing the Workers Paid plan (tail Workers, Containers)
    or Email Routing on a zone (email);
  - the wasm_of_ocaml loader shim (`worker/shim/`), which the
    `loader-hooks` js_of_ocaml prototype would remove.
