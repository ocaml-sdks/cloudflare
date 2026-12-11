(* A Worker in direct style with Eio (Cloudflare_worker_eio, eio_js).
   ?base=URL is a sleep_server.py, or https://httpbin.org (its /delay).
   /kv, /r2, /d1        the generic KV, R2 and D1 scenarios
                        (checks/{kv,r2,d1}_check/check.ml) through the
                        bindings, in direct style
   /kv-rest?account=&namespace= (with "Authorization: Bearer ...")
                        the KV scenario through the REST API, from Eio
   /overlap?base=&name= fetch, Eio sleep, fetch, then two fetches in
                        parallel
   /wait?base=          waits on a promise shared by all requests (with a
                        fetch of its own pending), then fetches
   /resolve?base=       fetches, then resolves the shared promise *)

open Js_of_ocaml
open Cloudflare_worker
module W = Cloudflare_worker_eio
module Kv_check = Kv_scenario.Make (W.Kv)
module Kv_rest_check = Kv_scenario.Make (W.Rest.Kv)
module R2_check = R2_scenario.Make (W.R2)
module D1_check = D1_scenario.Make (W.D1)

let fetch_text url =
  let r = W.fetch (Request.make url) in
  Js.to_string (W.await r##text)

(* A response after [ms] milliseconds, as "slept [ms]". *)
let fetch_sleep base ms =
  if String.ends_with ~suffix:"httpbin.org" base then begin
    let r =
      W.fetch
        (Request.make (Printf.sprintf "%s/delay/%g" base (float ms /. 1000.)))
    in
    ignore (W.await r##text);
    Printf.sprintf "slept %d (HTTP %d)" ms (Response.status r)
  end
  else fetch_text (Printf.sprintf "%s/sleep?ms=%d" base ms)

(* Identifies the isolate, to tell requests that share memory. *)
let isolate =
  lazy
    (Printf.sprintf "%06x"
       (int_of_float
          (Js.float_of_number
             (Js.Unsafe.fun_call (Js.Unsafe.js_expr "Math.random") [||])
          *. 16777216.)))

let now () =
  Js.float_of_number (Js.Unsafe.fun_call (Js.Unsafe.js_expr "Date.now") [||])

(* RPC methods of the Worker, called through its binding to itself. *)
let greet = Cloudflare_rpc.Method.v "greet" Jsont.string Jsont.string
let fail = Cloudflare_rpc.Method.v "fail" Jsont.string Jsont.string

let methods =
  [
    W.Rpc.implement greet (fun _ name ->
        Js_of_ocaml_eio.Eio_js.sleep 0.01;
        "hello " ^ name);
    W.Rpc.implement fail (fun _ msg -> failwith msg);
  ]

(* Adler-32 (in two ints), for streamed bodies. *)
let adler (a, b) s =
  let a = ref a and b = ref b in
  String.iter
    (fun c ->
      a := (!a + Char.code c) mod 65521;
      b := (!b + !a) mod 65521)
    s;
  (!a, !b)

(* [n] bytes of a fixed pattern, in 64 KiB chunks. *)
let pattern_chunks n =
  let pos = ref 0 in
  fun () ->
    if !pos >= n then None
    else
      let len = min 65536 (n - !pos) and start = !pos in
      pos := !pos + len;
      Some (String.init len (fun i -> Char.chr ((start + i) mod 251)))

let pattern_sum n = adler (1, 0) (String.init n (fun i -> Char.chr (i mod 251)))

let error_message f =
  match f () with
  | _ -> "no error"
  | exception Cloudflare_runtime.Error (Runtime msg) ->
      "Cloudflare_runtime.Error: " ^ msg
  | exception e -> "other: " ^ Printexc.to_string e

let text_input =
  Cloudflare_ai.Text_generation.input ~max_tokens:24 ~seed:1
    [ { role = "user"; content = "Count from 1 to 5." } ]

let llm = "@cf/ibm-granite/granite-4.0-h-micro"

let collect next =
  let rec loop acc n =
    match next () with
    | None -> (String.concat "" (List.rev acc), n)
    | Some c -> loop (c :: acc) (n + 1)
  in
  loop [] 0

(* Shared by all requests. *)
let shared = ref (Eio.Promise.create ())

let fetch req env _ctx =
  let q k = Option.value ~default:"" (Request.query req k) in
  let fetch_text_sleep ms = fetch_sleep (q "base") ms in
  match Request.path req with
  | "/kv" -> Response.text (Kv_check.run (W.Kv.of_env env "KV"))
  | "/r2" -> Response.text (R2_check.run (W.R2.of_env env "BUCKET"))
  | "/d1" -> Response.text (D1_check.run (W.D1.of_env env "DB"))
  | "/kv-rest" -> (
      match Request.header req "authorization" with
      | Some a when String.starts_with ~prefix:"Bearer " a ->
          let auth =
            Cloudflare_runtime.Token (String.sub a 7 (String.length a - 7))
          in
          Response.text
            (Kv_rest_check.run
               (W.Rest.Kv.v ~account_id:(q "account")
                  ~namespace_id:(q "namespace")
                  (Cloudflare_lwt.Client.make auth)))
      | _ -> Response.text ~status:400 "need a Bearer token\n")
  | "/overlap" ->
      let t0 = now () in
      let a = fetch_text_sleep 300 in
      Js_of_ocaml_eio.Eio_js.sleep 0.1;
      let b = fetch_text_sleep 200 in
      let c, d =
        Eio.Fiber.pair
          (fun () -> fetch_text_sleep 250)
          (fun () -> fetch_text_sleep 150)
      in
      Response.text
        (Printf.sprintf "%s: %s; %s; %s | %s (%.0f ms)\n" (q "name") a b c d
           (now () -. t0))
  | "/wait" ->
      (* At most 4 s: on the edge, the resolver may be in another isolate. *)
      let p, _ = !shared in
      let woken, own =
        Eio.Fiber.pair
          (fun () ->
            Eio.Fiber.first
              (fun () ->
                let v = Eio.Promise.await p in
                Printf.sprintf "got %S, then fetched %S" v
                  (fetch_text_sleep 300))
              (fun () ->
                Js_of_ocaml_eio.Eio_js.sleep 4.;
                "not woken within 4 s"))
          (fun () -> fetch_text_sleep 1500)
      in
      Response.text
        (Printf.sprintf "waiter (isolate %s): %s (own fetch: %S)\n"
           (Lazy.force isolate) woken own)
  | "/resolve" ->
      let t = fetch_text_sleep 100 in
      let _, r = !shared in
      shared := Eio.Promise.create ();
      Eio.Promise.resolve r t;
      Response.text
        (Printf.sprintf "resolver (isolate %s): resolved\n" (Lazy.force isolate))
  | "/stream" ->
      let i = ref 0 in
      W.Response.stream
        (W.Stream.of_chunks (fun () ->
             incr i;
             if !i > 5 then None
             else (
               Js_of_ocaml_eio.Eio_js.sleep 0.05;
               Some (Printf.sprintf "chunk %d\n" !i))))
  | "/upload" -> (
      match W.Request.body_stream req with
      | None -> Response.text "no body\n"
      | Some s ->
          let n, (a, b) =
            W.Stream.fold
              (fun (n, sum) c -> (n + String.length c, adler sum c))
              (0, (1, 0))
              s
          in
          Response.text
            (Printf.sprintf "received %d bytes, adler %04x%04x\n" n b a))
  | "/r2-stream" ->
      let r2 = W.R2.of_env env "BUCKET"
      and key =
        Printf.sprintf "ocaml-cloudflare-test/eio-stream/%d"
          (int_of_float (now ()))
      in
      let n = 1 lsl 20 in
      W.R2.put_stream ~length:(float n) r2 key
        (W.Stream.of_chunks (pattern_chunks n));
      let result =
        match W.R2.get_stream r2 key with
        | None -> "not found"
        | Some (info, s) ->
            let bytes, chunks, sum =
              W.Stream.fold
                (fun (k, c, sum) x -> (k + String.length x, c + 1, adler sum x))
                (0, 0, (1, 0))
                s
            in
            Printf.sprintf "%d bytes in %d chunks (size %.0f): %s" bytes chunks
              info.size
              (if bytes = n && sum = pattern_sum n then "OK" else "MISMATCH")
      in
      W.R2.delete r2 key;
      Response.text ("R2 stream, 1 MiB: " ^ result ^ "\n")
  | "/r2-rest-stream" ->
      (* R2's REST streams in direct style, against a local server (?base=):
         an upload from a JS stream, then a download as one. *)
      let client =
        Cloudflare_lwt.Client.make ~base_url:(q "base")
          (Cloudflare_runtime.Token "unused")
      in
      let r2 = W.Rest.R2.v ~account_id:"acc" ~bucket:"b" client in
      let chunks = ref [ "abc"; "defg" ] in
      let body =
        W.Stream.of_chunks (fun () ->
            match !chunks with
            | c :: rest ->
                chunks := rest;
                Some c
            | [] -> None)
      in
      W.Rest.R2.put_stream ~length:7 r2 "key" body;
      let got =
        match W.Rest.R2.get_stream r2 "key" with
        | Some (_, s) ->
            Printf.sprintf "%d bytes" (String.length (W.Stream.to_string s))
        | None -> "none"
      in
      Response.text (Printf.sprintf "put_stream: ok; get_stream: %s\n" got)
  | "/cache" ->
      let c = W.Cache.open_ "ocaml-cloudflare-eio" in
      let key = Request.make "https://cache.example/eio" in
      ignore (W.Cache.delete c key);
      W.Cache.put c key
        (Response.text
           ~headers:[ ("Cache-Control", "max-age=60") ]
           "cached body");
      let hit = Option.map W.Response.body (W.Cache.match_ c key) in
      let deleted = W.Cache.delete c key in
      let after = W.Cache.match_ c key in
      Response.text
        (Printf.sprintf "cache: %s; delete %b; then %s\n"
           (match hit with
           | Some b -> Printf.sprintf "hit %S" b
           | None -> "miss")
           deleted
           (if after = None then "miss" else "hit?"))
  | "/rpc" ->
      let self = W.Service.of_env env "SELF" in
      let g = W.Service.call self greet "Eio" in
      let e =
        error_message (fun () ->
            W.Service.call self fail "raised by the method")
      in
      let f =
        W.Response.body
          (W.Service.fetch self (Request.make "https://self/hello"))
      in
      Response.text
        (Printf.sprintf
           "rpc greet: %S; fail: %s; fetch through the binding: %S\n" g e f)
  | "/hello" -> Response.text "hello through the binding"
  | "/ws" ->
      let client, server = W.Websocket.pair () in
      W.Websocket.accept server;
      W.Websocket.on_message server (fun m ->
          Js_of_ocaml_eio.Eio_js.sleep 0.01;
          match m with
          | Text t -> W.Websocket.send server (Text ("echo: " ^ t))
          | Binary b -> W.Websocket.send server (Binary b));
      W.Websocket.on_close server (fun _ -> W.Websocket.close server);
      W.Response.websocket client
  | "/ws-client" ->
      let self = W.Service.of_env env "SELF" in
      let ws =
        W.Websocket.connect ~fetch:(W.Service.fetch self) "https://self/ws"
      in
      let got, set = Eio.Promise.create () in
      W.Websocket.on_message ws (fun m ->
          match m with
          | Text t -> ignore (Eio.Promise.try_resolve set t)
          | Binary _ -> ());
      W.Websocket.send ws (Text "hi from Eio");
      let reply = Eio.Promise.await got in
      W.Websocket.close ws;
      Response.text
        (Printf.sprintf "WebSocket client: sent %S, got %S\n" "hi from Eio"
           reply)
  | "/ai-stream" ->
      let text, pieces =
        collect (fst (W.Ai.stream_text (W.Ai.of_env env "AI") llm text_input))
      in
      Response.text
        (Printf.sprintf "AI binding, streamed in %d pieces: %S\n" pieces text)
  | "/ai-rest-stream" -> (
      match Request.header req "authorization" with
      | Some a when String.starts_with ~prefix:"Bearer " a ->
          let auth =
            Cloudflare_runtime.Token (String.sub a 7 (String.length a - 7))
          in
          let ai =
            W.Rest.Ai.v ~account_id:(q "account")
              (Cloudflare_lwt.Client.make auth)
          in
          let text, pieces =
            collect (fst (W.Rest.Ai.stream_text ai llm text_input))
          in
          Response.text
            (Printf.sprintf "AI over REST, streamed in %d pieces: %S\n" pieces
               text)
      | _ -> Response.text ~status:400 "need a Bearer token\n")
  | "/socket" ->
      let s = W.Socket.connect ("127.0.0.1:" ^ q "port") in
      let info = W.Socket.opened s in
      W.Socket.write s "hello";
      let first = W.Socket.read s in
      W.Socket.close_write s;
      let rest = W.Socket.read_all s in
      W.Socket.closed s;
      Response.text
        (Printf.sprintf "socket to %s: read %S, then after close_write %S\n"
           (Option.value ~default:"?" info.remote_address)
           (Option.value ~default:"" first)
           rest)
  | "/r2-object" ->
      let r2 = W.R2.of_env env "BUCKET"
      and key =
        Printf.sprintf "ocaml-cloudflare-test/eio-object/%d"
          (int_of_float (now ()))
      in
      let meta =
        W.R2.http_metadata ~content_type:"text/plain"
          ~cache_control:"max-age=60" ()
      in
      let o =
        Option.get
          (W.R2.put_object ~http_metadata:meta
             ~checksum:(Md5 "5d41402abc4b2a76b9719d911017c592") r2 key "hello")
      in
      let bad_sum =
        error_message (fun () ->
            W.R2.put_object ~checksum:(Md5 "00000000000000000000000000000000")
              r2 (key ^ "-bad") "hello")
      in
      let range =
        match
          W.R2.get_object
            ~range:(Bytes { offset = 1.; length = Some 3. })
            r2 key
        with
        | Body (_, b) -> b
        | _ -> "?"
      in
      let cond =
        match
          W.R2.get_object
            ~only_if:(W.R2.conditional ~etag_does_not_match:o.etag ())
            r2 key
        with
        | Precondition_failed _ -> "precondition failed"
        | Body _ -> "body?"
        | Missing -> "missing?"
      in
      let create_only =
        W.R2.put_object
          ~only_if:(W.R2.conditional ~etag_does_not_match:"*" ())
          r2 key "again"
      in
      let h = Option.get (W.R2.head_object r2 key) in
      W.R2.delete r2 key;
      Response.text
        (Printf.sprintf
           "r2 object: md5 %s, type %s, cache %s; wrong checksum: %s; range \
            1+3: %S; if-none-match etag: %s; create-only on existing: %s; head \
            size %.0f\n"
           (Option.value ~default:"-" o.checksums.md5)
           (Option.value ~default:"-" h.http_metadata.content_type)
           (Option.value ~default:"-" h.http_metadata.cache_control)
           (if String.starts_with ~prefix:"Cloudflare_runtime.Error" bad_sum
            then "rejected"
            else bad_sum)
           range cond
           (if create_only = None then "not stored" else "stored?")
           h.size)
  | "/r2-multipart" ->
      let r2 = W.R2.of_env env "BUCKET"
      and key =
        Printf.sprintf "ocaml-cloudflare-test/eio-multipart/%d"
          (int_of_float (now ()))
      in
      let u = W.R2.Multipart.create r2 key in
      let part1 = String.make (5 * 1024 * 1024) 'a' in
      let p1 = W.R2.Multipart.upload_part u 1 part1 in
      let p2 = W.R2.Multipart.upload_part u 2 "the end" in
      let o = W.R2.Multipart.complete u [ p1; p2 ] in
      let tail =
        match W.R2.get_object ~range:(Suffix 7.) r2 key with
        | Body (_, b) -> b
        | _ -> "?"
      in
      let u2 = W.R2.Multipart.create r2 (key ^ "-aborted") in
      ignore (W.R2.Multipart.upload_part u2 1 "x");
      W.R2.Multipart.abort u2;
      let aborted = W.R2.head_object r2 (key ^ "-aborted") = None in
      W.R2.delete r2 key;
      Response.text
        (Printf.sprintf
           "r2 multipart: %.0f bytes in 2 parts, last 7 bytes %S; aborted \
            upload left nothing: %b\n"
           o.size tail aborted)
  | "/boom" -> failwith "boom"
  | _ -> Response.text ~status:404 "not found\n"

let () = W.run ~fetch ~methods ()
