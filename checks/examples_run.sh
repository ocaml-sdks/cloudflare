#!/bin/sh
# examples_run.sh [wasm|js]...: run the example Workers under wrangler dev
# (local storage, no account needed) and print what they answer:
# kv_counter, do_counter, notes (D1, KV, R2, a queue), notes_eio (the same
# with Eio, if built: it needs eio_js) and chat_room (a
# Durable Object with WebSockets, through client.mjs). From the root, after
# `dune build` of their dist/ and dist-js/. CI compares the output with
# checks/examples_run.expected. WRANGLER: the wrangler command (default:
# npx wrangler); LOGS: a directory where to keep wrangler's logs.
set -eu
cd "$(dirname "$0")/.."
WRANGLER=${WRANGLER:-npx wrangler}
PORT=8831
U=http://127.0.0.1:$PORT
TMP=$(mktemp -d)
WR=""

# Stop a process and its descendants, by PID.
stop () {
  for c in $(ps -o pid= --ppid "$1" 2>/dev/null); do stop "$c"; done
  kill "$1" 2>/dev/null || true
}
cleanup () {
  [ -z "$WR" ] || stop "$WR"
  if [ -n "${LOGS:-}" ]; then mkdir -p "$LOGS" && cp "$TMP"/*.log "$LOGS"/ 2>/dev/null || true; fi
  rm -rf "$TMP"
}
trap cleanup EXIT INT TERM

# start EXAMPLE MODE: wrangler dev on the example, with fresh storage.
start () {
  case $2 in
    wasm) script=_build/default/examples/$1/dist/index.js ;;
    js) script=_build/default/examples/$1/dist-js/index.js ;;
    *) echo "unknown mode $2"; exit 2 ;;
  esac
  LOG=$TMP/$1-$2.log
  # Created first: the loop below may read it before wrangler's shell has.
  : > "$LOG"
  # shellcheck disable=SC2086
  WRANGLER_SEND_METRICS=false $WRANGLER dev "$script" -c examples/$1/wrangler.toml --port $PORT --ip 127.0.0.1 \
    --persist-to "$TMP/state-$1-$2" >> "$LOG" 2>&1 &
  WR=$!
  for _ in $(seq 1 120); do grep -q "Ready on" "$LOG" && break; sleep 0.5; done
  grep -q "Ready on" "$LOG" || { echo "wrangler dev did not start:"; cat "$LOG"; exit 1; }
}
# Stop wrangler, and wait until the port is free for the next one.
finish () {
  stop "$WR"; WR=""
  for _ in $(seq 1 40); do curl -s -o /dev/null --max-time 1 "$U/" || break; sleep 0.25; done
}
get () { curl -s --max-time 20 "$@"; echo; }

notes_scenario () {
  get -X POST "$U/notes" -d '{"title":"first","body":"hello"}'
  get -X POST "$U/notes" -d '{"title":"second","body":"world"}'
  get "$U/notes"
  curl -s -D - -o /dev/null "$U/notes/1" | grep -i '^x-cache' | tr -d '\r'
  curl -s -D - -o /dev/null "$U/notes/1" | grep -i '^x-cache' | tr -d '\r'
  get "$U/notes/9"
  get -X POST "$U/notes" -d '{"title":1}'
  curl -s -o /dev/null -w "%{http_code}\n" -X PUT -H 'content-type: text/plain' --data-binary 'attached' "$U/notes/1/attachment"
  curl -s -D "$TMP/headers" "$U/notes/1/attachment"; echo
  grep -i '^content-type' "$TMP/headers" | tr -d '\r'
  # The queue delivers the events within a few seconds.
  for _ in $(seq 1 40); do [ "$(grep -c 'event: note' "$LOG")" -ge 2 ] && break; sleep 0.5; done
  grep -o 'event: note.*' "$LOG" | sort
}

for mode in ${*:-wasm js}; do
  echo "=== $mode"

  echo "--- kv_counter"
  start kv_counter "$mode"
  get "$U/a"; get "$U/a"; get "$U/b"; get "$U/"
  finish

  echo "--- do_counter"
  start do_counter "$mode"
  get "$U/x"; get "$U/x"; get "$U/y"
  finish

  for ex in notes notes_eio; do
    # notes_eio needs eio_js: it has no dist/ without it.
    [ -e _build/default/examples/$ex/dist/index.js ] || continue
    echo "--- $ex"
    start $ex "$mode"
    notes_scenario
    finish
  done

  echo "--- chat_room"
  start chat_room "$mode"
  node examples/chat_room/client.mjs "$U"
  finish
done
