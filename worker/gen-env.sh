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
# cfgen-env --wrangler does it all (it is what a Worker's project runs, with
# cfgen installed); here, from this repository's checkout, whose
# node_modules has wrangler and TypeScript.
CONFIG=$(realpath "$1")
mkdir -p "$2"
OUT=$(realpath "$2")
shift 2
for c in "$@"; do
  set -- "$@" "$(realpath "$c")"
  shift
done
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
dune build ./worker/env/cfgen_env.exe
./_build/default/worker/env/cfgen_env.exe --wrangler "$CONFIG" "$OUT" "$@"
