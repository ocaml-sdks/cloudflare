# Splitting the generator from the Cloudflare bindings (plan, 2026-12-01)

Goal: an OpenAPI-to-OCaml generator, and the runtime it targets, usable
for other APIs; the Cloudflare bindings become one user of it. Agreed to
happen after the 0.1.0 release. Nothing has moved yet.

## What is Cloudflare-specific today

Most of the generator is already general OpenAPI work. The
Cloudflare-specific parts are few and in known places.

### Generator (`gen/src`, 4,099 lines)

| File | Lines | Cloudflare-specific parts |
|---|---|---|
| `normalise.ml` | 1,196 | `response_of`: the envelope (`success`/`errors`/`messages`, `result`, `result_info` for pages). Extensions: `x-fern-sdk-group-name`/`-method-name` (grouping, names), `x-api-token-group` and `x-cfPlanAvailability` (docs), `x-cloudflare-gen-part-name` (ours). The `_account`/`_zone` suffixes for duplicate names. DELETE with an empty-object result returning `unit` (checked on Cloudflare). |
| `emit.ml` | 786 | The runtime module name (`rt = "Cloudflare_runtime"`). Envelope codecs in operations (`result_jsont`, `page_jsont`, `unit_result_jsont`, `cursor_param`). Doc lines: token permissions, plans, the file header. |
| `main.ml` | 323 | The layout: areas from group names, `Cloudflare_api_<area>` libraries, `groups.json`, and the grouping of the 273 operations without a group (account/zone copies of `{account_or_zone}` operations). |
| `markdown_odoc.ml` | 266 | None (Markdown to odoc). |
| `overrides.ml` | 60 | None (JSON Merge Patches at JSON pointers). |
| `ts_schema.ml`, `workers_emit.ml`, `workers_gen.ml` | 1,268 | Workers bindings from the runtime's TypeScript declarations: stay with the Cloudflare project. |

General parts of `normalise.ml` and `emit.ml`, the bulk of them:
- `allOf` flattening;
- tagged unions (tag inference, hoisting) and untagged unions (ranking, naming);
- enums with `Other`;
- type inference for untyped schemas;
- recursion (`Self`, strongly connected components as `module rec`);
- `make`, role aliases, `option option` for types sent in requests;
- multipart and urlencoded bodies;
- parameters and their order, pagination parameters;
- lenient decoding;
- docs.

### Runtime (`runtime/cloudflare_runtime.ml`, 793 lines, and the runners)

Generated code uses, from `Cloudflare_runtime` (counts over `api/`):
- **General:**
  - `lenient` (13,423 uses), `path_segment`, `make`, `Json`, `Json_body`, `Query.*`;
  - `Untagged.*`, `Tagged.*`, `nullable`, `String_map`, `Multipart.*`;
  - `Empty`, `Text`, `Raw_body`.
- **Cloudflare's envelope:** `result_jsont` (2,640), `page_jsont` (388), `unit_result_jsont` (242), `cursor_param`.

The rest of the runtime is either general or Cloudflare's:
- **General:**
  - the `op` record and `make`, `to_http`/`of_http`;
  - retries (with `Retry-After` and `retry-after-ms`), timeouts, logging;
  - the `IO` and `RUNNER` signatures, streaming;
  - the HTTP transports of the runners (curl, cohttp, fetch, Eio, Async).
- **Cloudflare's:**
  - `base_url`;
  - `auth` (API token, global key, service key headers);
  - the `error` type's `Api` case and `failure_jsont` (the envelope's `errors`);
  - pagination shapes (`page_info`, `next_page`);
  - `CLOUDFLARE_*` environment variables (`Auth.from_env`, `Config`);
  - the User-Agent.

## Proposed structure

1. **A generator library with an API profile.** A record or module given
   to `normalise`/`emit` says how to:
   - **unwrap a response:** recognise an envelope, the paths of the result
     and of the page information, and which runtime codecs to emit;
   - **group operations and name them:** from extensions (`x-fern-*`),
     tags, or paths, with a fallback like `groups.json`;
   - **add documentation** from extensions (token permissions, plans);
   - **name things:** the runtime module, the library and module layout,
     and the file header.

   The Cloudflare profile is what the code does now. A default profile
   for plain OpenAPI would have no envelope, group by tag (or one module),
   and use `operationId` for names.
