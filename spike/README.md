# wasm_of_ocaml on Cloudflare Workers — spike

A Cloudflare Worker whose request handler is OCaml compiled with
wasm_of_ocaml. Tested locally with wrangler 4.168.0 / workerd 1.20261123
(`wrangler dev`, `compatibility_date = "2026-11-01"`) and deployed to
Cloudflare (2026-11-27) as `ocaml-wasm-spike.<subdomain>.workers.dev`. All
results below were the same locally and on the edge, except the
init-failure row, which was only tested locally.

```sh
npm install          # wrangler
./build.sh           # EFFECTS=double-translation|cps|jspi (default double-translation), PROFILE=release|dev
npx wrangler dev     # or: npx wrangler deploy
curl localhost:8787/ ; curl localhost:8787/effect ; curl 'localhost:8787/kv?v=x'
```

All four `EFFECTS` × `PROFILE` combinations were built and exercised under
`wrangler dev`.

Requires the `wax` branch of js_of_ocaml (uses the new `Js_of_ocaml.Promise`
and `Js_of_ocaml.Fetch` modules).

## Layout

- `src/worker.ml` — the worker: hand-written bindings for `env`, KV and URL
  (the part a generator would produce), plus test routes:
  `/`, `/effect`, `/kv?v=…`, `/raise`, `/compile`.
- `shim/prelude.js` — makes the wasm_of_ocaml loader work inside workerd.
- `shim/postlude.js` — undoes the prelude's `process` hiding.
- `shim/index.js` — ES-module entry point (`export default { fetch }`).
- `build.sh` — dune build, then assembles `dist/` and generates
  `dist/modules.js`, which imports every `.wasm` asset as a
  pre-compiled `WebAssembly.Module` (wrangler's default rule for `.wasm`).

## Results

| Check | Result |
|---|---|
| Loader + init at global scope | works (with the shim below) |
| `env` vars, KV binding, `Promise`-returning handler | works |
| OCaml exception in handler → 500 response | works |
| OCaml exception during init | 500 "initialisation did not complete" (shim fail-fast; was a hang) |
| Separate compilation (`PROFILE=dev`, 9 `.wasm` files) | works, with cps and jspi |
| Bundle size (hello + KV, release) | jspi: 92 KiB / 30 KiB gzipped; cps: 98 KiB / 33 KiB gzipped |
| Startup time reported by `wrangler deploy` | 13 ms (jspi), 19 ms (cps) |
| `--effects=jspi`: effect at init | works (`WebAssembly.Suspending`/`promising` exist in workerd) |
| `--effects=jspi`: effect inside the fetch handler | fails: `SuspendError: trying to suspend without WebAssembly.promising` (documented limitation for JS callbacks) |
| `--effects=cps`: effect inside the fetch handler | works |
| `--effects=double-translation`: effect inside the fetch handler | works (local workerd; `.wasm` 74 KB vs 61 KB cps, 54 KB jspi) |
| `--effects=native` | workerd refuses to compile: `core stack switching not enabled (--wasm-wasmfx)` |
| `new WebAssembly.Module(bytes)` at global scope | allowed (local and edge) |
| `new WebAssembly.Module(bytes)` inside a handler | refused: `Wasm code generation disallowed by embedder` |

**Recommendation for now:** use `--effects=double-translation` for Workers
(the default here). Effect handlers work inside request handlers (checked in
local workerd only, not on the edge), and OCaml code runs at about the speed
of the `jspi` mode: in the JSON decoding benchmark (`../cfgen/bench`, timed
under Node), jspi and double-translation are within noise of each other,
while `cps` is 1.5-2x slower for OCaml-side parsing. `cps` was the mode
tested on the edge.

## Problems found and how the shim works around them

1. **The loader thinks workerd is Node.** workerd defines `process` with
   `process.versions.node = "22.23.4"` (observed with
   `compatibility_date = "2026-11-01"` and no `nodejs_compat` flag), so the
   loader takes its Node path (`require("node:fs")`, read the `.wasm` from
   disk) and initialisation silently never finishes. The prelude deletes
   `globalThis.process` while the loader's synchronous part runs and the
   postlude restores it.
2. **The `.wasm` can't be fetched.** The loader `fetch`es
   `worker.bc.wasm.assets/<hash>.wasm` relative to the script, but a Worker
   has no script URL and the files aren't served anywhere. The prelude
   temporarily wraps `fetch` and `WebAssembly.instantiateStreaming`: `fetch`
   of a known `*.wasm` returns a marker, and `instantiateStreaming` of that
   marker instantiates the module pre-compiled by Cloudflare. Both are
   restored once OCaml registers its handler.
3. **Compile options are lost.** The loader passes
   `{builtins: ["js-string", ...], importedStringConstants: "str"}` at
   compile time; with modules pre-compiled by workerd these don't apply, so
   the JS fallbacks the loader also provides are used instead. It works; the
   performance cost has not been measured.
4. **No handle on the init promise.** The loader's promise isn't exposed, so
   the OCaml program calls `globalThis.__ocaml_register({fetch})` at the end
   of initialisation, and `index.js` awaits that before serving requests.
5. **Init failures hang requests.** If the OCaml program raises during
   init, the runtime prints `Fatal error: …` and the loader returns normally
   (`exit` is a no-op outside Node), so the handler is never registered and
   every request hangs until workerd cancels it. Since init can't do I/O,
   `index.js` gives it a 1 s grace period and then fails the request.

## Possible upstream changes in wasm_of_ocaml

- An option or loader argument to supply the Wasm code directly instead of
  fetching/reading files, removing the fetch/instantiateStreaming
  interception. Either pre-compiled `WebAssembly.Module`s, or raw bytes
  (e.g. imported as `Data`) compiled at global scope, which is allowed
  locally and on the edge and would keep the js-string builtins options.
- Environment detection that doesn't treat workerd as Node (or an explicit
  override), removing the `process` hack.
- An ES-module output (or exported init promise) so the entry point can
  `await` initialisation, see init failures, and read exports, removing
  `__ocaml_register` and the grace-period timer.
- A callback wrapper that enters OCaml through a `WebAssembly.promising`
  export (as the main program and `caml_start_fiber` already do). That would
  let request handlers use effect handlers under JSPI — and, with a
  suspending import, write direct-style `await` — instead of requiring
  `--effects=cps`.

## Not tested yet

- The init-failure fail-fast path on the edge (tested locally only).

- Larger programs (size limits: 3 MB free / 10 MB paid, compressed).
- Durable Objects (class exports), queues/scheduled handlers, streaming
  bodies.
