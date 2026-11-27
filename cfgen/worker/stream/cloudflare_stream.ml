open Js_of_ocaml
open Js_of_ocaml_lwt

type t = Js.Unsafe.any

let of_any x = x
let to_any x = x
let await p = Promise.to_lwt (Promise.of_any p)
let chunk_of_uint8array v = Typed_array.String.of_uint8Array (Js.Unsafe.coerce v)
let uint8array_of_string s = Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string s))

let fold f acc s =
  let reader = Js.Unsafe.meth_call s "getReader" [||] in
  let rec loop acc =
    Lwt.bind (await (Js.Unsafe.meth_call reader "read" [||])) (fun r ->
        if Js.to_bool (Js.Unsafe.get r "done") then Lwt.return acc
        else Lwt.bind (f acc (chunk_of_uint8array (Js.Unsafe.get r "value"))) loop)
  in
  Lwt.finalize (fun () -> loop acc) (fun () ->
      ignore (Js.Unsafe.meth_call reader "releaseLock" [||]);
      Lwt.return ())

let iter f s = fold (fun () c -> f c) () s

let to_string s =
  Lwt.map (fun l -> String.concat "" (List.rev l)) (fold (fun acc c -> Lwt.return (c :: acc)) [] s)

let of_chunks next =
  let pull controller =
    Promise.to_any
      (Promise.of_lwt
         (Lwt.map
            (function
              | Some c -> ignore (Js.Unsafe.meth_call controller "enqueue" [| uint8array_of_string c |])
              | None -> ignore (Js.Unsafe.meth_call controller "close" [||]))
            (next ())))
  in
  Js.Unsafe.new_obj (Js.Unsafe.get Js.Unsafe.global "ReadableStream")
    [| Js.Unsafe.inject (Js.Unsafe.obj [| ("pull", Js.Unsafe.inject (Js.wrap_callback pull)) |]) |]

let of_string s =
  let sent = ref false in
  of_chunks (fun () -> if !sent then Lwt.return None else (sent := true; Lwt.return (Some s)))
