#!/bin/sh
# run.sh BASE_URL: drive vec_check (wrangler dev, with the remote index).
# Mutations are applied asynchronously: wait for describe to show them.
U=${1:-http://127.0.0.1:8806}
until_count () { for i in $(seq 1 60); do d=$(curl -s "$U/describe"); case "$d" in "$1 "*) break;; esac; sleep 2; done; echo "$d"; }
curl -s "$U/upsert"
echo "describe: $(until_count 3)"
curl -s "$U/query"
curl -s "$U/delete"
echo "describe: $(until_count 0)"
