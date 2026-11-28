#!/bin/sh
# Regenerate worker/generated/ from workers/bindings.json and the Workers
# runtime declarations (workers/types/runtime.json, from extract.mjs).
set -eu
cd "$(dirname "$0")"
dune build ./gen/workers_gen.exe
[ -f workers/types/runtime.json ] || node workers/extract/extract.mjs workers/types/runtime.d.ts > workers/types/runtime.json
rm -f worker/generated/*.ml worker/generated/*.mli
./_build/default/gen/workers_gen.exe workers/types/runtime.json workers/bindings.json worker/generated
# Format the generated files only (dune build @fmt would format the whole project).
ocamlformat -i worker/generated/*.ml worker/generated/*.mli
