open Js_of_ocaml
module J = Cloudflare_js

let handle f =
  Cloudflare_worker.Exports.add "extraHandlers" "email"
    (Js.Unsafe.inject
       (Js.Unsafe.callback_with_arity 3
          (fun (msg : J.any) (env : J.any) (ctx : J.any) ->
            Cloudflare_stream.promise_of_lwt
              (Lwt.catch
                 (fun () ->
                   f
                     (Cloudflare_worker_bindings.Incoming_email.of_any msg)
                     env
                     (Cloudflare_worker.Exports.ctx_of_any ctx))
                 (fun e ->
                   ignore
                     (J.meth_call
                        (Js.Unsafe.get Js.Unsafe.global "console")
                        "error"
                        [|
                          J.js_str
                            ("Uncaught exception in email handler: "
                           ^ Printexc.to_string e);
                        |]);
                   Lwt.fail e)))))

let js_headers m = Cloudflare_worker_bindings.Incoming_email.headers m

let header m name =
  J.opt J.str (J.meth_call (js_headers m) "get" [| J.js_str name |])

let headers m =
  let entries = J.meth_call (js_headers m) "entries" [||] in
  List.map
    (fun pair ->
      match J.list pair with
      | [ k; v ] -> (J.str k, J.str v)
      | _ -> assert false)
    (J.list
       (Js.Unsafe.fun_call
          (Js.Unsafe.get (Js.Unsafe.get Js.Unsafe.global "Array") "from")
          [| entries |]))

let raw_string m =
  Cloudflare_stream.to_string (Cloudflare_worker_bindings.Incoming_email.raw m)

(* Cloudflare's edge gives no message id for a forward (checked on
   2026-11-29), contrary to the runtime's type declarations, so the result
   is None there; local workerd gives one. *)
let forward ?headers m rcpt =
  Lwt.bind
    (Lwt.wrap (fun () ->
         Option.map
           (fun l ->
             J.sync ~what:"Email headers" (fun () ->
                 let h =
                   Js.Unsafe.new_obj
                     (Js.Unsafe.get Js.Unsafe.global "Headers")
                     [||]
                 in
                 List.iter
                   (fun (k, v) ->
                     ignore
                       (J.meth_call h "append" [| J.js_str k; J.js_str v |]))
                   l;
                 h))
           headers))
    (fun headers ->
      Cloudflare_worker_bindings.Incoming_email.forward ?headers m rcpt)
