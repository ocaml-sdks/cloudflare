# Plan

What remains to be done, for this repository and for
[openapi-gen](https://github.com/ocaml-sdks/openapi-gen) (the generator, the
runtime and the runners). Updated 2026-12-04.

## Now

As of 2026-12-04, openapi-gen's main is the 0.1.0 candidate, not
tagged, and this repository's CI is pinned to f1b292b (credentials
providers, path encoders, pacing by operation) and graphql-gen's 0aa3ce6
(queries paced as reads). Since 2026-12-03:
read-only members are left out of patches, `x-oneof` groups are variants,
both repositories' guides and API references are rewritten for readers,
the GraphQL packages moved to their own repository,
[graphql-gen](https://github.com/ocaml-sdks/graphql-gen), and a second
review's findings are fixed (see "Runtime and runners"). Next: prepare
0.1.0 (see "Release" below), then the GraphQL generator, in graphql-gen.

The CI pin: bump it in `.github/workflows/{ci,spec-update}.yml` with the
code that needs it. A floating pin let an openapi-gen push break a run
here.

## openapi-gen

### Specifications

- [x] **Stripe, live** (2026-12-02): stripe-mock v0.206.0 on our spec, then
  the real API in test mode: customers (create, get with expand, update,
  unset a metadata key, list pages, search pages, delete), a PaymentIntent
  (create, confirm with a test card, partial capture), charges with
  `created[gt]`, a rejected request; all decoded. Found: `has_more` read in
  the last item (fixed in 30f43e0). Programs in
  `~/tmp/openapi-scratch/stripe-mock/` (`live-run.txt`).
- [x] Stripe's generated names and types (2026-12-03, 07bf08a): `""` is
  `Empty`, component names keep their first word with every built-in
  profile (`Deleted_customer`, Anthropic's `Bash_tool_20250124`), a union
  of one `$ref` where it is used is that type (a component union of one
  `$ref` is an alias; tagged unions declared as such stay unions), a
  single-string alternative is a constant constructor, docs with balanced
  quotes are doc comments (Cloudflare: 2,415 attributes → 12). Left:
  `"*"`/`"0"` become `M`/`M0`.
- [ ] README: building `ocurl` against libcurl's GnuTLS flavour
  (`libcurl4-gnutls-dev`) cannot verify Stripe's certificate chain (2026
  DigiCert cross-signs); use `libcurl4-openssl-dev` (OpenSSL), as CI does.

- [ ] Stripe profile (it exists since 30f43e0, with `Idempotency-Key`):
  maybe `STRIPE_API_KEY`, `Stripe-Version`, backward pages
  (`ending_before`, the first item's id), and the `people`/`persons` name
  collision in Accounts (`get_people_2`).
- [x] **GitHub** (2026-12-03): the `github` profile (`X-GitHub-Api-Version`,
  `Accept: application/vnd.github+json`, GitHub's retry rules and pacing,
  `int64` integers), `Accept` per call. Live, 7 checks in
  `~/tmp/openapi-scratch/github-live/` (8 requests): a 304 decoded from the
  cache and not counted against the primary limit, stargazers with and
  without `application/vnd.github.star+json` over two `Link` pages,
  `x-poll-interval`, raw contents (`download`), rate-limit headers in the
  log. Stargazer lists are now limited to a repository's admins and
  collaborators (GitHub, 2026): check them on an own repository
  (`GITHUB_LIVE_STARGAZERS=owner/repo`) with a token that may act as its
  admin (a fine-grained token with public read-only access gets a 403,
  correctly not retried).
- [x] **GitHub GraphQL, live** (2026-12-03): `viewer`, 187 dune releases
  over cursor pages, an error with its path.
- [x] A 2xx response with a schema other than the chosen one (9 GitHub
  operations, e.g. `get_contributors_stats` answering 202 `{}` while it
  computes): responses typed per status (6bd528a).

### Dates and times

- [x] `date-time` is `Ptime.t` and `date` is `Ptime.date` (decided
  2026-12-02), in the default profile and Cloudflare's, through the gcloud
  branch's `formats` hook; codecs in openapi-runtime (any offset, 0 to 9
  fractional digits, a missing offset read as UTC; `""` absent; required
  members are options). Cloudflare: 2,308 members and 625 parameters.
  Pages' live timestamps carry `Z` (checked against real captures and the
  Go SDK), whatever the spec's examples say.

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
- [x] **No pacing**: GitHub wants serial requests (at most 100 concurrent
  across REST and GraphQL, 900 points per minute for REST, 2,000 for
  GraphQL, 80 content-creating requests per minute) and at least 1 s
  between mutations. A per-client queue in the runners (they have `sleep`):
  a concurrency cap and a minimum interval between mutations, per API
  (`API`), before the transport's per-host policies exist.
