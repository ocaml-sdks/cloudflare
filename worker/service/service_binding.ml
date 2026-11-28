open Js_of_ocaml

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)

let fetch s (r : Cloudflare_worker.request) : Cloudflare_worker.response Lwt.t =
  Lwt.map Js.Unsafe.coerce (Cloudflare_js.call ~what:"service binding fetch" s "fetch" [| Js.Unsafe.inject r |])

let call = Cloudflare_rpc.call
let call_js = Cloudflare_rpc.call_js
let to_any s = s
let of_any s = s
