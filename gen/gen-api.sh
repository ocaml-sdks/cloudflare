#!/bin/sh
# Regenerate api/ (the whole Cloudflare API, one library per area) from
# gen/spec/openapi.json, gen/overrides.json and gen/groups.json (groups for
# the operations that have none), and format it. The output is committed,
# so that building the packages needs neither the spec nor the generator.
# CI checks that running this leaves the tree unchanged.
set -eu
cd "$(dirname "$0")/.."
dune build ./gen/src/main.exe
rm -rf _api.new && mkdir _api.new
CFGEN_OVERRIDES=gen/overrides.json CFGEN_GROUPS=gen/groups.json ./_build/default/gen/src/main.exe --tree gen/spec/openapi.json _api.new
find _api.new -name '*.ml' -o -name '*.mli' | xargs -P "$(nproc)" -n 20 ocamlformat --enable-outside-detected-project -i
rm -rf api && mv _api.new api
