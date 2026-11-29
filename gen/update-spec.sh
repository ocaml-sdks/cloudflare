#!/bin/sh
# gen/update-spec.sh [REV]: update gen/spec/openapi.json to cloudflare/api-schemas
# at REV (a commit, default: the latest on main), regenerate api/, and print
# what changed in the interfaces (dev/tools/api_diff: operations and types
# removed or added, per group). Review the changes with git diff, then
# commit gen/spec and api/ together.
set -eu
cd "$(dirname "$0")/.."
REV=${1:-main}
REPO=cloudflare/api-schemas
info=$(curl -sfL "https://api.github.com/repos/$REPO/commits/$REV") || { echo "cannot find $REPO@$REV" >&2; exit 1; }
SHA=$(printf '%s' "$info" | sed -n 's/^  "sha": "\([0-9a-f]*\)".*/\1/p' | head -1)
DATE=$(printf '%s' "$info" | sed -n 's/.*"date": "\([0-9-]*\)T.*/\1/p' | head -1)
[ -n "$SHA" ] || { echo "cannot parse the commit of $REPO@$REV" >&2; exit 1; }
SHORT=$(printf '%.7s' "$SHA")
echo "spec: $(cat gen/spec/VERSION) -> $REPO@$SHORT ($DATE)"
OLD=$(mktemp -d)
trap 'rm -rf "$OLD"' EXIT INT TERM
cp -r api "$OLD/api"
curl -sfL "https://raw.githubusercontent.com/$REPO/$SHA/openapi.json" -o gen/spec/openapi.json.new
mv gen/spec/openapi.json.new gen/spec/openapi.json
echo "$REPO@$SHORT ($DATE)" > gen/spec/VERSION
./gen/gen-api.sh
dune build ./dev/tools/api_diff.exe
./_build/default/dev/tools/api_diff.exe "$OLD/api" api
