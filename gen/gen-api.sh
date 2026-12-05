#!/bin/sh
# Regenerate api/ (the whole Cloudflare API, one library per area) from
# gen/spec/openapi.json, gen/overrides.json and gen/groups.json (groups for
# the operations that have none), and format it. The output is committed,
# so that building the packages needs neither the spec nor the generator.
# CI checks that running this leaves the tree unchanged.
set -eu
cd "$(dirname "$0")/.."
dune build ./gen/src/main.exe
rm -rf _api.new
trap 'rm -rf _api.new' EXIT INT TERM
mkdir _api.new
CLOUDFLARE_GEN_OVERRIDES=gen/overrides.json CLOUDFLARE_GEN_GROUPS=gen/groups.json ./_build/default/gen/src/main.exe --tree gen/spec/openapi.json _api.new
JOBS=$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)
find _api.new \( -name '*.ml' -o -name '*.mli' \) -print0 | xargs -0 -P "$JOBS" -n 20 ocamlformat --enable-outside-detected-project -i
rm -rf api && mv _api.new api
# The odoc page that lists the areas, one library and module each.
{
  echo "{0 The areas of the API}"
  echo
  echo "Cloudflare's REST API, one library per area: the operations of area"
  echo "[a] are in the library [cloudflare-api.a], whose module is"
  echo "[Cloudflare_api_a]."
  echo
  printf "{!modules:"
  for d in api/*/; do printf " Cloudflare_api_%s" "$(basename "$d")"; done
  echo "}"
} > doc/api/areas.mld
