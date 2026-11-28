(* A Worker in direct style with Eio (Cloudflare_worker_eio, eio_js).
   ?base=URL is a sleep_server.py, or https://httpbin.org (its /delay).
   /kv, /r2, /d1        the generic KV, R2 and D1 scenarios
                        (examples/{kv,r2,d1}_check/check.ml) through the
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
    let r = W.fetch (Request.make (Printf.sprintf "%s/delay/%g" base (float ms /. 1000.))) in
    ignore (W.await r##text);
    Printf.sprintf "slept %d (HTTP %d)" ms (Response.status r)
  end
  else fetch_text (Printf.sprintf "%s/sleep?ms=%d" base ms)

(* Identifies the isolate, to tell requests that share memory. *)
let isolate =
  lazy (Printf.sprintf "%06x" (int_of_float (Js.float_of_number (Js.Unsafe.fun_call (Js.Unsafe.js_expr "Math.random") [||]) *. 16777216.)))

let now () = Js.float_of_number (Js.Unsafe.fun_call (Js.Unsafe.js_expr "Date.now") [||])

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
          let auth = Cloudflare_runtime.Token (String.sub a 7 (String.length a - 7)) in
          Response.text (Kv_rest_check.run (W.Rest.Kv.v ~auth ~account_id:(q "account") ~namespace_id:(q "namespace") ()))
      | _ -> Response.text ~status:400 "need a Bearer token\n")
  | "/overlap" ->
      let t0 = now () in
      let a = fetch_text_sleep (300) in
      Js_of_ocaml_eio.Eio_js.sleep 0.1;
      let b = fetch_text_sleep (200) in
      let c, d = Eio.Fiber.pair (fun () -> fetch_text_sleep (250)) (fun () -> fetch_text_sleep (150)) in
      Response.text (Printf.sprintf "%s: %s; %s; %s | %s (%.0f ms)\n" (q "name") a b c d (now () -. t0))
  | "/wait" ->
      (* At most 4 s: on the edge, the resolver may be in another isolate. *)
      let p, _ = !shared in
      let woken, own =
        Eio.Fiber.pair
          (fun () ->
            Eio.Fiber.first
              (fun () ->
                let v = Eio.Promise.await p in
                Printf.sprintf "got %S, then fetched %S" v (fetch_text_sleep 300))
              (fun () ->
                Js_of_ocaml_eio.Eio_js.sleep 4.;
                "not woken within 4 s"))
          (fun () -> fetch_text_sleep 1500)
      in
      Response.text (Printf.sprintf "waiter (isolate %s): %s (own fetch: %S)\n" (Lazy.force isolate) woken own)
  | "/resolve" ->
      let t = fetch_text_sleep (100) in
      let _, r = !shared in
      shared := Eio.Promise.create ();
      Eio.Promise.resolve r t;
      Response.text (Printf.sprintf "resolver (isolate %s): resolved\n" (Lazy.force isolate))
  | "/boom" -> failwith "boom"
  | _ -> Response.text ~status:404 "not found\n"

let () = W.run ~fetch ()
