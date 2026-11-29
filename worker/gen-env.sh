#!/bin/sh
# gen-env.sh WRANGLER_CONFIG OUTDIR [OTHER_CONFIG...]: write OUTDIR/env.ml
# and env.mli, typed accessors for the Worker's bindings, from `wrangler
# types`.
#
# OTHER_CONFIGs are the configurations of Workers that service bindings
# point to. With them, `wrangler types` knows their entrypoints, and the
# bindings get typed RPC methods (from the targets' TypeScript sources).
set -eu
if [ "$#" -lt 2 ]; then
  echo "usage: $0 WRANGLER_CONFIG OUTDIR [OTHER_CONFIG...]" >&2
  exit 2
fi
CONFIG=$(realpath "$1")
mkdir -p "$2"
OUT=$(realpath "$2")
shift 2

# Build wrangler args safely without word-splitting on paths with spaces.
for c in "$@"; do
  c_abs=$(realpath "$c")
  set -- "$@" "-c" "$c_abs"
  shift
done
set -- --include-runtime=false -c "$CONFIG" "$@"

ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM
cd "$ROOT"
npx wrangler types "$@" "$TMP/env.d.ts" > "$TMP/wrangler.log" 2>&1 || { cat "$TMP/wrangler.log"; exit 1; }
node gen/workers/extract/extract.mjs "$TMP/env.d.ts" > "$TMP/env.json"
node gen/workers/extract/targets.mjs "$TMP/env.d.ts" > "$TMP/targets.json"
dune build ./worker/env/cfgen_env.exe
./_build/default/worker/env/cfgen_env.exe "$TMP/env.json" "$OUT" gen/workers/bindings.json "$TMP/targets.json"
