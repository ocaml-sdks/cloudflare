#!/bin/sh
# MODE=js|wasm ./build.sh: assemble dist/ for wrangler (shim from ../../../spike).
set -eu
cd "$(dirname "$0")"
MODE=${MODE:-wasm}
SHIM=../../../spike/shim
B=../../_build/default/workers/kv_test
rm -rf dist && mkdir dist
cp $SHIM/index.js $SHIM/prelude.js $SHIM/postlude.js dist/
if [ "$MODE" = js ]; then
  dune build --profile release ./worker.bc.js
  cp $B/worker.bc.js dist/ocaml.js
  echo "export default {};" > dist/modules.js
else
  dune build --profile release ./worker.bc.wasm.js
  cp $B/worker.bc.wasm.js dist/ocaml.js
  {
    i=0; for f in $B/worker.bc.wasm.assets/*.wasm; do cp "$f" dist/; echo "import m$i from \"./$(basename "$f")\";"; i=$((i+1)); done
    echo "export default {"
    i=0; for f in $B/worker.bc.wasm.assets/*.wasm; do echo "  \"$(basename "$f" .wasm)\": m$i,"; i=$((i+1)); done
    echo "};"
  } > dist/modules.js
fi
chmod -R u+w dist
