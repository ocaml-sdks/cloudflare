(* TCP sockets (Cloudflare_socket), against echo_server.py (run.sh starts
   it, on 127.0.0.1:PORT, PORT + 2 for TLS). Each route answers with one
   line per check.
   /echo?port=P     write, half-close, read the echo and the trailer, close
   /bytes?port=P    all 256 byte values, and 256 KiB in several chunks
   /readable?port=P read, then hand the rest of the stream on as the body
   /close?port=P    close with a read pending
   /errors?port=P   a refused connection (127.0.0.1:1), invalid
                    addresses, start_tls on a plain socket
   /localhost?port=P  "localhost:P" instead of "127.0.0.1:P"
   /tls?port=P      TLS from the start (port P + 2), and STARTTLS (port P)
   /hyperdrive      Cloudflare_worker_bindings.Hyperdrive.connect (local: the echo server) *)
open Lwt.Syntax
module W = Cloudflare_worker
module S = Cloudflare_socket

let failure f =
  Lwt.catch
    (fun () -> Lwt.map (fun _ -> "succeeded") (f ()))
    (function
      | Cloudflare_lwt.Error (Runtime m) -> Lwt.return ("failed: " ^ m)
      | e -> Lwt.return ("raised " ^ Printexc.to_string e))

(* The address without its (ephemeral) port. *)
let host = function
  | None -> "none"
  | Some a -> (
      match String.rindex_opt a ':' with
      | Some i -> String.sub a 0 i ^ ":…"
      | None -> a)

