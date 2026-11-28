#!/bin/sh
# Regenerate worker/generated/ from gen/workers/bindings.json and the
# Workers runtime declarations (gen/workers/types/runtime.json, from
# extract.mjs).
set -eu
cd "$(dirname "$0")/.."
dune build ./gen/src/workers_gen.exe
W=gen/workers
[ -f $W/types/runtime.json ] || node $W/extract/extract.mjs $W/types/runtime.d.ts > $W/types/runtime.json
rm -f worker/generated/*.ml worker/generated/*.mli
./_build/default/gen/src/workers_gen.exe $W/types/runtime.json $W/bindings.json worker/generated
# Format the generated files only (dune build @fmt would format the whole project).
ocamlformat -i worker/generated/*.ml worker/generated/*.mli
