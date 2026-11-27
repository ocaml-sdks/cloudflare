# cfgen — Cloudflare API bindings generator (prototype)

Generates OCaml bindings for the Cloudflare REST API from Cloudflare's
OpenAPI spec (`spec/openapi.json`, from `cloudflare/api-schemas`, see
`spec/VERSION`). The prototype covers one operation group: `dns.records`.

```sh
dune build                 # regenerates generated/dns_records/ if the spec or generator changed
dune test                  # decode / encode / request-building tests
dune build @doc            # odoc: _build/default/_doc/_html/cfgen/Cloudflare_dns_records/Dns_records/index.html
test/worker/build.sh       # the same bindings in a Worker (wasm_of_ocaml), incl. live calls via fetch
_build/default/tools/cf_dns.exe vouillon.org 2   # live: list a zone's DNS records (curl transport)
bench/bench.sh             # jsont vs yojson decode benchmark; results in bench/RESULTS.md
wholespec/run.sh           # generate every group of the spec into wholespec/out/ and type-check it
dune build --root wholespec @out/doc-private   # odoc for the whole spec
```

## Layout

- `gen/markdown_odoc.ml`: CommonMark (via cmarkit) → odoc markup.
- `gen/normalise.ml`: OpenAPI → IR (named records, enums, tagged unions,
  operations).
- `gen/emit.ml`: IR → `.mli` (types and docs) and `.ml` (types, jsont codecs,
  operations).
