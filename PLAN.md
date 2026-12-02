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

- [x] **Stripe, live** (2026-12-02): stripe-mock v0.206.0 on our spec, then
  the real API in test mode: customers (create, get with expand, update,
  unset a metadata key, list pages, search pages, delete), a PaymentIntent
  (create, confirm with a test card, partial capture), charges with
  `created[gt]`, a rejected request; all decoded. Found: `has_more` read in
  the last item (fixed in 30f43e0). Programs in
  `~/tmp/openapi-scratch/stripe-mock/` (`live-run.txt`).
- [ ] Stripe's generated names and types: the enum value `""` is a
  constructor `M` (`Empty`?), `deleted_customer` is `Customer_2`, an
  `anyOf` with one alternative stays a variant, `metadata`/`address`
  accept `String of string` where only `""` is allowed, some docs come out
  as `[@@ocaml.doc]` attributes. After the shared schemas.
- [ ] README: building `ocurl` against libcurl's GnuTLS flavour
  (`libcurl4-gnutls-dev`) cannot verify Stripe's certificate chain (2026
  DigiCert cross-signs); use `libcurl4-openssl-dev` (OpenSSL), as CI does.

- [ ] Stripe profile (it exists since 30f43e0, with `Idempotency-Key`):
  maybe `STRIPE_API_KEY`, `Stripe-Version`, backward pages
  (`ending_before`, the first item's id), and the `people`/`persons` name
  collision in Accounts (`get_people_2`).
- [ ] **GitHub**: a `github` profile sending `X-GitHub-Api-Version` and
  `Accept: application/vnd.github+json`; a way to set `Accept` per call
  (dated stargazers). Stargazers need credentials: check them live with a
  token.
- [ ] A 2xx response with a schema other than the chosen one (9 GitHub
  operations, e.g. `get_contributors_stats` answering 202 `{}` while it
  computes) fails to decode on that status. Type the response per status,
  or fall back to `Jsont.json`.

### Dates and times

Decided 2026-12-02 (Jérôme): `date-time` is `Ptime.t` and `date` is
`Ptime.date` in openapi-gen's default profile, and in Cloudflare's too
(before 0.1.0: a breaking change in `api/`), as in the gcloud SDK.

- [ ] Port the gcloud branch's `formats` hook (`formats : typ:string ->
  format:string -> scalar option`, `scalar = { ocaml; codec; to_text;
  zero }`, `Prim (Scalar _)`), same names and meaning.
- [ ] Codecs in openapi-runtime (a `ptime` dependency; gcloud will use
  ours, it has none): decode RFC 3339 with any UTC offset and 0 to 9
  fractional digits, precision kept; encode in UTC with `Z` and only the
  fractional digits needed (at most 9); `date` likewise; text forms (the
  scalar's `to_text`) for query, path and header parameters, the same
  format as the JSON string; `zero = None` (timestamp members stay
  options); named values gcloud can refer to (e.g. `Openapi_runtime.date_time`
  and its text conversion; it maps Google's `google-datetime` to them).
  Leniency: `""` is absent for optional fields; a malformed required value
  fails decoding.
- [ ] Cloudflare: check that its timestamps parse (the spec's examples, the
  live checks), regenerate `api/`, update the examples and docs; CHANGES.
- [ ] Round-trip tests compare instants, not text (`…23.5Z` re-encodes as
  `…23.500000000Z`).

### Rate limits and HTTP behaviour

From GitHub's REST best practices and rate-limit pages (2026-03-10), checked
against the runtime (2026-12-02):

Done on 2026-12-02 (openapi-gen 30f43e0, 047699c; Cloudflare b2bbba3e): the
first six items below and the error headers (`API.retry_rules`,
`Retry.classify`, `Rate_limited` errors, `?idempotent` per call and per op,
idempotency keys, `github` and `stripe` profiles), plus `exchange`, `sleep`
and `now` in the runners and the cohttp `Content-Range` framing fix. Next:
redirects, pacing, Stripe's error fields.

- [x] **Rate-limited 403s are not recognised.** GitHub answers 403 (or
  429) with `x-ratelimit-remaining: 0` (primary limit) or a message saying
  a secondary limit was hit; 403 is never retried today. Retry decisions
  only see the status (`Retry.t.retryable : int -> bool`): they need the
  headers and the body too (as the gcloud branch's `body_delay`). Per API.
- [x] **`x-ratelimit-reset` is ignored**: with `remaining: 0`, wait until
  the reset (epoch seconds), or fail at once with the reset time when it is
  further than `max_retry_after`.
- [x] **Backoff far too short for secondary limits**: without `retry-after`,
  GitHub says wait at least a minute, then back off exponentially; ours is
  0.5 s doubling up to 8 s, 2 retries. Retrying sooner risks a ban.
- [x] **Non-idempotent requests are retried** (POST, PATCH after a 5xx or
  a transport error): creating an issue twice on GitHub. Retry only
  idempotent methods by default, or send an idempotency key where the API
  takes one (Stripe's `Idempotency-Key`, which its SDKs set on every POST).
- [x] **409 is retried** (as in Cloudflare's SDKs); for GitHub (and Google)
  it is a conflict (a merge, an empty repository). Per API.
- [ ] **No pacing**: GitHub wants serial requests (at most 100 concurrent
  across REST and GraphQL, 900 points per minute for REST, 2,000 for
  GraphQL, 80 content-creating requests per minute) and at least 1 s
  between mutations. A per-client queue in the runners (they have `sleep`):
  a concurrency cap and a minimum interval between mutations, per API
  (`API`), before the transport's per-host policies exist.
- [x] **Errors lose the headers**: a rate-limit error should carry them
  (`x-ratelimit-*`, `retry-after`, `x-github-request-id`), and successful
  responses should be able to report them (a log event or a hook), since
  GitHub says to pace on `x-ratelimit-remaining`.
- [ ] **Redirects are not followed** (backends use `followlocation false`
  and `redirect: "manual"`): GitHub says to follow 301, 302 and 307 for any
  request (a renamed repository answers 301). Follow them, keeping
  credentials on the same host only; the operations that only redirect
  keep returning the raw response.
- [ ] **Conditional requests**: a 304 does not count against GitHub's
  primary limit. An opt-in cache in the client (ETag or Last-Modified per
  URL, `If-None-Match`, the cached body on 304); 304 is an error today.
- [ ] `x-poll-interval` (polling notifications or events): expose it.
- [ ] Repeated 4xx and 5xx must not be ignored (GitHub may suspend an app):
  nothing to do in the runtime beyond reporting them, but say so in the
  docs. A private resource without access may be a 404, not a 403.

### GraphQL (GitHub)

Not OpenAPI: `POST https://api.github.com/graphql` with
`{"query", "variables"}`, answering `{"data", "errors"}`, HTTP 200 even
with errors (including a primary rate limit, with `x-ratelimit-remaining:
0`); a secondary limit may be 200 or 403. Costs are points (a query's
`rateLimit { cost remaining resetAt }`), connections need `first` or
`last` (1 to 100, at most 500,000 nodes), and pages are cursors (`pageInfo
{ hasNextPage endCursor }`, `after:`). Requests over 10 s are cut (502 or
504) and cost extra points.

- [ ] A small GraphQL client on the runtime: an op from a query, variables
  and a jsont codec for `data` (`'a op`, so every runner and retry policy
  applies); `errors` decoded (a partial result with errors, or an error);
  rate limits recognised in a 200 (`RATE_LIMITED`, `remaining: 0`);
  `fold_connection` for cursor pages.
- [ ] Later, maybe: typed queries from GitHub's GraphQL schema (generated
  codecs, or graphql_ppx).

### Integers on js_of_ocaml and wasm_of_ocaml

- [ ] `integer` is OCaml `int` (also `int32` and `uint32`), decoded with
  `Jsont.int`: under js_of_ocaml values from 2^31 fail to decode, under
  wasm_of_ocaml from 2^30 (31-bit ints), and one such member fails the
  whole response. Examples: Google's 592 `uint32` members (AS numbers
  around 4.2e9), Stripe's Unix timestamps (around 1.8e9, over 2^30), any
  large count or size. Natively ints have 63 bits. To decide: map `uint32`
  (and `int64`, and integers without a format?) to `Int64`/`float`, or make
  the codec lenient on those targets; Cloudflare's Workers run under both.
  (From the gcloud review; gcloud routes `uint32` to int64 on its side.)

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
