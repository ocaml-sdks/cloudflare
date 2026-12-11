(* GET /?base=URL: the retry checks with the fetch backend. *)
open Cloudflare_worker

(* Js.float_of_number: a JS number is not an OCaml float under wasm_of_ocaml. *)
let now () =
  Js_of_ocaml.Js.float_of_number
    (Js_of_ocaml.Js.Unsafe.fun_call
       (Js_of_ocaml.Js.Unsafe.js_expr "Date.now")
       [||])
  /. 1000.

let fetch req _env _ctx =
  match Request.query req "base" with
  | Some base_url ->
      Lwt.map Response.text
        (Check.run ~now ~sleep:Js_of_ocaml_lwt.Lwt_js.sleep ~base_url)
  | None -> Lwt.return (Response.text ~status:400 "need ?base=\n")

let () = run ~fetch ()
