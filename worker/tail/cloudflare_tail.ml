open Js_of_ocaml
module J = Cloudflare_js

let handle f =
  Cloudflare_worker.Exports.add "extraHandlers" "tail"
    (Js.Unsafe.inject
       (Js.Unsafe.callback_with_arity 3
          (fun (events : J.any) (env : J.any) (ctx : J.any) ->
            Cloudflare_stream.promise_of_lwt
              (Lwt.catch
                 (fun () ->
                   f
                     (List.map Cloudflare_worker_bindings.Trace_item.of_any
                        (J.list events))
                     env
                     (Cloudflare_worker.Exports.ctx_of_any ctx))
                 (fun e ->
                   ignore
                     (J.meth_call
                        (Js.Unsafe.get Js.Unsafe.global "console")
                        "error"
                        [|
                          J.js_str
                            ("Uncaught exception in tail handler: "
                           ^ Printexc.to_string e);
                        |]);
                   Lwt.fail e)))))
