open Js_of_ocaml
open Js_of_ocaml_lwt

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)
let absent v = Js.Unsafe.equals v Js.null

let call q meth args =
  Lwt.catch
    (fun () -> Lwt.map ignore (Promise.to_lwt (Promise.of_any (Js.Unsafe.meth_call q meth args))))
    (function
      | Promise.Rejected e ->
          let m = Js.Unsafe.get (Promise.error_to_any e) "message" in
          Lwt.fail
            (Cloudflare_lwt.Error (Cloudflare_runtime.Runtime (if absent m then "Queue binding call failed" else Js.to_string m)))
      | e -> Lwt.fail e)

let json_global = Js.Unsafe.get Js.Unsafe.global "JSON"

let js_of_json j =
  match Jsont_bytesrw.encode_string Jsont.json j with
  | Ok s -> Js.Unsafe.meth_call json_global "parse" [| Js.Unsafe.inject (Js.string s) |]
  | Error e -> invalid_arg e

let bytes s = Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string s))

(* (body, contentType) of a message *)
let encode : [ Cloudflare_queues.payload | `Bytes of string ] -> Js.Unsafe.any * string = function
  | `Text s -> (Js.Unsafe.inject (Js.string s), "text")
  | `Json j -> (js_of_json j, "json")
  | `Bytes s -> (bytes s, "bytes")

let options ?delay_seconds content_type =
  Js.Unsafe.obj
    (Array.of_list
       (List.filter_map Fun.id
          [ Option.map (fun ct -> ("contentType", Js.Unsafe.inject (Js.string ct))) content_type;
            Option.map (fun d -> ("delaySeconds", Js.Unsafe.inject d)) delay_seconds ]))

let send_any ?delay_seconds q p =
  let body, ct = encode p in
  call q "send" [| body; options ?delay_seconds (Some ct) |]

let send ?delay_seconds q (p : Cloudflare_queues.payload) = send_any ?delay_seconds q (p :> [ Cloudflare_queues.payload | `Bytes of string ])
let send_bytes ?delay_seconds q s = send_any ?delay_seconds q (`Bytes s)

let send_batch ?delay_seconds q ps =
  let msgs =
    List.map
      (fun p ->
        let body, ct = encode (p :> [ Cloudflare_queues.payload | `Bytes of string ]) in
        Js.Unsafe.obj [| ("body", body); ("contentType", Js.Unsafe.inject (Js.string ct)) |])
      ps
  in
  call q "sendBatch" [| Js.Unsafe.inject (Js.array (Array.of_list msgs)); options ?delay_seconds None |]

let json_of_js v =
  match Jsont_bytesrw.decode_string Jsont.json (Js.to_string (Js.Unsafe.meth_call json_global "stringify" [| v |])) with
  | Ok j -> j
  | Error e -> failwith e

let body_of_js (v : Js.Unsafe.any) : Cloudflare_queues.body =
  if Js.to_string (Js.typeof v) = "string" then `Text (Js.to_string (Js.Unsafe.coerce v))
  else if Js.instanceof v (Js.Unsafe.get Js.Unsafe.global "ArrayBuffer") then
    `Bytes (Typed_array.String.of_arrayBuffer (Js.Unsafe.coerce v))
  else if Js.instanceof v (Js.Unsafe.get Js.Unsafe.global "Uint8Array") then
    `Bytes (Typed_array.String.of_uint8Array (Js.Unsafe.coerce v))
  else `Json (json_of_js v)