let transport s =
  match S.secure_transport s with
  | `Off -> "off"
  | `On -> "on"
  | `Starttls -> "starttls"

(* Write [data] and half-close, while reading everything back. *)
let round_trip s data =
  let+ (), back =
    Lwt.both
      (Lwt.bind (S.write s data) (fun () -> S.close_write s))
      (S.read_all s)
  in
  back

let echo addr =
  let buf = Buffer.create 256 in
  let line fmt =
    Printf.ksprintf (fun l -> Buffer.add_string buf (l ^ "\n")) fmt
  in
  let s = S.connect addr in
  let* info = S.opened s in
  line "opened: remote %s, local %s, transport %s, upgraded %b"
    (host info.remote_address) (host info.local_address) (transport s)
    (S.upgraded s);
  let* () = S.write s "hello, " in
  let* () = S.write s "socket" in
  let* () = S.close_write s in
  line "wrote 2 pieces, then closed the writing side";
  let* back = S.read_all s in
  line "read back %S (the echo, then the server's trailer after our half close)"
    back;
  let* r = S.read s in
  line "read after the end: %s"
    (match r with None -> "None" | Some c -> Printf.sprintf "Some %S" c);
  let* () = S.close s in
  let* () = S.closed s in
  line "closed";
  Lwt.return (Buffer.contents buf)

let bytes (hostname, port) =
  let addr = Printf.sprintf "%s:%d" hostname port in
  let all = String.init 256 Char.chr in
  let s = S.connect addr in
  let* back = round_trip s all in
  let ok = back = all ^ "bye\n" in
  let big = String.init (256 * 1024) (fun i -> Char.chr (i * 7 mod 251)) in
  let s' = S.connect_to ~hostname ~port () in
  let chunks = ref 0 and got = Buffer.create (String.length big) in
  let rec reads () =
    let* c = S.read s' in
    match c with
    | None -> Lwt.return ()
    | Some c ->
        incr chunks;
        Buffer.add_string got c;
        reads ()
  in
  let* (), () =
    Lwt.both (Lwt.bind (S.write s' big) (fun () -> S.close_write s')) (reads ())
  in
  let* () = S.close s and* () = S.close s' in
  Lwt.return
    (Printf.sprintf "256 byte values: %s\n256 KiB: %s, in several chunks: %b\n"
       (if ok then "echoed" else Printf.sprintf "got %S" back)
       (if Buffer.contents got = big ^ "bye\n" then "echoed"
        else Printf.sprintf "%d bytes back" (Buffer.length got))
       (!chunks > 1))

(* Read until [first] has come back, then send more, half-close, and hand
   the rest of the stream on as the response body. *)
let readable addr =
  let s = S.connect addr in
  let first = "first line\n" in
  let* () = S.write s first in
  let rec until acc =
    if String.length acc >= String.length first then Lwt.return acc
    else
      let* c = S.read s in
      match c with None -> Lwt.return acc | Some c -> until (acc ^ c)
  in
  let* got = until "" in
  let* () = S.write s "the rest, through readable\n" in
  let* () = S.close_write s in
  Lwt.return
    (W.Response.stream
       ~headers:[ ("x-read-first", String.escaped got) ]
       (S.readable s))

let close addr =
  let s = S.connect addr in
  let* _ = S.opened s in
  let pending = S.read s in
  let* () = S.close s in
  let* r =
    Lwt.catch
      (fun () ->
        Lwt.map (function None -> "None" | Some c -> "Some " ^ c) pending)
      (function
        | Cloudflare_lwt.Error (Runtime m) -> Lwt.return ("failed: " ^ m)
        | e -> Lwt.fail e)
  in
  let* closed = failure (fun () -> S.closed s) in
  let* write = failure (fun () -> S.write s "late") in
  Lwt.return
    (Printf.sprintf
       "pending read after close: %s\nclosed: %s\nwrite after close: %s\n" r
       closed write)

let errors addr =
  let buf = Buffer.create 256 in
  let line fmt =
    Printf.ksprintf (fun l -> Buffer.add_string buf (l ^ "\n")) fmt
  in
  let refused () = S.connect "127.0.0.1:1" in
  let* o = failure (fun () -> S.opened (refused ())) in
  line "refused, opened: %s" o;
  let* c = failure (fun () -> S.closed (refused ())) in
  line "refused, closed: %s" c;
  let* r = failure (fun () -> S.read (refused ())) in
  line "refused, read: %s" r;
  let* w = failure (fun () -> S.write (refused ()) "x") in
  line "refused, write: %s" w;
  (* Only the read awaited: the other promises fail unobserved. *)
  let* r = failure (fun () -> S.read_all (refused ())) in
  line "refused, read_all: %s" r;
  let sync f =
    match f () with
    | _ -> "succeeded"
    | exception Cloudflare_lwt.Error (Runtime m) -> "raised: " ^ m
  in
  line "no port: %s" (sync (fun () -> S.connect "127.0.0.1"));
  line "no host: %s" (sync (fun () -> S.connect ":8821"));
  let s = S.connect addr in
  line "start_tls on a plain socket: %s" (sync (fun () -> S.start_tls s));
  let* () = S.close s in
  Lwt.return (Buffer.contents buf)

let localhost port =
  let+ r =
    Lwt.catch
      (fun () ->
        Lwt.map
          (Printf.sprintf "read back %S")
          (round_trip (S.connect (Printf.sprintf "localhost:%d" port)) "hi"))
      (function
        | Cloudflare_lwt.Error (Runtime m) -> Lwt.return ("failed: " ^ m)
        | e -> Lwt.fail e)
  in
  Printf.sprintf "localhost:%d: %s\n" port r

let tls port =
  let buf = Buffer.create 256 in
  let line fmt =
    Printf.ksprintf (fun l -> Buffer.add_string buf (l ^ "\n")) fmt
  in
  (* The certificate is for "localhost" (and 127.0.0.1). *)
  let s =
    S.connect ~secure_transport:`On (Printf.sprintf "localhost:%d" (port + 2))
  in
  let* info = S.opened s in
  line "on: opened (remote %s), transport %s" (host info.remote_address)
    (transport s);
  let* back = round_trip s "over TLS" in
  line "on: read back %S" back;
  let* () = S.close s in
  let s =
    S.connect ~secure_transport:`Starttls (Printf.sprintf "127.0.0.1:%d" port)
  in
  let* () = S.write s "STARTTLS\r\n" in
  let* r = S.read s in
  line "starttls: plain-text answer %S" (Option.value r ~default:"(end)");
  let s' = S.start_tls ~expected_server_hostname:"localhost" s in
  line "starttls: old socket upgraded %b, new one %b, transport %s"
    (S.upgraded s) (S.upgraded s') (transport s');
  let* back = round_trip s' "after STARTTLS" in
  line "starttls: read back %S; old socket upgraded %b, transport %s" back
    (S.upgraded s) (transport s);
  let* () = S.close s' in
  (* A host name that the certificate does not match. *)
  let s =
    S.connect ~secure_transport:`Starttls (Printf.sprintf "127.0.0.1:%d" port)
  in
  let* () = S.write s "STARTTLS\r\n" in
  let* _ = S.read s in
  let s' = S.start_tls ~expected_server_hostname:"wrong.example" s in
  let* r = failure (fun () -> round_trip s' "x") in
  (* Without the reference, which changes every time. *)
  line "starttls, wrong host name: %s" (List.hd (String.split_on_char ';' r));
  Lwt.return (Buffer.contents buf)

let hyperdrive env =
  let s = Cloudflare_worker_bindings.Hyperdrive.connect (Env.hyperdrive env) in
  let* back = round_trip s "through Hyperdrive" in
  let* () = S.close s in
  Lwt.return (Printf.sprintf "hyperdrive: read back %S\n" back)

let fetch req env _ctx =
  let port =
    int_of_string (Option.value (W.Request.query req "port") ~default:"8821")
  in
  let addr = Printf.sprintf "127.0.0.1:%d" port in
  let text t = Lwt.map W.Response.text t in
  Lwt.catch
    (fun () ->
      match W.Request.path req with
      | "/echo" -> text (echo addr)
      | "/bytes" -> text (bytes ("127.0.0.1", port))
      | "/readable" -> readable addr
      | "/close" -> text (close addr)
      | "/errors" -> text (errors addr)
      | "/localhost" -> text (localhost port)
      | "/tls" -> text (tls port)
      | "/hyperdrive" -> text (hyperdrive env)
      | _ -> Lwt.return (W.Response.text ~status:404 "not found\n"))
    (function
      | Cloudflare_lwt.Error (Runtime m) ->
          Lwt.return (W.Response.text ~status:500 ("error: " ^ m ^ "\n"))
      | e -> Lwt.fail e)

let () = W.run ~fetch ()