- [x] **Errors lose the headers**: a rate-limit error should carry them
  (`x-ratelimit-*`, `retry-after`, `x-github-request-id`), and successful
  responses should be able to report them (a log event or a hook), since
  GitHub says to pace on `x-ratelimit-remaining`.
- [x] **Redirects are not followed** (backends use `followlocation false`
  and `redirect: "manual"`): GitHub says to follow 301, 302 and 307 for any
  request (a renamed repository answers 301). Follow them, keeping
  credentials on the same host only; the operations that only redirect
  keep returning the raw response.
- [x] **Conditional requests** (af46400, `Cache`): a 304 does not count against GitHub's
  primary limit. An opt-in cache in the client (ETag or Last-Modified per
  URL, `If-None-Match`, the cached body on 304); 304 is an error today.
- [x] `x-poll-interval` (polling notifications or events): the response
  hook (`?on_response`) exposes it.
- [ ] Repeated 4xx and 5xx must not be ignored (GitHub may suspend an app):
  nothing to do in the runtime beyond reporting them, but say so in the
  docs. A private resource without access may be a 404, not a 403.

### GraphQL (GitHub, Cloudflare)

Not OpenAPI: `POST https://api.github.com/graphql` with
`{"query", "variables"}`, answering `{"data", "errors"}`, HTTP 200 even
with errors (including a primary rate limit, with `x-ratelimit-remaining:
0`); a secondary limit may be 200 or 403. Costs are points (a query's
`rateLimit { cost remaining resetAt }`), connections need `first` or
`last` (1 to 100, at most 500,000 nodes), and pages are cursors (`pageInfo
{ hasNextPage endCursor }`, `after:`). Requests over 10 s are cut (502 or
504) and cost extra points.

- [x] A small GraphQL client on the runtime (64ec21d, `Openapi_graphql`): an op from a query, variables
  and a jsont codec for `data` (`'a op`, so every runner and retry policy
  applies); `errors` decoded (a partial result with errors, or an error);
  rate limits recognised in a 200 (`RATE_LIMITED`, `remaining: 0`);
  `fold_connection` for cursor pages.
- [x] Typed queries, milestone 1 of graphql-gen's
  `doc/graphql-select-design.md` (2026-12-03): packages `graphql-select` (selections, printer,
  decoding, errors routed by path, scalars; jsont and ptime only; nothing
  of GitHub's: error codes from `extensions.code` then `type`, a compact
  printer) and `graphql-select-openapi` (the transport, formerly
  `openapi-runtime.graphql`; rate-limit codes `RATE_LIMITED`,
  `RATELIMITED`, `THROTTLED`). Checked live against GitHub (9 requests).
  Both packages moved to graphql-gen on 2026-12-04; the rate-limit
  classification stayed in openapi-gen, as `Retry.graphql_rate_limits`.
- [ ] Pacing of GraphQL queries: the `github` profile spaces every
  `POST` a second apart, as writes, so GraphQL queries go one at a time
  and a second apart. octokit's throttling plugin does the same, but
  GitHub only asks for a second between mutative requests, and a query
  is not one (1 secondary point, 5 for a mutation). To relax it, pacing
  would tell writes from reads by the operation rather than the method,
  and `graphql-select-openapi` would mark queries as reads. See
  graphql-gen's `doc/graphql-select-design.md`, "Retries and pacing are
  the runtime's".
- [ ] Milestone 2, in graphql-gen: the generator from GitHub's schema (`Node` support
  only where the schema has it, `@oneOf` inputs as variants), then the
  executor with a provider policy (milestone 4).
