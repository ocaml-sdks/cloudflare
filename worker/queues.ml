open Js_of_ocaml
module Io = Cloudflare_lwt.Io

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)

let call q meth args =
  Lwt.map ignore (Cloudflare_js.call ~what:"Queue binding call" q meth args)

let js_of_json = Cloudflare_js.of_json
let bytes = Cloudflare_js.bytes

(* (body, contentType) of a message *)
let encode :
    [ Cloudflare_queues.payload | `Bytes of string ] -> Js.Unsafe.any * string =
  function
  | `Text s -> (Js.Unsafe.inject (Js.string s), "text")
  | `Json j -> (js_of_json j, "json")
  | `Bytes s -> (bytes s, "bytes")

let options ?delay_seconds content_type =
  Js.Unsafe.obj
    (Array.of_list
       (List.filter_map Fun.id
          [
            Option.map
              (fun ct -> ("contentType", Js.Unsafe.inject (Js.string ct)))
              content_type;
            Option.map
              (fun d ->
                ( "delaySeconds",
                  Js.Unsafe.inject (Js.number_of_float (float_of_int d)) ))
              delay_seconds;
          ]))

let send_any ?delay_seconds q p =
  Lwt.bind
    (Lwt.wrap (fun () -> encode p))
    (fun (body, ct) ->
      call q "send" [| body; options ?delay_seconds (Some ct) |])

let send ?delay_seconds q (p : Cloudflare_queues.payload) =
  send_any ?delay_seconds q
    (p :> [ Cloudflare_queues.payload | `Bytes of string ])

let send_bytes ?delay_seconds q s = send_any ?delay_seconds q (`Bytes s)

let send_batch ?delay_seconds q = function
  | [] -> Lwt.return ()
  | ps ->
      Lwt.bind
        (Lwt.wrap (fun () ->
             List.map
               (fun p ->
                 let body, ct =
                   encode
                     (p :> [ Cloudflare_queues.payload | `Bytes of string ])
                 in
                 Js.Unsafe.obj
                   [|
                     ("body", body);
                     ("contentType", Js.Unsafe.inject (Js.string ct));
                   |])
               ps))
        (fun msgs ->
          call q "sendBatch"
            [|
              Js.Unsafe.inject (Js.array (Array.of_list msgs));
              options ?delay_seconds None;
            |])

module Ext = Cloudflare_queues.Make_producer (struct
  module Io = Io

  type nonrec t = t

  let send = send
  let send_batch = send_batch
end)

let send_json = Ext.send_json
let send_batch_json = Ext.send_batch_json
let json_of_js = Cloudflare_js.to_json

let is_array_buffer_view v =
  Cloudflare_js.bool
    (Cloudflare_js.meth_call
       (Js.Unsafe.get Js.Unsafe.global "ArrayBuffer")
       "isView" [| v |])

let body_of_js (v : Js.Unsafe.any) : Cloudflare_queues.body =
  if Js.to_string (Js.typeof v) = "string" then
    `Text (Js.to_string (Js.Unsafe.coerce v))
  else if Js.instanceof v (Js.Unsafe.get Js.Unsafe.global "ArrayBuffer") then
    `Bytes (Typed_array.String.of_arrayBuffer (Js.Unsafe.coerce v))
  else if Js.instanceof v (Js.Unsafe.get Js.Unsafe.global "Uint8Array") then
    `Bytes (Typed_array.String.of_uint8Array (Js.Unsafe.coerce v))
  else if is_array_buffer_view v then
    `Bytes
      (Typed_array.String.of_uint8Array
         (Js.Unsafe.new_obj
            (Js.Unsafe.get Js.Unsafe.global "Uint8Array")
            [|
              Js.Unsafe.get v "buffer";
              Js.Unsafe.get v "byteOffset";
              Js.Unsafe.get v "byteLength";
            |]))
  else `Json (json_of_js v)
