#!/bin/sh
# gen-env.sh WRANGLER_CONFIG OUTDIR [OTHER_CONFIG...]: write OUTDIR/env.ml
# and env.mli, typed accessors for the Worker's bindings, from `wrangler
# types`.
#
# OTHER_CONFIGs are the configurations of Workers that service bindings
# point to. With them, `wrangler types` knows their entrypoints, and the
# bindings get typed RPC methods (from the targets' TypeScript sources).
set -eu
CONFIG=$(realpath "$1"); OUT=$(realpath "$2"); shift 2
OTHERS=""
for c in "$@"; do OTHERS="$OTHERS -c $(realpath "$c")"; done
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
cd "$ROOT"
# shellcheck disable=SC2086
npx wrangler types --include-runtime=false -c "$CONFIG" $OTHERS "$TMP/env.d.ts" > "$TMP/wrangler.log" 2>&1 || { cat "$TMP/wrangler.log"; exit 1; }
node gen/workers/extract/extract.mjs "$TMP/env.d.ts" > "$TMP/env.json"
node gen/workers/extract/targets.mjs "$TMP/env.d.ts" > "$TMP/targets.json"
dune build ./worker/env/cfgen_env.exe
./_build/default/worker/env/cfgen_env.exe "$TMP/env.json" "$OUT" gen/workers/bindings.json "$TMP/targets.json"