- [ ] Cloudflare's GraphQL Analytics API (`POST /client/v4/graphql`, not
  in the OpenAPI spec) as milestone 2's second target, introspected
  2026-12-03 (the scratch copy of schema.json, 13.8 MB, is gone: introspect
  again): 2,274 types, `viewer` → `accounts`/`zones`/
  `organizations` → 334 datasets (lists with `filter`, `limit`, `orderBy`;
  no connections); filter inputs of up to 946 fields (about 90 dimensions
  × `eq`/`neq`/`gt`/`geq`/`lt`/`leq`/`in`/`notin`/`like`/`ilike`/`has`,
  plus `AND`/`OR`), which want a predicate DSL rather than a `make`;
  lowercase scalars (`uint64`, `Date`, `Time`); `cost` and `budget` fields
  for pacing. Since 2026-12-04, `cloudflare-api.graphql` has the roots,
  an account and `workersInvocationsAdaptive`, a zone and
  `httpRequests1dGroups`, written by hand, which the
  generator is to replace; its rate limits: 300 queries over 5 minutes
  per token (a 429), or `budget` errors with account-based limits.

### Integers on js_of_ocaml and wasm_of_ocaml

- [x] `int64` decodes leniently (number or decimal string), `uint32` is
  `Openapi_runtime.Uint32.t` (a private `int64`), Stripe's `unix-time` is
  `Ptime.t`; integers without a format follow `Profile.integer` (`int` by
  default and for Cloudflare, `int64` for GitHub) or `openapi-gen --int64`.
  `int32` and `int` are limited to 2^30 under wasm_of_ocaml (documented).

### Runtime and runners