2. **A general runtime core** (`Openapi_runtime`, say). It holds:
   - the op record, query and path encoding, multipart;
   - the union and leniency codecs;
   - retries, logging, `IO` and `RUNNER`, and the transports.

   `Cloudflare_runtime` includes it and adds:
   - the envelope codecs, pagination shapes and errors;
   - authentication, the environment variables and the base URL.

   Generated code keeps calling `Cloudflare_runtime`, so nothing changes
   for users.
3. **The runners** (Lwt with curl, cohttp or fetch; Eio; Async) are HTTP
   transports: they move to the general side. The Cloudflare `Client`s,
   with credentials and settings, configure them.

## Steps

Each step keeps `api/` byte-for-byte identical; CI's regeneration check
enforces it.

1. **Profile inside this repository:** move the Cloudflare-specific parts
   of `normalise`, `emit` and `main` behind the profile interface. The
   output is unchanged. Done (2026-12-01): `gen/src/profile.ml`,
   `Profile.cloudflare` and `Profile.default`. `api/`, `worker/generated/`
   and the typed environments regenerate identically. Left for step 2: the
   driver's library layout (`Cloudflare_api_<area>` libraries,
   `groups.json`), which a second API will need to vary.
2. **Try a second spec** (Anthropic's, see below) with a default profile:
   no envelope, grouping from paths and `operationId`s. Write
   `gen/test`-style tests for what it finds.
   Done so far (2026-12-01):
   - OpenAPI 3.1 rewriting (`gen/src/openapi31.ml`);
   - fixed query parameters from paths (`?beta=true`);
   - grouping from paths;
   - the driver's `--plain` and `--plain-group` modes.

   All 409 operations of Anthropic's spec generate (22 groups) and
   compile. `gen/test/anthropic` builds a Messages request with `make` and
   decodes a response with every kind of content block.

   Then:
   - names from `operationId`s, close to the SDKs' (`create`,
     `batches_list`, `count_tokens`, `files.upload`, `beta_agents.list`);
   - paginated lists without envelope (all 113 of Anthropic's: 98 with
     page tokens, 15 with ids; `Cloudflare_runtime.list_page_jsont`);
   - client headers left out of operations (`Profile.anthropic`:
     `anthropic-version`);
   - one-line decoding errors for responses.

   Left for step 3, with the runtime split (an Anthropic client):
   - authentication (`x-api-key`);
   - sending the client headers;
   - streaming (Server-Sent Events, not in the spec);
   - a live call.
3. **Split the runtime** into the general core and `Cloudflare_runtime`
   (which includes it). Generated code and users are unchanged.
   Done (2026-12-01):
   - `Openapi_runtime` (`runtime/core/`, library
     `cloudflare-api.openapi-runtime`): operations, codecs, pages, `Sse`;
   - `Cloudflare_runtime` includes it;
   - the runners are unchanged; they stay here, which answers the open
     question in its smallest form;
   - other APIs use them with `Headers` credentials, and their errors
     decode as `Status`;
   - the stream events are generated through `extra_schemas`, and Workers
     AI's stream parser is now `Openapi_runtime.Sse`.

   Two user-visible changes:
   - `next_page`'s error message names `Openapi_runtime.next_page`;
   - `auth` has a new case, so matches listing every case need it.

   `checks/anthropic_check` lists models live. Checked on 2026-12-01:
   - 14 models, decoded, in 7 pages of 2 (`after_id`);
   - a missing model gives
     `HTTP 404, not_found_error: model: no-such-model` (`Status`);
   - a streamed message (`checks/anthropic_check/stream.ml`, Claude Haiku
     5.5, 14 output tokens) went through the runner's `download`, `Sse` and
     the generated stream events: every event decoded, and `ping` fell into
     `Other`.
