# Workers runtime bindings: spike (2026-11-27)

> Since 2026-11-28, `cloudflare-gen-workers` (`../src/workers_gen.ml`,
> `../gen-workers.sh`) generates the long-tail bindings (Vectorize,
> Hyperdrive, Workflows, Secrets Store) from `types/runtime.json`. See
> `../../doc/generated-bindings.md`. The open questions below were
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

## Hand-written KV binding (since removed)

A hand-written Brr KV binding (`workers/kv_test/`, in the git history
before the repository was reorganized) was the target a generator would
have to reproduce: reads (text, JSON through a jsont codec, bytes,
streams, multi-key, with metadata), writes with expiration and metadata,
and cursor listing, with options objects as optional labelled arguments.
It passed in local workerd under both js_of_ocaml and wasm_of_ocaml, and
was replaced by `Cloudflare_worker.Kv`. It also showed that JS numbers
above 2^30 break `Jv.to_int` under wasm_of_ocaml
(`../../dev/notes/wasm-integers.md`).

## Open questions

1. **Brr (`Jv` / `Fut`) or `Js_of_ocaml`** (`Js.t`, and the new
   `Promise` / `Fetch` on the `wax` branch) for the generated bindings?
2. **Docs for KV, R2, DO, …:** write them in the overlay, or extract them
   from Cloudflare's documentation repository?
3. **Generator vs hand-written:** with an overlay entry for 43% of the
   methods, including all of KV, a generator pays off mainly for the
   long tail: D1, Vectorize, Hyperdrive, Workflows, the HTMLRewriter
   handlers and the option and result records.
