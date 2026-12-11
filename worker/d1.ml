open Js_of_ocaml
module Io = Cloudflare_lwt.Io

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)

(* [p ()] may raise synchronously (e.g. [prepare] on some errors): a
   failed Lwt thread too. *)
let await f p =
  Lwt.map f
    (Lwt.bind
       (Lwt.wrap (fun () -> Cloudflare_js.sync ~what:"D1 binding call" p))
       (Cloudflare_js.await ~what:"D1 binding call"))

let js_of_param : Cloudflare_d1.param -> Js.Unsafe.any = function
  | Null -> Js.Unsafe.inject Js.null
  | Int i -> Js.Unsafe.inject (Js.number_of_float (float_of_int i))
  | Float f -> Js.Unsafe.inject (Js.number_of_float f)
  | Text s -> Js.Unsafe.inject (Js.string s)
  | Bool b -> Js.Unsafe.inject (Js.number_of_float (if b then 1. else 0.))

let statement db sql params =
  let s = Cloudflare_js.meth_call db "prepare" [| Cloudflare_js.js_str sql |] in
  if params = [] then s
  else
    Cloudflare_js.meth_call s "bind"
      (Array.of_list (List.map js_of_param params))

(* Results are plain JS objects: through JSON, decoded with the codec. *)
let decode codec v = Cloudflare_js.decode ~what:"D1 result" codec v

let all ?(params = []) db row sql =
  await
    (fun r ->
      decode
        (Cloudflare_runtime.lenient [] (Jsont.list row))
        (Js.Unsafe.get r "results"))
    (fun () -> Cloudflare_js.meth_call (statement db sql params) "all" [||])

let first ?(params = []) db row sql =
  await
    (fun r -> Cloudflare_js.opt (decode row) r)
    (fun () -> Cloudflare_js.meth_call (statement db sql params) "first" [||])

let run ?(params = []) db sql =
  await
    (fun r -> decode Cloudflare_d1.meta_jsont (Js.Unsafe.get r "meta"))
    (fun () -> Cloudflare_js.meth_call (statement db sql params) "run" [||])

let batch db = function
  | [] -> Lwt.return []
  | stmts ->
      await
        (fun r ->
          List.map
            (fun x -> decode Cloudflare_d1.meta_jsont (Js.Unsafe.get x "meta"))
            (Cloudflare_js.list r))
        (fun () ->
          let arr =
            Js.array
              (Array.of_list
                 (List.map (fun (sql, params) -> statement db sql params) stmts))
          in
          Cloudflare_js.meth_call db "batch" [| Js.Unsafe.inject arr |])