- [x] **HTTP transport** (notes: `ocaml_cloud_sdk_http_transport_architecture.md`):
  today every request opens a connection (TLS handshake included), there
  is no HTTP/2 and no per-host concurrency cap (GitHub's secondary limits).
  1. [x] Measure what connection reuse would save (2026-12-03,
     `~/tmp/openapi-scratch/conn-reuse/results.md`): Cloudflare's server
     time (~250 ms a page) dominates; a new connection costs ~195 ms with
     libcurl here (Ubuntu's `libupki_openssl` revocation check: ~150 ms of
     CPU per handshake), ~55 ms with Eio's TLS, ~30 ms with plain OpenSSL.
     A 20-page listing: 41% faster pooled with lwt-curl, 25% with Eio. The
     curl backends already negotiate HTTP/2 but use one easy handle per
     request; cohttp and Eio send `Connection: close`. HTTP/2 only helps a
     cold fan-out. So: pool the curl backends first (reuse easy handles or
     a share handle), then a per-host pool in Eio and cohttp; the full
     transport interface and a pure-OCaml HTTP/2 can wait.
  2. A transport interface below the runners (which keep retries, logs,
     pages): a client handle owning the pool, streaming bodies,
     cancellation, per-host policies.
  3. Port the current backends to it, unchanged in behaviour (fetch stays
     as it is: no curl in JavaScript).
  4. [x] (2026-12-03) The curl backends (Lwt, Async) share one libcurl
     multi handle per process, driven by a worker thread: 1 connection
     instead of 12 for 12 pages, HTTP/2 multiplexing, ~10× less CPU; a
     request that may not be resent (the runtime's idempotence rule) gets
     a fresh connection. Left: Eio and cohttp keep `Connection: close`
     (a per-host keep-alive pool would save 2 RTT + ~17 ms a request);
     TLS handshakes are serialised in the worker (a cold HTTP/1.1 fan-out
     may be slower); Async uses `Async_kernel_scheduler.Private`. Steps 2,
     3 and 5 are shelved: not justified by the measurements.
  5. Maybe later: a pure-OCaml `httpun` + `h2` backend.
- [x] Default API headers no longer override the body's `Content-Type`
  or the `User-Agent`; `NAME_BASE_URL` applies wherever the API's base URL
  is used (2026-12-03, openapi-gen 17fadcd, bae27f9).
- [x] OCaml ≥ 4.14 for the Lwt side (runtime, generator, generated code,
  graphql-select, openapi-lwt and its backends; Async and Eio stay ≥ 5.1),
  with a 4.14 CI job (2026-12-03). `Openapi_runtime.rng` is
  `unit -> Random.State.t`.
- [ ] Credentials the generated `Api` cannot express: HTTP basic, API keys
  in the query or a cookie, requirements made of several schemes (they fall
  back to `NAME_TOKEN`).
- [ ] Retrying 409 by default (as Cloudflare's SDKs): Google uses 409 for
  conflicts (gcloud overrides it). Maybe per API.

- [ ] From the gcloud SDK's port (2026-12-02): `Env_api` cannot customise
  the User-Agent, retry rules or pacing; `Openapi_runtime` mixes what
  generated code needs with what runners share (a front end including it
  gets shadowed `Error`, `auth`; odoc cannot resolve them): split it;
  `Retry.retryable rules status` and `Retry.failure` without `~now`;
  `Emit`'s global refs (`rt`, `canonical`) as parameters; a `.ocamlformat`
  so contributions can be formatted; `exchange`'s doc on idempotence
  (resumable chunks); 403s classified as rate limits are wrong for Google
  (per-API rules). Done: `Emit`'s global refs (an `Emit.env`, c52d97b),
  403s as rate limits only with GitHub's rules (a6cb80b, e185029).
- [x] From the gcloud session (2026-12-03, its notes in
  `~/tmp/gcloud/dev/notes/generator-pass-2.md`): (1) odoc 3.2.1 cannot
  resolve `{!Gcloud_runtime.Error}` in a runtime including
  `Openapi_runtime` (two `Error` exceptions for odoc): the split of
  `Openapi_runtime` (runners' part: `error`, `exception Error`, `Retry`,
  `Log`, `Config`, `API`) fixes it; (2) a profile hook for formats of
  parameters only (gcloud types `uint32` query parameters as `int`,
  members as `Uint32.t`; today by renaming the format); (3) `Cache.key`'s
  doc: MD5 does not resist chosen collisions in a store shared between
  users, and API keys in URLs are in the keys in clear. Google's Logging
  confirms `path_reserved`'s semantics (`a%2Fb` sent as `a%252Fb`, as
  Google's Go client). Done in openapi-gen 8c9140e: `Openapi_runner`
  (`openapi-runtime.runner`), `Profile.param_formats`, the `Cache.key` doc.
- [x] From the gcloud session (2026-12-03, its notes in
  `~/tmp/gcloud/dev/notes/patch-constructors.md`): gcloud generates
  merge-patch constructors (`type patch`, `patch_jsont`, `patch`,
  `patch_of`) for 227 schema modules by editing our output as text. Two
  generator hooks would make it clean: (1) `?extra:(env -> entry ->
  (string * string) option)` on `Emit.emit_entries` / `Shared.emit_units`
  appending signature and structure items to a schema module (recursive
  groups included); (2) an IR type naming another type than a module's
  `t` (e.g. `Named_ty of string * string` with its codec) instead of a
  `Profile.scalar`. Decided instead (the user, 2026-12-03): merge-patch
  constructors in openapi-gen itself, after the runtime split: a profile
  predicate `merge_patch : operation -> bool` (default: the body's content
  type is `application/merge-patch+json`; Cloudflare's 6 Workers edit
  operations), the four items (`type patch = private Jsont.json`,
  `patch_jsont`, `patch`, `patch_of`) in the schemas reachable from such
  bodies through object members, the operation's body as `M.patch`, and
  gcloud's `Patch.value`/`Patch.diff` (RFC 7396) in openapi-runtime;
  ported from gcloud's implementation and tests, with that session.
  Done in openapi-gen 4bf4c75: `Profile.merge_patch` (default
  `Profile.content_type_merge_patch`), `Openapi_runtime.Patch`, gcloud's 25
  test bodies byte-identical (gen/test/patch). Here (9b27b923): the 6
  Workers edit operations take `M.patch` (31 modules gained patch items,
  +0.13%). Also fixed there: a JSON body whose operation does not list
  `application/json` is sent with its declared type (our 6 SCIM
  operations: `application/scim+json`).
- [x] `path_reserved`'s docs (fd38a15): RFC 3986's pchar and `/`, not
  RFC 6570's `{+name}`.
- [x] A second review (2026-12-04, openapi-gen fe578e5..9b151e3). The
  generator: `x-oneof` groups in tagged unions, responses by status (one
  union per operation, `Success_2` for a 2XX next to a 200), `Stdlib.Lazy`,
  3.1 `$ref` siblings, undeclared path parameters (the operation is
  skipped). The runners: `Cache-Control` headers, a 429 without
  `x-ratelimit-remaining`, page-number loops, userinfo redacted in logs,
  `#` in request targets, bounded error bodies in downloads, Eio's
  downloads (early answers, pacing), `Client.with_auth` and `?headers`,
  libcurl's compression, GitHub's secondary limits in a GraphQL 200.
- [x] From gcloud (2026-12-04, openapi-gen 78bc31d): libcurl asks for
  compressed responses only for `run`, `fold_pages` and `all`, since
  `download` and `exchange` must hand over the bytes as sent (Cloud
  Storage's checksums and ranges); malformed base64 is refused; a path
  parameter with a string or integer `default` is optional (Gmail's
  `userId`; here, AI Search's `?namespace` in 23 operations).
- [x] For gcloud (2026-12-04, openapi-gen 1f712be, branch `credentials`):
  a credentials provider, `Client.make ~credentials`, asked for headers
  before each attempt and, after a 401, again with the rejected headers,
  the request then sent again at once; `~credentials:false` for signed
  URLs. gcloud ports its runners onto it to validate the API before it is
  merged; api/ regenerates unchanged.
- [ ] Maybe: a per-profile hook for escaping path parameters. Firestore
  reads `+` as a space and a final `:verb` as a custom method, so gcloud
  escapes document ids itself; other Google APIs need `:` kept, so the
  default stays.

### Release

- [ ] Prepare 0.1.0 (it does not wait for wasm_of_ocaml): version
  constraints between the packages of both repositories, `dune-release`
  metadata, a dry run of opam-repository's checks (lint, lower bounds,
  each package alone). Stop before tagging or submitting. graphql-gen's two
  packages could go with openapi-gen's eight.
- [ ] CI: `actions/checkout@v4` and `actions/setup-node@v4` run on
  Node.js 20, which GitHub deprecates, in all three repositories.

## Coordination with the gcloud branch

The Google Cloud SDK (`~/tmp/gcloud`) builds on openapi-gen: its port is on
branch `gcloud-support` in `~/tmp/openapi-gen-gcloud` (its worktree; the
old `~/tmp/cloudflare-gcloud` worktree and branch too: do not delete,
rebase or move them). Its 8 general features were taken into openapi-gen
main (df9a98b..7ba301f, 2026-12-02); on 2026-12-04 it builds on openapi-gen
53389ad, and is moving to 78bc31d. Tell that
session before changing `Profile.t`, the normalise IR, `Emit.generate`,
`Openapi_runtime.op`/`make`, `Retry`, `API`, `IO`/`RUNNER`.

## This repository

- [ ] **Release 0.1.0**, with openapi-gen and graphql-gen. It no longer
  waits for wasm_of_ocaml: Lwt Workers build with `--effects=disabled`
  and Eio Workers with `--effects=cps`, with the released compilers.
  Once a release accepts `--effects=double-translation`, move the Eio
  Workers to it (faster). `cloudflare-api.graphql` (2026-12-04) uses
  graphql-gen's packages, which are then released with it.
- [ ] R2's `object_key` has `allowReserved` in Cloudflare's spec, but `/` is
  sent as `%2F`: check against R2 before honouring it (it changes `api/`).
- [ ] `Markdown_odoc.code_span`: a code span ending with a backslash gives
  an odoc warning (seen in Google's docs); a fix could change Cloudflare's
  output.
- [x] Publish the API documentation (odoc on GitHub Pages), for both
  repositories: CI publishes it from main.
- [ ] `checks/robust_check`'s Worker variant (fetch in workerd) is not run
  by CI.
- [ ] From gcloud (2026-12-03): `checks/robust` runs over plain HTTP only.
  Add a TLS run (fault server with a self-signed certificate, each runner
  given its CA), which would also cover logs at debug level over TLS. With
  openapi-eio, `tls`'s `tls.tracing` source dumps decrypted records
  (tokens, bodies) at debug level: documented, not filtered by the runner.
  openapi-gen a3214d6 removed cohttp-lwt-unix's logging IO (as ec58257 did
  for Eio); 75cae67: `patch_of` leaves out read-only members (gcloud's
  review).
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
