// Runs before the wasm_of_ocaml loader (ocaml.js).
//
// The loader fetch()es its .wasm files relative to the script and compiles
// them with WebAssembly.instantiateStreaming. A Worker has no script URL to
// fetch them from, so instead the .wasm files are imported as
// pre-compiled WebAssembly.Module objects (see modules.js) and we intercept
// those two calls to hand them over. Both overrides delegate to the original
// functions for anything else and are removed once OCaml has initialised.
import modules from "./modules.js";

// workerd exposes a Node-like `process` (process.versions.node is set even
// without nodejs_compat), which makes the loader take its Node.js code path
// (require("node:fs"), reading the .wasm files from disk). Hide it while the
// loader starts; postlude.js puts it back right after.
const processDescriptor = Object.getOwnPropertyDescriptor(globalThis, "process");
if (processDescriptor?.configurable) delete globalThis.process;
export function restoreProcess() {
  if (processDescriptor?.configurable && !Object.hasOwn(globalThis, "process"))
    Object.defineProperty(globalThis, "process", processDescriptor);
}

const originalFetch = globalThis.fetch;
const originalInstantiateStreaming = WebAssembly.instantiateStreaming;
const PRECOMPILED = Symbol("precompiled wasm module");

function onUnhandledRejection(e) {
  rejectReady(e.reason);
}

function restore() {
  globalThis.removeEventListener?.("unhandledrejection", onUnhandledRejection);
  delete globalThis.__ocaml_init_error;
  globalThis.fetch = originalFetch;
  WebAssembly.instantiateStreaming = originalInstantiateStreaming;
}

globalThis.fetch = function (input, init) {
  const m = typeof input === "string" && /([^/]+)\.wasm$/.exec(input);
  if (m && Object.hasOwn(modules, m[1]))
    return Promise.resolve({ [PRECOMPILED]: modules[m[1]] });
  return originalFetch.call(this, input, init);
};

WebAssembly.instantiateStreaming = async function (source, imports, options) {
  const s = await source;
  if (s?.[PRECOMPILED]) {
    // Note: `options` (js-string builtins, imported string constants) are
    // compile-time options and cannot apply to an already compiled module;
    // the loader also provides JS fallbacks for them.
    const module = s[PRECOMPILED];
    try {
      return { module, instance: await WebAssembly.instantiate(module, imports) };
    } catch (e) {
      // E.g. a LinkError: a primitive that no module provides (with
      // separate compilation, a library's .wasm may import primitives that
      // only have JS implementations). The loader's promise is not awaited
      // by anyone, and workerd fires no unhandledrejection event during
      // startup: report the error here, or the Worker would hang.
      restore();
      restoreProcess();
      rejectReady(e);
      throw e;
    }
  }
  return originalInstantiateStreaming.call(WebAssembly, s, imports, options);
};

let resolveReady, rejectReady;
export const ready = new Promise((res, rej) => {
  resolveReady = res;
  rejectReady = rej;
});

// Called by the OCaml program at the end of its initialisation.
globalThis.__ocaml_register = (handlers) => {
  restore();
  delete globalThis.__ocaml_register;
  resolveReady(handlers);
};

// js_of_ocaml programs are wrapped by worker-bundle so that an exception
// escaping initialisation goes through this function. A raw OCaml exception
// (an array) would read "[object Array]"; describe it as an Error instead,
// e.g. Failure("message"), close to Printexc.to_string.
function describe(v, depth = 0) {
  if (typeof v === "string") return JSON.stringify(v);
  if (typeof v === "number") return String(v);
  if (Array.isArray(v) && depth < 3) {
    if (v[0] === 248 && typeof v[1] === "string") return v[1];
    if (v[0] === 0 && Array.isArray(v[1]) && v[1][0] === 248) {
      const args = v.slice(2).map((a) => describe(a, depth + 1));
      return describe(v[1]) + (args.length ? `(${args.join(", ")})` : "");
    }
  }
  return "_";
}
globalThis.__ocaml_init_error = (e) => {
  if (e instanceof Error) return e;
  const err = new Error(`OCaml exception during initialisation: ${describe(e)}`);
  err.name = "OCamlException";
  return err;
};

// The loader's own promise is not exposed, so surface init failures here.
globalThis.addEventListener?.("unhandledrejection", onUnhandledRejection);
