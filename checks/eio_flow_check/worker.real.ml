(* JavaScript streams and TCP sockets as Eio flows
   (Cloudflare_worker_eio_flow). Under wasm_of_ocaml, build it in release
   mode (see Cloudflare_worker_eio_flow).
   POST /upload    the request body read as an Eio flow
   /r2?n=BYTES     an Eio flow stored in R2 (through a stream), read back
   /socket?port=   an echo_server.py through a socket as an Eio flow *)

module W = Cloudflare_worker_eio
module F = Cloudflare_worker_eio_flow
module Response = W.Response

let adler (a, b) s =
  let a = ref a and b = ref b in
  String.iter
    (fun c ->
      a := (!a + Char.code c) mod 65521;
      b := (!b + !a) mod 65521)
    s;
  (!a, !b)

(* Read a flow to the end. *)
let read_flow flow f acc =
  let buf = F.new_buffer 4096 in
  let rec loop acc =
    match Eio.Flow.single_read flow buf with
    | n -> loop (f acc (F.buffer_to_string buf n))
    | exception End_of_file -> acc
  in
  loop acc

(* An Eio flow of [n] bytes of a fixed pattern. *)
module Pattern = struct
  type t = { n : int; mutable pos : int }

  let read_methods = []

  let single_read t buf =
    if t.pos >= t.n then raise End_of_file;
    let k = min (Cstruct.length buf) (t.n - t.pos) in
    for i = 0 to k - 1 do
      Cstruct.set_uint8 buf i ((t.pos + i) mod 251)
    done;
    t.pos <- t.pos + k;
    k
end

let pattern n =
  Eio.Resource.T ({ Pattern.n; pos = 0 }, Eio.Flow.Pi.source (module Pattern))

let fetch req env _ctx =
  let q k = Option.value ~default:"" (W.Request.query req k) in
  match W.Request.path req with
  | "/upload" -> (
      match W.Request.body_stream req with
      | None -> Response.text "no body\n"
      | Some s ->
          let n, (a, b) =
            read_flow (F.of_stream s)
              (fun (n, sum) c -> (n + String.length c, adler sum c))
              (0, (1, 0))
          in
          Response.text
            (Printf.sprintf "received %d bytes as an Eio flow, adler %04x%04x\n"
               n b a))
  | "/r2" ->
      let n = int_of_string (q "n") in
      let r2 = W.R2.of_env env "BUCKET"
      and key = "ocaml-cloudflare-test/eio-flow" in
      W.R2.put_stream ~length:(float n) r2 key (F.to_stream (pattern n));
      let result =
        match W.R2.get_stream r2 key with
        | None -> "not found"
        | Some (_, s) ->
            let bytes, sum =
              read_flow (F.of_stream s)
                (fun (k, sum) c -> (k + String.length c, adler sum c))
                (0, (1, 0))
            in
            let expected =
              adler (1, 0) (String.init n (fun i -> Char.chr (i mod 251)))
            in
            Printf.sprintf "%d bytes, %s" bytes
              (if bytes = n && sum = expected then "OK" else "MISMATCH")
      in
      W.R2.delete r2 key;
      Response.text
        (Printf.sprintf "R2 through Eio flows, %d bytes: %s\n" n result)
  | "/socket" ->
      let flow = F.of_socket (W.Socket.connect ("127.0.0.1:" ^ q "port")) in
      let msg = "through an Eio flow" in
      let buf = F.new_buffer (String.length msg) in
      String.iteri (Cstruct.set_char buf) msg;
      Eio.Flow.write flow [ buf ];
      Eio.Flow.shutdown flow `Send;
      Response.text
        (Printf.sprintf "socket flow: %S\n"
           (String.concat "" (List.rev (read_flow flow (fun l c -> c :: l) []))))
  | _ -> Response.text ~status:404 "not found\n"

let () = W.run ~fetch ()
