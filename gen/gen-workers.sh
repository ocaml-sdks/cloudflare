#!/bin/sh
# Regenerate worker/generated/ from gen/workers/bindings.json and the
# Workers runtime declarations (gen/workers/types/runtime.json, from
# extract.mjs).
set -eu
cd "$(dirname "$0")/.."
dune build ./gen/src/workers_gen.exe
W=gen/workers
JSON=$W/types/runtime.json
DTS=$W/types/runtime.d.ts
EXTRACT=$W/extract/extract.mjs
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM
if [ ! -f "$JSON" ] || [ "$DTS" -nt "$JSON" ] || [ "$EXTRACT" -nt "$JSON" ]; then
  node "$EXTRACT" "$DTS" > "$TMP/runtime.json"
  mv "$TMP/runtime.json" "$JSON"
fi
mkdir -p "$TMP/out"
./_build/default/gen/src/workers_gen.exe "$JSON" "$W/bindings.json" "$TMP/out"
# Format the generated files only (dune build @fmt would format the whole project).
ocamlformat --enable-outside-detected-project -i "$TMP/out"/*.ml "$TMP/out"/*.mli
rm -f worker/generated/*.ml worker/generated/*.mli
cp "$TMP/out"/*.ml "$TMP/out"/*.mli worker/generated/
