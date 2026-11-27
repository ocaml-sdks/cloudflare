#!/bin/sh
# Generate bindings for every group of the spec into wholespec/out/, then
# type-check them. wholespec/ is its own dune project, so that the main
# build does not compile ~1,200 generated modules.
set -eu
cd "$(dirname "$0")/.."
dune build ./gen/main.exe
find wholespec/out \( -name '*.ml' -o -name '*.mli' -o -name report.tsv \) -delete
./_build/default/gen/main.exe --all spec/openapi.json wholespec/out
cp runtime/cloudflare_runtime.ml runtime/cloudflare_runtime.mli wholespec/out/
chmod u+w wholespec/out/cloudflare_runtime.ml*
# Type-check (--root: wholespec/ is excluded from the enclosing project).
dune build --root wholespec @out/check 2>&1 | sed 's/\x1b\[[0-9;]*m//g' > wholespec/check.log || true
echo "type errors: $(grep -c '^Error' wholespec/check.log || true) (wholespec/check.log)"
