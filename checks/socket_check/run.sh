#!/bin/sh
# run.sh [wasm|js]...: run socket_check under wrangler dev (port 8822),
# against echo_server.py (127.0.0.1:8821, TLS on 8823, with a certificate
# for localhost from a throwaway CA, which wrangler dev trusts through
# NODE_EXTRA_CA_CERTS), and stop everything afterwards. From the root, after
# `dune build`. WRANGLER: the wrangler command (default: npx wrangler);
# LOGS: a directory where to keep wrangler's logs.
set -eu
cd "$(dirname "$0")/../.."
WRANGLER=${WRANGLER:-npx wrangler}
D=checks/socket_check
U=http://127.0.0.1:8822
TMP=$(mktemp -d)
ECHO=""; WR=""

# Stop a process and its descendants, by PID.
stop () {
  for c in $(ps -o pid= --ppid "$1" 2>/dev/null); do stop "$c"; done
  kill "$1" 2>/dev/null || true
}
cleanup () {
  [ -z "$WR" ] || stop "$WR"
  [ -z "$ECHO" ] || stop "$ECHO"
  rm -rf "$TMP"
}
trap cleanup EXIT INT TERM

# A CA, and a certificate for localhost and 127.0.0.1 signed by it.
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=socket_check-ca \
  -addext basicConstraints=critical,CA:TRUE -addext keyUsage=critical,keyCertSign \
  -keyout "$TMP/ca.key" -out "$TMP/ca.pem" 2>/dev/null
openssl req -newkey rsa:2048 -nodes -subj /CN=localhost -keyout "$TMP/key.pem" -out "$TMP/req.pem" 2>/dev/null
printf 'subjectAltName=DNS:localhost,IP:127.0.0.1\n' > "$TMP/ext"
openssl x509 -req -days 1 -in "$TMP/req.pem" -CA "$TMP/ca.pem" -CAkey "$TMP/ca.key" -CAcreateserial \
  -extfile "$TMP/ext" -out "$TMP/cert.pem" 2>/dev/null

python3 -I $D/echo_server.py 8821 "$TMP/cert.pem" "$TMP/key.pem" 2> "$TMP/echo.log" &
ECHO=$!

MODES=${*:-wasm js}
for mode in $MODES; do
  case $mode in
    wasm) script="" ;;
    js) script=_build/default/$D/dist-js/index.js ;;
    *) echo "unknown mode $mode"; exit 2 ;;
  esac
  # shellcheck disable=SC2086
  NODE_EXTRA_CA_CERTS=$TMP/ca.pem $WRANGLER dev $script -c $D/wrangler.toml --port 8822 --ip 127.0.0.1 \
    > "$TMP/wrangler-$mode.log" 2>&1 &
  WR=$!
  for _ in $(seq 1 60); do curl -s -o /dev/null "$U/" && break; sleep 0.5; done
  echo "== $mode"
  for route in /echo /bytes /close /errors /localhost /tls /hyperdrive; do
    echo "-- $route"
    curl -s --max-time 20 "$U$route" || echo "(no answer: curl status $?)"
  done
  echo "-- /readable"
  curl -s --max-time 20 -D "$TMP/headers" "$U/readable" || echo "(no answer: curl status $?)"
  grep -i '^x-read-first' "$TMP/headers" | tr -d '\r'
  stop "$WR"; WR=""
  [ -z "${LOGS:-}" ] || cp "$TMP/wrangler-$mode.log" "$LOGS/"
  sleep 2
  if grep -qi "unhandled\|uncaught" "$TMP/wrangler-$mode.log"; then
    echo "-- wrangler log (unhandled rejections or uncaught exceptions):"
    grep -i -A3 "unhandled\|uncaught" "$TMP/wrangler-$mode.log"
  fi
done
