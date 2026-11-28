#!/usr/bin/env python3
"""echo_server.py PORT [CERT KEY]: a TCP echo server for socket_check, on 127.0.0.1.

On PORT, it sends back what it receives; when the client closes its side,
it sends "bye\\n" and closes. If the client's first bytes are "STARTTLS\\r\\n",
it answers "READY\\r\\n", upgrades the connection to TLS (with CERT and
KEY) and echoes over TLS. With CERT and KEY, PORT + 2 also echoes, over TLS
from the start."""
import socket, ssl, sys, threading

def echo(conn, first=b""):
    if first:
        conn.sendall(first)
    while True:
        data = conn.recv(65536)
        if not data:
            break
        conn.sendall(data)
    conn.sendall(b"bye\n")

def plain(conn, ctx):
    with conn:
        try:
            first = conn.recv(65536)
            if first == b"STARTTLS\r\n" and ctx:
                conn.sendall(b"READY\r\n")
                with ctx.wrap_socket(conn, server_side=True) as tls:
                    echo(tls)
                    tls.unwrap()
            elif first:
                echo(conn, first)
                conn.shutdown(socket.SHUT_WR)
        except (OSError, ssl.SSLError) as e:
            print(f"echo_server: {e}", file=sys.stderr)

def tls(conn, ctx):
    with conn:
        try:
            with ctx.wrap_socket(conn, server_side=True) as s:
                echo(s)
                s.unwrap()
        except (OSError, ssl.SSLError) as e:
            print(f"echo_server (TLS): {e}", file=sys.stderr)

def serve(port, handler, ctx):
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", port))
    srv.listen()
    while True:
        conn, _ = srv.accept()
        threading.Thread(target=handler, args=(conn, ctx), daemon=True).start()

port = int(sys.argv[1])
ctx = None
if len(sys.argv) > 3:
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(sys.argv[2], sys.argv[3])
    threading.Thread(target=serve, args=(port + 2, tls, ctx), daemon=True).start()
serve(port, plain, ctx)
