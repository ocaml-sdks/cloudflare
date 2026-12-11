open Js_of_ocaml
module J = Cloudflare_js

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)

let write_data_point ?indexes ?blobs ?doubles ds =
  let strings = Option.map (fun l -> J.array (List.map J.js_str l)) in
  let point =
    J.obj
      [
        ("indexes", strings indexes);
        ("blobs", strings blobs);
        ( "doubles",
          Option.map
            (fun l ->
              J.array
                (List.map (fun d -> Js.Unsafe.inject (Js.number_of_float d)) l))
            doubles );
      ]
  in
  J.sync ~what:"writeDataPoint" (fun () ->
      ignore (J.meth_call ds "writeDataPoint" [| point |]))