- `runtime/`: `Cloudflare_runtime`. Operations return an `'a op` (method,
  path, query, body with its codec, response codec) and perform no I/O.
  `to_http` / `of_http` map an op to an HTTP request and decode the HTTP
  response (including Cloudflare's error bodies) — a transport only moves
  bytes. Also: auth (API token or legacy key), pagination (`'a page`,
  `next_page`, cursor or page number).
- `runtime/lwt/`: **`Cloudflare_lwt`, the Lwt API, the same natively and in
  Workers** (`run`, `fold_pages`, `all`). Failures are Lwt failures with
  `Cloudflare_lwt.Error of Cloudflare_runtime.error`. It is a dune virtual
  library; executables link one implementation:
  - `cfgen.lwt.unix`: libcurl through ezcurl, run in Lwt's thread pool.
  - `cfgen.lwt.cohttp`: cohttp-lwt-unix. With OpenSSL 4 this needs
    ssl ≥ 0.8.1. ssl 0.8.0 asks for SSLv3 as the minimum protocol of
    `SSLv23` contexts, which OpenSSL 4 rejects, so conduit-lwt-unix 8.0.0
    fails at startup with
    `Invalid_argument "Failed to set protocol version"`. Upstream:
    savonet/ocaml-ssl#188, fixed by #189; mirage/ocaml-conduit#439 is still
    open.
  - `cfgen.lwt.js`: `Js_of_ocaml.Fetch`, with promises turned into Lwt
    threads by `Js_of_ocaml_lwt.Promise.to_lwt`. Bodies travel as
    `Uint8Array` / `arrayBuffer()`; going through JS strings would decode
    them as UTF-8 and corrupt binary data.

  `examples/lwt_demo/demo.ml` is shared by a native program and a Worker,
  and gives the same output in both (checked live).
- `worker/`: **writing Workers in OCaml.**
  - `Cloudflare_worker` (cfgen.worker): `run ~fetch ~scheduled`, `Request`
    and `Response` helpers (bytes, text, JSON with jsont), `wait_until`, and
    `var`. An exception escaping a handler is logged and answered with a
    500.
  - `worker-bundle`: turns js_of_ocaml or wasm_of_ocaml output into a
    Worker directory. That means the entry point and the wasm_of_ocaml
    loader shim (`worker/shim/`), plus, for wasm, the `.wasm` files
    imported as pre-compiled modules. It is used from dune rules with
    directory targets (`dist/` for wasm, `dist-js/` for js), and
    `wrangler.toml` points `main` at `_build/default/.../dist/index.js`.
  - `worker/gen-env.sh CONFIG DIR`: writes `env.ml`/`env.mli`, typed
    accessors for the Worker's bindings, from `wrangler types`, the
    declaration extractor and `cfgen-env`. KV namespaces, R2 buckets and
    D1 databases get their OCaml bindings, variables become `string`, and anything else
    stays `Js.Unsafe.any`.
  - Checked in local workerd, js and wasm (`examples/kv_check`): the
    routes, a JSON response, an exception answered with a 500, `waitUntil`,
    and a cron trigger.
  - **Checked on Cloudflare's edge** (2026-11-27), with `kv_check` deployed
    as wasm (117 KiB gzipped, 21 ms startup) and then as js (75 KiB, 14 ms
    startup) against the real namespace. The routes, `waitUntil`, and the
    KV scenario through the binding and through REST all behave as locally.
    One edge-only difference: right after deleting, the binding's `list`
    still shows the keys (list results are cached; eventual consistency),
    while `get` sees the deletion.
    A cron trigger (`* * * * *`) runs the OCaml `scheduled` handler
    (`wrangler tail` shows `outcome: ok`). Its KV write took a few minutes
    to become visible from another location.
  - **Streaming bodies:** `Cloudflare_stream` (cfgen.stream) wraps JS
    `ReadableStream`s with Lwt: `iter`, `fold`, `to_string`, and
    `of_chunks` for streams produced by OCaml. Also
    `Request.body_stream`, `Response.stream`, and
    `R2_binding.get_stream` / `put_stream ?length` (R2 needs a length;
    OCaml-produced streams go through `FixedLengthStream`).
    `examples/stream_check` checks the following locally (25 MB, js and
    wasm) and on the edge with real R2 (10 MB):
    - a request body streamed into R2 and the object streamed back,
      byte-identical;
    - the object read chunk by chunk in OCaml (Adler-32 matches);
    - an OCaml-generated stream stored into R2 and served as a response.
- `services/kv/`: **Workers KV with one interface, `Cloudflare_kv.S`**
  (`get`, `get_with_metadata`, `put`, `delete`, `list`), and two
  implementations:
  - `Kv_binding` (cfgen.kv.binding): through a KV binding, in a Worker;
  - `Kv_rest` (cfgen.kv.rest): through the generated REST bindings
    (`generated/kv/`), anywhere.

  `Cloudflare_kv.Make` adds `get_json`, `put_json` and `fold_keys` to
  either. Values are byte strings and metadata is `Jsont.json`.
  - **List limit:** must be between 10 and 1000 in both implementations,
    because the REST API rejects smaller limits.
  - **Writes are eventually consistent through the REST API:** a read just
    after a delete can still see the old value for a minute or two.

  `examples/kv_check/check.ml` is one scenario written against
  `Cloudflare_kv.S`. It passes through the binding (local workerd, js and
  wasm), through REST natively, and through REST inside a Worker (js and
  wasm), with only the read-after-delete difference.
- `services/r2/`: **R2 with one interface, `Cloudflare_r2.S`** (`head`,
  `get`, `put ?content_type`, `delete`, `list ?prefix ?delimiter ?limit
  ?cursor`), with `R2_binding` and `R2_rest`. The signature is the
  intersection of the two:
  - custom metadata can only be written through the binding
    (`R2_binding.put_with_metadata`);
  - the REST API has no HEAD, so `R2_rest.head` lists with the key as
    prefix;
  - `get` reads the content type and ETag from the response headers;
  - sizes are `float`. An override makes `r2_r2_object.size` a number,
    since sizes above 1 GiB don't fit a wasm_of_ocaml `int`.

  `examples/r2_check/check.ml` passes through the binding in local
  workerd and through the REST API live (bucket `cfgen-r2-check`), natively
  and inside a Worker, each under js and wasm.
  - The live REST run found a spec mismatch: deleting an object that does
    not exist returns `"result": null`. An override makes the result
    nullable, so `R2_objects.delete` returns an option.
  - It also found a runtime bug, now fixed: an explicit `Content-Type`
    parameter was sent next to the raw body's default `Content-Type`, and
    R2 stored the two joined.
- `services/d1/`: **D1 with one interface, `Cloudflare_d1.S`**: `all` and
  `first` decode rows with a jsont codec, plus `run` and `batch` (one
  transaction). Parameters are `Null | Int | Float | Text | Bool`; result
  metadata (`changes`, `last_row_id`, …) is `float`. It is implemented by
  `D1_binding` and `D1_rest` (the `/query` endpoint).
  - The spec types REST parameters as strings only, but the API accepts
    typed JSON values (numbers, `null`).
  - REST batches are transactional, like the binding's.
  - `examples/d1_check` passes through the binding locally and through
    REST live (database `cfgen-d1-check`), natively and inside a Worker,
    each under js and wasm. It covers every parameter type including
    UTF-8 and `NULL`, the rollback of a failing batch, and SQL errors as
    `Cloudflare_lwt.Error`.
- `runtime/curl/`: `Cloudflare_curl`, native transport over libcurl
  (ezcurl), blocking, no concurrency library: `run`, `fold_pages`, `all`.
- `runtime/brr/`: `Cloudflare_brr`, transport over JavaScript `fetch`
  (Brr futures), for Workers and browsers: `run`, `all`.
- `generated/dns_records/`, `generated/zones/`: the output, promoted into the source tree and
  formatted with ocamlformat.
- `test/`: fixture-based tests; `test/worker/` runs the codecs in workerd.

## What the generator does

- **Docs.** Descriptions are Markdown. They are converted to odoc: code
  spans, links, emphasis, lists, code blocks. Raw HTML is kept as literal
  text: in this spec it is almost always a placeholder like `<zone_id>`.
  Every one of the spec's 49,865 descriptions and summaries converts
  without an odoc warning (`doccheck/`). A doc that would break the OCaml
  lexer (`(*`, `"`, `{|`) is emitted as `[@@ocaml.doc]` rather than a comment.
- **Operation docs.** Summary, description, the request line, the
  accepted API token permissions (`x-api-token-group`), plan availability,
  and `@param` for each parameter.
- **Field docs.** The description plus the spec's example value.
- **`allOf`** is flattened. When the same object property is defined in
  several branches, the definitions are merged recursively.
- **`oneOf`/`anyOf`** are flattened. A tag is inferred from a property
  that is a one-value enum in every case (`type: "A"`). Properties shared
  by all cases are hoisted. The result is
  `type t = { name; ttl; ...; type_ : case }` with
  `case = A of A_record.t | MX of Mx_record.t | ... | Other of Jsont.json`.
- **Scalar unions** (TTL: a number in a range, or the value `1`) collapse
  to the scalar type.
- **Header parameters** become optional labelled arguments, sent as
  request headers (except `Content-Length`). Transports return the
  response headers. Replacing an op's `response` with `Cloudflare_runtime.Raw` gives the
  whole response (status, headers, bytes).
- **Overrides.** `overrides.json` patches the spec before generation (JSON
  pointer → members to merge). The first entry makes `dns-records_comment`
  nullable: the live API returns `"comment": null` for records without a
  comment, which the spec forbids.
- **Lenient response decoding, as the official Go SDK does it.** A
  required, non-nullable member of a scalar or list type decodes `null`
  or absence to its zero value (`""`, `0`, `0.`, `false`, `[]`). Members of
  record, union or enum types stay strict. Encoding is unchanged. The other
  official SDKs don't validate responses at all (Python, TypeScript).
- **Decoding is lenient where the spec allows it.**
  - Optional members accept both absent and `null`.
  - Enums have an `Other of string` fallback.
  - An unknown union tag decodes to `Other`.
  - Unknown members are skipped.

## Checked against the live API (2026-11-27)

The responses of `list` (offset, cursor, with shadow metadata), `get`,
`scan_list` and `export` for a real zone all decode (`tools/decode_live`).
Before the `comment` override, `comment: null` was the only mismatch.
`ttl` and `priority` were integers, but they stay `float` as in all the
official SDKs.

## Whole spec (`wholespec/run.sh`)

- All 1,218 groups generate (in 8 s) and type-check: 10,598 types and
  3,639 operations (387 return pages, 2,910 a value — of which 132 untyped
  JSON —, 272 unit, 70 raw text).
- 39 operations are skipped: multipart, octet-stream or NDJSON request
  bodies. 273 operations have no `x-fern-sdk-group-name` and are not
  generated yet.
- odoc: 16,178 pages, no warnings.
- 639 types are opaque (`Jsont.json`): free-form objects with no declared
  properties, and unions with no inferable tag (mostly unions of objects,
  plus scalar mixes such as `bool | number | string`).

  Decoding these would need try-each decoding, like the Go SDK's
  "exactness" ranking.

## Response envelopes

Successful responses are `{success, errors, messages, result, result_info?}`.
Operations return the `result` only (like the official SDKs): a value, or
a `'a Cloudflare_runtime.page` when the envelope has `result_info` (387
paginated operations across the spec), or `unit`. `messages` of successful
responses are dropped. Errors (non-2xx) decode to
`Cloudflare_runtime.Api {status; errors; messages}`.

## Live end-to-end checks (2026-11-27, read-only token, zone vouillon.org)

- Lwt (`examples/lwt_demo`): the same `demo.ml` looks up the zone, lists
  its records 2 per page and decodes a 404. The output is identical
  natively, in a wasm_of_ocaml Worker (332 KiB) and in a js_of_ocaml Worker
  (196 KiB). Natively, expired, wrong-host and self-signed certificates are
  rejected (badssl.com).

- Native (`tools/cf_dns`, curl transport): zone lookup by name, all 5 DNS
  records with offset pagination (3 pages of 2) and with cursor
  pagination, and a 404 decoded as `Api` error 81044.
- Worker (`test/worker`, wasm_of_ocaml, `--effects=double-translation`,
  local `wrangler dev`): the same listing through `fetch`
  (`Cloudflare_brr.all`); a bad token gives `Api` error 9106.

## Not done yet

- **`import`** (multipart/form-data) is skipped and listed in the module
  doc.
- **Union tags:** an unknown tag's value is not kept in `Other` (a jsont
  case-object limitation), so encoding an `Other` value writes `"type":""`.
- **Untagged unions** become `Jsont.json` (see "Whole spec"); none in
  `dns.records`.
- **Recursive schemas** become `Jsont.json`. None appear in this group.
- **Transports:** no Lwt/Eio transports (the curl one is blocking); no
  retries or rate-limit handling; request bodies other than JSON
  (multipart uploads) are not supported.
- **Other groups:** they are generated only as a check (`wholespec/`).
  Turning group names into module paths (`dns.records` → `Dns.Records`)
  and splitting the output into libraries is not done yet.
- **Cross-references:** code spans that name a field or type are not yet
  turned into odoc references, as ocaml-smithy does.
