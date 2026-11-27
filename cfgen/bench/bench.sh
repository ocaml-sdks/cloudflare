#!/bin/sh
# Decode benchmark: jsont (hand-written and generated) vs yojson, native /
# js_of_ocaml (Node) / wasm_of_ocaml (Node, each effects mode).
# Run on a quiet machine; reports min and median per decode.
set -eu
cd "$(dirname "$0")"
[ -f payload.json ] || python3 -I gen_payload.py 2000 > payload.json
[ -f payload_no_null.json ] || python3 -I gen_payload.py 2000 --no-null > payload_no_null.json
B=../_build/default/bench/src
echo "load: $(cut -d' ' -f1-3 /proc/loadavg)"
dune build --profile release ./src/native.exe ./src/wasm.bc.js
echo "### native"; $B/native.exe payload.json payload_no_null.json | tail -n +2
echo "### js_of_ocaml"; node $B/wasm.bc.js payload.json payload_no_null.json | tail -n +2
for e in jspi cps double-translation; do
  EFFECTS=$e dune build --profile release ./src/wasm.bc.wasm.js
  echo "### wasm_of_ocaml --effects=$e"; node $B/wasm.bc.wasm.js payload.json payload_no_null.json | tail -n +2
done
echo "load: $(cut -d' ' -f1-3 /proc/loadavg)"
