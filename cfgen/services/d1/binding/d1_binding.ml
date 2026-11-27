open Js_of_ocaml
open Js_of_ocaml_lwt

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)
let absent v = Js.Unsafe.equals v Js.null

let await f p =
  Lwt.catch
    (fun () -> Lwt.map f (Promise.to_lwt (Promise.of_any p)))
    (function
      | Promise.Rejected e ->
          let m = Js.Unsafe.get (Promise.error_to_any e) "message" in
          Lwt.fail
            (Cloudflare_lwt.Error (Cloudflare_runtime.Runtime (if absent m then "D1 binding call failed" else Js.to_string m)))
      | e -> Lwt.fail e)

let js_of_param : Cloudflare_d1.param -> Js.Unsafe.any = function
  | Null -> Js.Unsafe.inject Js.null
  | Int i -> Js.Unsafe.inject i
  | Float f -> Js.Unsafe.inject (Js.number_of_float f)
  | Text s -> Js.Unsafe.inject (Js.string s)
  | Bool b -> Js.Unsafe.inject (if b then 1 else 0)

let statement db sql params =
  let s = Js.Unsafe.meth_call db "prepare" [| Js.Unsafe.inject (Js.string sql) |] in
  if params = [] then s else Js.Unsafe.meth_call s "bind" (Array.of_list (List.map js_of_param params))

(* Results are plain JS objects: through JSON, decoded with the codec. *)
let json_global = Js.Unsafe.get Js.Unsafe.global "JSON"
let to_json_string v = Js.to_string (Js.Unsafe.meth_call json_global "stringify" [| v |])

let decode codec v =
  match Jsont_bytesrw.decode_string codec (to_json_string v) with
  | Ok x -> x
  | Error e -> raise (Cloudflare_lwt.Error (Cloudflare_runtime.Runtime ("D1 result: " ^ e)))

let all ?(params = []) db row sql =
  await (fun r -> decode (Jsont.list row) (Js.Unsafe.get r "results")) (Js.Unsafe.meth_call (statement db sql params) "all" [||])

let first ?params db row sql = Lwt.map (function r :: _ -> Some r | [] -> None) (all ?params db row sql)

let run ?(params = []) db sql =
  await (fun r -> decode Cloudflare_d1.meta_jsont (Js.Unsafe.get r "meta")) (Js.Unsafe.meth_call (statement db sql params) "run" [||])

let batch db stmts =
  let arr = Js.array (Array.of_list (List.map (fun (sql, params) -> statement db sql params) stmts)) in
  await
    (fun r ->
      List.map (fun x -> decode Cloudflare_d1.meta_jsont (Js.Unsafe.get x "meta")) (Array.to_list (Js.to_array (Js.Unsafe.coerce r))))
    (Js.Unsafe.meth_call db "batch" [| Js.Unsafe.inject arr |])
