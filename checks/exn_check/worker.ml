(* How OCaml exceptions that escape into JavaScript look from workerd.
   /stream      a response stream whose producer raises after one chunk
   /raw         a raw JS callback (outside Cloudflare_worker) that raises
   scheduled    the scheduled handler raises *)
open Cloudflare_worker
open Js_of_ocaml

exception Custom of string * int

let fetch req _env _ctx =
  match Request.path req with
  | "/stream" ->
      let n = ref 0 in
      Lwt.return
        (Response.stream
           (Cloudflare_stream.of_chunks (fun () ->
                incr n;
                if !n = 1 then Lwt.return (Some "first chunk\n")
                else raise (Custom ("producer failed", 42)))))
  | "/raw" ->
      let cb =
        Js.wrap_callback (fun () -> raise (Custom ("raw callback", 7)))
      in
      (* Call it from JS and report what JS caught. *)
      let report =
        Js.Unsafe.fun_call
          (Js.Unsafe.js_expr
             "(function (f) { try { f(); return 'no exception'; } catch (e) { \
              return 'typeof ' + typeof e + ', instanceof Error: ' + (e \
              instanceof Error) + ', String(e): ' + String(e) + ', message: ' \
              + (e && e.message); } })")
          [| Js.Unsafe.inject cb |]
      in
      Lwt.return (Response.text (Js.to_string report ^ "\n"))
  | _ -> Lwt.return (Response.text "ok\n")

let scheduled _ev _env _ctx = Lwt.fail (Custom ("scheduled failed", 3))
let () = run ~fetch ~scheduled ()
