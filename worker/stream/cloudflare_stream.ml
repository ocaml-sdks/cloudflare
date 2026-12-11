open Js_of_ocaml
open Js_of_ocaml_lwt

type t = Js.Unsafe.any

let of_any x = x
let to_any x = x
let await p = Cloudflare_js.await ~what:"ReadableStream read" p

let chunk_of_uint8array v =
  Typed_array.String.of_uint8Array (Js.Unsafe.coerce v)

let uint8array_of_string s =
  Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string s))

let release reader =
  try ignore (Js.Unsafe.meth_call reader "releaseLock" [||]) with _ -> ()

let fold f acc s =
  Lwt.bind
    (Lwt.wrap (fun () ->
         Cloudflare_js.sync ~what:"ReadableStream.getReader" (fun () ->
             Js.Unsafe.meth_call s "getReader" [||])))
    (fun reader ->
      let rec loop acc =
        Lwt.bind
          (await (Js.Unsafe.meth_call reader "read" [||]))
          (fun r ->
            if Js.to_bool (Js.Unsafe.get r "done") then Lwt.return acc
            else
              Lwt.bind
                (f acc (chunk_of_uint8array (Js.Unsafe.get r "value")))
                loop)
      in
      Lwt.finalize
        (fun () -> loop acc)
        (fun () ->
          release reader;
          Lwt.return ()))

let iter f s = fold (fun () c -> f c) () s

let to_string s =
  Lwt.map
    (fun l -> String.concat "" (List.rev l))
    (fold (fun acc c -> Lwt.return (c :: acc)) [] s)

let js_error_of_exn = function
  | Js.Js_error.Exn e ->
      (* A JS error that went through OCaml code: itself. *)
      Js.Unsafe.inject (Js.Js_error.to_error e)
  | e ->
      let err =
        Js.Unsafe.new_obj
          (Js.Unsafe.get Js.Unsafe.global "Error")
          [| Js.Unsafe.inject (Js.string (Printexc.to_string e)) |]
      in
      Js.Unsafe.set err "name" (Js.string "OCamlException");
      err

let promise_of_lwt t =
  Promise.to_any
    (Promise.make (fun ~resolve ~reject ->
         Lwt.on_any t resolve (fun e ->
             reject (Promise.error_of_any (js_error_of_exn e)))))

let of_chunks ?(on_cancel = ignore) next =
  let cancelled = ref false in
  let pull controller =
    (* A failing producer errors the stream, with a readable message. *)
    promise_of_lwt
      (Lwt.catch
         (fun () ->
           Lwt.map
             (function
               | _ when !cancelled -> ()
               | Some c ->
                   ignore
                     (Js.Unsafe.meth_call controller "enqueue"
                        [| uint8array_of_string c |])
               | None -> ignore (Js.Unsafe.meth_call controller "close" [||]))
             (next ()))
         (fun e ->
           (if not !cancelled then
              try
                ignore
                  (Js.Unsafe.meth_call controller "error"
                     [| js_error_of_exn e |])
              with _ -> ());
           Lwt.return ()))
  in
  let cancel _reason =
    cancelled := true;
    on_cancel ()
  in
  Js.Unsafe.new_obj
    (Js.Unsafe.get Js.Unsafe.global "ReadableStream")
    [|
      Js.Unsafe.inject
        (Js.Unsafe.obj
           [|
             ("pull", Js.Unsafe.inject (Js.wrap_callback pull));
             ("cancel", Js.Unsafe.inject (Js.wrap_callback cancel));
           |]);
    |]

let to_cancellable_lwt_stream s =
  let reader =
    Cloudflare_js.sync ~what:"ReadableStream.getReader" (fun () ->
        Js.Unsafe.meth_call s "getReader" [||])
  in
  let cancel () =
    try ignore (Js.Unsafe.meth_call reader "cancel" [||]) with _ -> ()
  in
  ( Lwt_stream.from (fun () ->
        Lwt.catch
          (fun () ->
            Lwt.map
              (fun r ->
                if Js.to_bool (Js.Unsafe.get r "done") then (
                  release reader;
                  None)
                else Some (chunk_of_uint8array (Js.Unsafe.get r "value")))
              (await (Js.Unsafe.meth_call reader "read" [||])))
          (fun e ->
            release reader;
            Lwt.fail e)),
    cancel )

let to_lwt_stream s = fst (to_cancellable_lwt_stream s)

let of_lwt_stream ?on_cancel ls =
  of_chunks ?on_cancel (fun () -> Lwt_stream.get ls)

let of_string s =
  let sent = ref false in
  of_chunks (fun () ->
      if !sent then Lwt.return None
      else (
        sent := true;
        Lwt.return (Some s)))
