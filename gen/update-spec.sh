#!/bin/sh
# gen/update-spec.sh [REV]: update gen/spec/openapi.json to cloudflare/api-schemas
# at REV (a commit, default: the latest on main), regenerate api/, and print
# what changed in the interfaces (openapi-gen-diff, from openapi-gen:
# modules, values and types removed or added). Review the changes with git diff, then
# commit gen/spec and api/ together.
set -eu
cd "$(dirname "$0")/.."
REV=${1:-main}
REPO=cloudflare/api-schemas
# GitHub's API allows 60 requests an hour to each address without a
# token, and CI's runners share addresses: there, the workflow's token in
# GH_TOKEN, given through curl's standard input, not its command line.
github_api() {
  if [ -n "${GH_TOKEN:-}" ]; then
    printf 'header = "Authorization: Bearer %s"\n' "$GH_TOKEN" | curl -sfL -K - "$1"
  else
    curl -sfL "$1"
  fi
}
info=$(github_api "https://api.github.com/repos/$REPO/commits/$REV") || { echo "cannot find $REPO@$REV" >&2; exit 1; }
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
# openapi-gen-diff: from a checkout linked as openapi-gen, or else
# installed.
if [ -d openapi-gen/gen/diff ]; then
  dune build ./openapi-gen/gen/diff/openapi_gen_diff.exe
  DIFF=./_build/default/openapi-gen/gen/diff/openapi_gen_diff.exe
else
  DIFF=openapi-gen-diff
fi
"$DIFF" -name REST "$OLD/api" api