4. **Move the generator, the general runtime and the runners** to their
   own repository and opam packages, before 0.1.0 (decided 2026-12-01).
   This project then depends on them. Done in `openapi/` first (a dune
   project of its own, which builds and tests with `--root openapi`):
   - `openapi-runtime`: `Openapi_runtime` gains what the runners share
     (errors, credentials `Token`/`Headers`, `to_http`/`of_http`, retries,
     logs, settings, `IO`/`RUNNER`), and `API`: what a runner needs to know
     of an API (default base URL, `User-Agent`, logger, settings from the
     environment); `Env_api` makes one from `NAME_TOKEN`, `NAME_BASE_URL`
     and `NAME_LOG`;
   - the runners (`openapi-lwt` with its curl, cohttp and js backends,
     `openapi-eio`, `openapi-async`) are functors over an API, `Make`, and
     include the instance for `Default_api`; `Cloudflare_lwt` and the
     others are `Make (Cloudflare_runtime.Api)`, with the same
     interfaces;
   - `openapi-gen`: the generator as a library (the profile is a required
     argument; `Overrides.apply ~file`) and the `openapi-gen` command;
     `cloudflare-gen` keeps Cloudflare's profile, library layout and the
     Workers bindings, on that library;
   - the tests of plain specifications, the runtime's tests and the live
     Anthropic checks move with them.

   `api/` and `worker/generated` regenerate unchanged; checked live:
   Cloudflare (curl, cohttp, Eio), GitHub and Anthropic with `openapi-*`
   alone, and the example Workers (wasm and js) answer as in CI.
   User-visible: `Key` and `Service_key` are now functions
   (`Cloudflare_runtime.key`, `service_key`), and the
   `cloudflare-api-lwt-{curl,cohttp,js}` packages are
   `openapi-lwt-{curl,cohttp,js}`. Left: the robustness checks
   (`checks/robust_check`) still run the runners through Cloudflare's
   instances, with Cloudflare's services.

   Then extracted with its history (`git filter-repo`: the files' earlier
   paths up to the split, `openapi/` after it; 49 commits, nothing else in
   them) to the openapi-gen repository, and removed from here: CI pins
   openapi-gen from GitHub; for development, a checkout of it in
   `openapi-gen/` (ignored by git) is built with the rest.

## Third API: GitHub (2026-12-01)

GitHub's specification (github/rest-api-description, OpenAPI 3.1,
`descriptions-next/api.github.com/api.github.com.2026-03-10.json`, MIT; not
committed, 14 MB) generates with the default profile:
- 1,287 of 1,288 operations, in 46 groups (tags); the one skipped is a GET
  declaring a request body without a schema;
- it compiles from a separate project, against the installed library
  names;
- names match Octokit's (`repos.list_for_org`, `pulls.list`);
- 139 lists use `Link` pagination (126 by page number, 13 by cursor).
  Listing `ocaml/ocaml`'s issues anonymously, two per page, followed
  `page=2` and `page=3` live;
- 53 more are lists inside an object (`{total_count, workflow_runs:
  [...]}`): an object with a single array member, from an operation
  taking the `Link` cursor. Their pages carry `total_count`. Listing
  `ocaml/dune`'s workflows, three per page, followed two pages live (total
  24). Of the other 16 objects declaring a `Link` header, 14 are single
  objects (no paging parameter) and 2 are `anyOf`s of lists (stargazers,
  with or without dates), left as plain responses.

The review of steps 1–3 (2026-12-01) found the following, all fixed with
tests (`gen/test/spec31.json`, `test/test_client.ml`):
- name collisions told apart by position;
- `null` lost in list items and map values;
- backward paging;
- integer cursors;
- the 3.1 rewriting touching data and missing some null forms;
- the driver's library names;
- event-stream edge cases;
- more error body forms;
- duplicated credential headers.

## Open questions

- Names: decided (2026-12-01), `openapi-gen` (free in opam-repository;
  `openapi` is another package). The runtime and backends would follow:
  e.g. `openapi-gen-runtime`, or libraries of the package.
- Second API: decided (2026-12-01), Anthropic's. Its spec is not published
  on its own, but the official SDKs ship it for their mock-server tests
  (`scripts/mock-spec.json.gz` in anthropic-sdk-python, -typescript and
  -go), kept current (last updated 2026-11-30). OpenAPI 3.1.0, 409
  operations (251 of them the organization admin API), 2,462 schemas,
  documented. What it adds to Cloudflare's:
  - 3.1 nullability, `anyOf: [X, {type: "null"}]` (3,037 times): the
    generator only knows 3.0's `nullable: true`;
  - explicit `discriminator`s with mappings (160 schemas), where the
    generator infers tags today;
  - no tags and no `x-fern-*`: grouping and names from paths and
    `operationId`s, as a default profile must do;
  - header parameters that belong to client settings (`anthropic-version`,
    `anthropic-beta`, `anthropic-workspace-id`);
  - `after_id`/`before_id`/`limit` and `page` pagination;
  - JSONL, zip and raw byte responses.
  Not in the spec: streaming (Server-Sent Events, to write by hand, as the
  SDKs do) and authentication (no security schemes; the profile supplies
  the `x-api-key` header). GitHub's REST API (official OpenAPI 3.0/3.1,
  `Link`-header pagination) would come next.
- Whether the runners move in step 4 or stay here until a second API needs
  them. They are the biggest part to move: Lwt with three backends, Eio,
  Async, and the streaming and early-answer work.
