#!/usr/bin/env python3
"""Fault-injection server for robust_check: fault_server.py [PORT] (default 8787).

Paths end with a per-run id, so that runs do not share counters:
  /flaky/ID      503, 503, then 200
  /ratelimit/ID  429 with Retry-After: 1, then 200
  /always503/ID  always 503
  /bad/ID        400 with a Cloudflare error envelope
  /slow/ID       200 after 3 s
  /retrydate/ID  503 with Retry-After as an HTTP date 2 s ahead, then 200
  /ua/ID         200 if the User-Agent is "robust-check/1 cloudflare-ocaml/...", else 400
Successful responses are Cloudflare envelopes whose result is {"hits": N},
N being the number of requests seen on that path."""
import json, sys, threading, time
from email.utils import formatdate
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

hits = {}
lock = threading.Lock()

class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def reply(self, status, body, headers=()):
        data = json.dumps(body).encode()
        try:
            self.send_response(status)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(data)))
            for k, v in headers:
                self.send_header(k, v)
            self.end_headers()
            self.wfile.write(data)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def do_GET(self):
        with lock:
            n = hits[self.path] = hits.get(self.path, 0) + 1
        kind = self.path.strip("/").split("/")[0]
        ok = {"success": True, "errors": [], "messages": [], "result": {"hits": n}}
        fail = lambda code, msg: {"success": False, "errors": [{"code": code, "message": msg}], "messages": [], "result": None}
        if kind == "flaky" and n <= 2:
            self.reply(503, fail(10000, "flaky"))
        elif kind == "ratelimit" and n == 1:
            self.reply(429, fail(10001, "rate limited"), [("Retry-After", "1")])
        elif kind == "always503":
            self.reply(503, fail(10002, "unavailable"))
        elif kind == "bad":
            self.reply(400, fail(10003, "bad request"))
        elif kind == "retrydate" and n == 1:
            self.reply(503, fail(10004, "retry later"), [("Retry-After", formatdate(time.time() + 2, usegmt=True))])
        elif kind == "ua" and not self.headers.get("User-Agent", "").startswith("robust-check/1 cloudflare-ocaml/"):
            self.reply(400, fail(10005, "User-Agent: " + self.headers.get("User-Agent", "")))
        elif kind == "slow":
            time.sleep(3)
            self.reply(200, ok)
        else:
            self.reply(200, ok)

    def log_message(self, *args):
        pass

port = int(sys.argv[1]) if len(sys.argv) > 1 else 8787
ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
