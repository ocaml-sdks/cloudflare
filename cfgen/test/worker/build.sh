#!/bin/sh
# Assemble dist/ for wrangler, reusing the loader shim from ../../../spike.
set -eu
cd "$(dirname "$0")"
SHIM=../../../spike/shim
dune build --profile release ./worker.bc.wasm.js
B=../../_build/default/test/worker
rm -rf dist && mkdir dist
cp $SHIM/index.js $SHIM/prelude.js $SHIM/postlude.js dist/
cp $B/worker.bc.wasm.js dist/ocaml.js
{
  i=0; for f in $B/worker.bc.wasm.assets/*.wasm; do cp "$f" dist/; echo "import m$i from \"./$(basename "$f")\";"; i=$((i+1)); done
  echo "export default {"
  i=0; for f in $B/worker.bc.wasm.assets/*.wasm; do echo "  \"$(basename "$f" .wasm)\": m$i,"; i=$((i+1)); done
  echo "};"
} > dist/modules.js
chmod -R u+w dist
