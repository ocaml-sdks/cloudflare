open Js_of_ocaml
module J = Cloudflare_js

module Io = Cloudflare_lwt.Io

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)
let call ai model input = J.call ~what:("AI model " ^ model) ai "run" [| J.js_str model; input |]

let run ai (m : _ Cloudflare_ai.Model.t) x =
  let name = Cloudflare_ai.Model.name m in
  Lwt.bind (Lwt.wrap (fun () -> J.encode (Cloudflare_ai.Model.input m) x)) @@ fun input ->
  Lwt.map (J.decode ~what:("output of " ^ name) (Cloudflare_ai.Model.output m)) (call ai name input)

let run_json ai model input = Lwt.map J.to_json (call ai model (J.of_json input))

(* Binary outputs come as a ReadableStream, a Uint8Array or an ArrayBuffer. *)
let run_bytes ai model input =
  Lwt.bind (call ai model (J.of_json input)) @@ fun r ->
  let global k = Js.Unsafe.get Js.Unsafe.global k in
  if Js.instanceof r (global "ReadableStream") then Cloudflare_stream.to_string (Cloudflare_stream.of_any r)
  else if Js.instanceof r (global "Uint8Array") then Lwt.return (Typed_array.String.of_uint8Array (Js.Unsafe.coerce r))
  else if Js.instanceof r (global "ArrayBuffer") then Lwt.return (J.bytes_of_buffer r)
  else Lwt.fail (J.error (Printf.sprintf "AI model %s: the output is not binary" model))

let stream_text ai model input =
  Lwt.bind (call ai model (J.of_json (Cloudflare_ai.Text_stream.input input))) @@ fun r ->
  let p = Cloudflare_ai.Text_stream.parser () in
  Lwt.return
    (Lwt_stream.flatten
       (Lwt_stream.map (Cloudflare_ai.Text_stream.feed p) (Cloudflare_stream.to_lwt_stream (Cloudflare_stream.of_any r))))
