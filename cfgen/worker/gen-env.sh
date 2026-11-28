#!/bin/sh
# gen-env.sh WRANGLER_CONFIG OUTDIR: write OUTDIR/env.ml and env.mli, typed
# accessors for the Worker's bindings, from `wrangler types`.
set -eu
CONFIG=$(realpath "$1"); OUT=$(realpath "$2")
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
cd "$ROOT"
npx wrangler types --include-runtime=false -c "$CONFIG" "$TMP/env.d.ts" > "$TMP/wrangler.log" 2>&1 || { cat "$TMP/wrangler.log"; exit 1; }
node workers/extract/extract.mjs "$TMP/env.d.ts" > "$TMP/env.json"
dune build ./worker/env/cfgen_env.exe
./_build/default/worker/env/cfgen_env.exe "$TMP/env.json" "$OUT" workers/bindings.json
