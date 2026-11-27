(* Spike: a Cloudflare Worker written in OCaml, compiled with wasm_of_ocaml. *)
open Js_of_ocaml

(* ---- Minimal hand-written bindings (what a generator would produce) ---- *)

module Kv = struct
  class type namespace = object
    method get : Js.js_string Js.t -> Js.js_string Js.t Js.opt Promise.t Js.meth
    method put : Js.js_string Js.t -> Js.js_string Js.t -> unit Promise.t Js.meth
  end
end

class type env = object
  method _KV : Kv.namespace Js.t Js.readonly_prop
  method _GREETING : Js.js_string Js.t Js.optdef Js.readonly_prop
end

module Js_url = struct
  class type search_params = object
    method get : Js.js_string Js.t -> Js.js_string Js.t Js.opt Js.meth
  end

  class type t = object
    method pathname : Js.js_string Js.t Js.readonly_prop
    method searchParams : search_params Js.t Js.readonly_prop
  end

  let make : (Js.js_string Js.t -> t Js.t) Js.constr = Js.Unsafe.global##._URL
end

class type execution_context = object
  method waitUntil : unit Promise.t -> unit Js.meth
end

let text ?(status = 200) s =
  let init = Fetch.empty_response_init () in
  init##.status := status;
  new%js Fetch.response_with_init (Js.Unsafe.inject (Js.string s)) init

(* ---- Things we want to check ---- *)

type _ Effect.t += Ask : int Effect.t

let run_effect () =
  Effect.Deep.match_with
    (fun () -> Effect.perform Ask + 1)
    ()
    { retc = (fun x -> x)
    ; exnc = raise
    ; effc =
        (fun (type a) (e : a Effect.t) ->
          match e with
          | Ask ->
              Some (fun (k : (a, _) Effect.Deep.continuation) ->
                  Effect.Deep.continue k 41)
          | _ -> None)
    }

(* Performed once at module initialisation, i.e. outside any JS callback. *)
let effect_at_init =
  match run_effect () with
  | n -> Printf.sprintf "ok (%d)" n
  | exception e -> "failed: " ^ Printexc.to_string e

(* Probe: may Wasm be compiled from bytes at runtime? *)
let compile_from_bytes () =
  let bytes =
    Js.Unsafe.new_obj Js.Unsafe.global##._Uint8Array
      [| Js.Unsafe.inject (Js.array [| 0; 97; 115; 109; 1; 0; 0; 0 |]) |]
  in
  match
    Js.Unsafe.new_obj Js.Unsafe.global##._WebAssembly##._Module
      [| Js.Unsafe.inject bytes |]
  with
  | (_ : Js.Unsafe.any) -> "allowed"
  | exception Js_error.Exn e -> "refused: " ^ Js_error.message e

let compile_at_init = compile_from_bytes ()

let handle (req : Fetch.request Js.t) (env : env Js.t)
    (_ctx : execution_context Js.t) : Fetch.response Js.t Promise.t =
  let url = new%js Js_url.make req##.url in
  match Js.to_string url##.pathname with
  | "/" ->
      let greeting =
        Js.Optdef.case env##._GREETING (fun () -> "hello") Js.to_string
      in
      Promise.resolve
        (text
           (Printf.sprintf "%s from OCaml %s (wasm_of_ocaml)\n" greeting
              Sys.ocaml_version))
  | "/effect" ->
      let in_handler =
        match run_effect () with
        | n -> Printf.sprintf "ok (%d)" n
        | exception e -> "failed: " ^ Printexc.to_string e
      in
      Promise.resolve
        (text
           (Printf.sprintf
              "effect at init: %s\neffect in handler: %s\n\
               WebAssembly.Suspending: %b\n"
              effect_at_init in_handler
              (Js.Optdef.test
                 (Js.Unsafe.get Js.Unsafe.global##._WebAssembly
                    (Js.string "Suspending")))))
  | "/kv" ->
      let kv = env##._KV in
      let n =
        Js.Opt.case (url##.searchParams##get (Js.string "v"))
          (fun () -> "default") Js.to_string
      in
      Promise.bind
        (fun () ->
          Promise.map
            (fun v ->
              text
                (Printf.sprintf "KV round-trip: %s\n"
                   (Js.Opt.case v (fun () -> "<missing>") Js.to_string)))
            (kv##get (Js.string "key")))
        (kv##put (Js.string "key") (Js.string n))
  | "/raise" -> failwith "boom"
  | "/compile" ->
      Promise.resolve
        (text
           (Printf.sprintf
              "compile from bytes at init: %s\n\
               compile from bytes in handler: %s\n"
              compile_at_init (compile_from_bytes ())))
  | p -> Promise.resolve (text ~status:404 ("not found: " ^ p ^ "\n"))

let handle req env ctx =
  match handle req env ctx with
  | p -> p
  | exception e ->
      Promise.resolve
        (text ~status:500 ("OCaml exception: " ^ Printexc.to_string e ^ "\n"))

let () =
  Js.Unsafe.fun_call
    (Js.Unsafe.get Js.Unsafe.global (Js.string "__ocaml_register"))
    [| Js.Unsafe.inject
         (Js.Unsafe.obj
            [| ("fetch", Js.Unsafe.inject (Js.wrap_callback handle)) |]) |]
