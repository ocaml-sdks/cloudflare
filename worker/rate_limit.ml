open Js_of_ocaml
module J = Cloudflare_js

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)

let limit ?delta rl key =
  let options =
    J.obj
      [
        ("key", Some (J.js_str key));
        ("delta", Option.map (fun d -> Js.Unsafe.inject d) delta);
      ]
  in
  Lwt.map
    (fun o -> J.bool (Js.Unsafe.get o "success"))
    (J.call ~what:"rate limit" rl "limit" [| options |])
