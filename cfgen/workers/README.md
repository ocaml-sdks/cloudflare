# Workers runtime bindings: spike (2026-11-27)

> Since 2026-11-28, `cfgen-workers` (`../gen/workers_gen.ml`,
> `../gen-workers.sh`) generates the long-tail bindings (Vectorize,
> Hyperdrive, Workflows, Secrets Store) from `types/runtime.json`. See
> "Generated bindings" in `../README.md`. The open questions below were
> settled as follows: the bindings use `Js_of_ocaml`, not Brr; the KV,
> R2, D1 and Durable Object bindings stay hand-written; and the docs come
> from the JSDoc comments where they exist.

Goal: OCaml bindings for the APIs available inside a Worker (KV, R2, D1,
Queues, Durable Objects, …), for js_of_ocaml and wasm_of_ocaml.

## Source of the declarations: the generated `.d.ts`

- `types/runtime.d.ts` was produced by
  `wrangler types --include-env=false` with workerd 1.20261123.1 and
  compatibility date 2026-11-01. wrangler produces it by running workerd
  with the `rtti_api` compatibility flag. A bundled worker
  (`workerd/worker.mjs`) reads `workerd:rtti`, which is Cap'n Proto
  encoded, and prints TypeScript.
- **The RTTI is not more regular where it matters.** Each RTTI structure
  carries `tsOverride` / `tsDefine` fields holding TypeScript source text,
  and the hand-written overloads of KV, R2 and so on come from there. Using
  the RTTI directly would still mean parsing TypeScript, plus decoding Cap'n
  Proto without the schema file. The `.d.ts` also carries the doc comments.
- `extract/extract.mjs` uses the TypeScript compiler API to write
  `types/runtime.json`: 1,220 declarations, as type trees. A declaration is
  marked `web` when TypeScript's own `lib.webworker.d.ts` declares the same
  name.

## Census (`extract/census.py`)

186 methods across 17 Cloudflare-specific binding families:

| | |
|---|---|
| Translate with no per-method curation | 106 (57%) |
| Overloaded | 17 |
| Generic (often only the key type) | 24 |
| Union-typed parameters | 24 |
| Other awkward types | 25 |
| Have any doc comment | 42 (23%) |

By family:
- **KV:** 0 of 5 methods are plain. All are overloaded on literal
  arguments (`"text"`, `"json"`, …), on one key vs many, or generic over
  the key type. For KV the overlay *is* the binding.
- **R2:** 11 of 17.
- **Durable Objects:** 28 of 51.
- **Hyperdrive, Vectorize, Analytics Engine:** nearly all plain.

**Docs:** KV, R2, Durable Objects, Queues, Cache, HTMLRewriter and
`ExecutionContext` have no doc comments at all in the `.d.ts`. Only the
web-standard APIs and some newer products (D1, Vectorize, Hyperdrive,
Workflows) have any. Good odoc output needs another source, such as docs
written in an overlay or taken from Cloudflare's documentation.

## Hand-written KV binding (`kv_test/`)

`kv.mli` / `kv.ml` use Brr (`Jv`, `Fut`). This is the target a generator
would have to reproduce.
- **Reads:** `get_text`, `get_json` (takes a jsont codec), `get_bytes`
  (an `ArrayBuffer`, returned as an OCaml string), `get_stream` (`Jv.t`;
  Brr has no `ReadableStream`), `get_texts` (multi-key; the JS side
  returns a `Map`), and `get_text_with_metadata`.
- **Writes and listing:** `put` (with expiration and metadata), `delete`,
  and `list` (prefix, limit, cursor).
- **Options objects** become optional labelled arguments, and both `null`
  and `undefined` become `None`.

`worker.ml` exercises all of it in local workerd (`wrangler dev`). Every
check passes under **both js_of_ocaml and wasm_of_ocaml**
(`MODE=js|wasm ./build.sh`):
- the stored text is read back, along with its metadata;
- the expiry is visible in `list`;
- JSON decodes through the codec;
- all 256 byte values survive a binary round trip;
- a multi-key `get` that includes a missing key works;
- cursor paging covers 5 keys in 3 pages;
- `delete` works.

The js_of_ocaml Worker uses the same loader shim as the wasm one (`../../spike/shim`).

### Integer boundary

wasm_of_ocaml's `max_int` is 2^30−1 (1,073,741,823), and the current Unix
time (about 1.8e9 s) is above it. js_of_ocaml's `max_int` is 2^31−1. So:
- **Timestamps and sizes stay `float`.** This covers KV `expiration` and R2
  object sizes, which can exceed 1 GiB.
- **`Jv.to_int` misbehaves under wasm_of_ocaml.** Brr implements it as
  `%identity`. Given a JS number above `max_int`, it returns an invalid
  value instead of raising or truncating. The program then traps later
  (`RuntimeError: illegal cast`, in `caml_format_int`). The repro is
  `kv_test/int_check.ml`:
  `node _build/default/workers/kv_test/int_check.bc.wasm.js`.

## Open questions

1. **Brr (`Jv` / `Fut`) or `Js_of_ocaml`** (`Js.t`, and the new
   `Promise` / `Fetch` on the `wax` branch) for the generated bindings?
2. **Docs for KV, R2, DO, …:** write them in the overlay, or extract them
   from Cloudflare's documentation repository?
3. **Generator vs hand-written:** with an overlay entry for 43% of the
   methods, including all of KV, a generator pays off mainly for the
   long tail: D1, Vectorize, Hyperdrive, Workflows, the HTMLRewriter
   handlers and the option and result records.
