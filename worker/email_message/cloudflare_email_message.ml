open Js_of_ocaml

type t = Js.Unsafe.any

(* worker/shim/index.js imports the class from cloudflare:email and puts
   it there. *)
let make ~from ~to_ raw =
  let cls = Js.Unsafe.get Js.Unsafe.global "__cloudflare_EmailMessage" in
  if Cloudflare_js.absent cls then
    invalid_arg
      "Cloudflare_email_message.make: not in a Worker bundled by worker-bundle";
  Cloudflare_js.sync ~what:"EmailMessage" (fun () ->
      Js.Unsafe.new_obj cls
        [|
          Cloudflare_js.js_str from;
          Cloudflare_js.js_str to_;
          Cloudflare_js.js_str raw;
        |])

let from m = Cloudflare_js.str (Js.Unsafe.get m "from")
let to_ m = Cloudflare_js.str (Js.Unsafe.get m "to")
let to_any m = m
let of_any m = m
