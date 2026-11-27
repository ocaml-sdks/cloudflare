open Js_of_ocaml
open Js_of_ocaml_lwt

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)

(* null and undefined are both absent: JS loose equality, [v == null]. *)
let absent v = Js.Unsafe.equals v Js.null

(* JS exceptions (rejected promises) become Cloudflare_lwt.Error. *)
let call kv meth args (f : Js.Unsafe.any -> 'a) : 'a Lwt.t =
  Lwt.catch
    (fun () ->
      Lwt.map f (Promise.to_lwt (Promise.of_any (Js.Unsafe.meth_call kv meth args))))
    (function
      | Promise.Rejected e ->
          let m = Js.Unsafe.get (Promise.error_to_any e) "message" in
          let msg = if absent m then "KV binding call failed" else Js.to_string m in
          Lwt.fail (Cloudflare_lwt.Error (Cloudflare_runtime.Runtime msg))
      | e -> Lwt.fail e)

let opt f (v : Js.Unsafe.any) = if absent v then None else Some (f v)

(* Metadata is a plain JS value: JSON.parse / JSON.stringify. (Not
   Js_of_ocaml.Json, which (de)serialises OCaml values.) *)
let json_global = Js.Unsafe.get Js.Unsafe.global "JSON"
let json_of_js v = Cloudflare_kv.json_of_string (Js.to_string (Js.Unsafe.meth_call json_global "stringify" [| v |]))

let json_to_js j =
  Js.Unsafe.meth_call json_global "parse" [| Js.Unsafe.inject (Js.string (Cloudflare_kv.json_to_string j)) |]
let bytes_of_js v = Typed_array.String.of_arrayBuffer (Js.Unsafe.coerce v)
let obj l = Js.Unsafe.obj (Array.of_list (List.filter_map (fun (k, v) -> Option.map (fun v -> (k, v)) v) l))
let type_ t = obj [ ("type", Some (Js.Unsafe.inject (Js.string t))) ]

let get kv key = call kv "get" [| Js.Unsafe.inject (Js.string key); type_ "arrayBuffer" |] (opt bytes_of_js)

let get_with_metadata kv key =
  call kv "getWithMetadata" [| Js.Unsafe.inject (Js.string key); type_ "arrayBuffer" |] (fun r ->
      Option.map
        (fun value -> (value, opt json_of_js (Js.Unsafe.get r "metadata")))
        (opt bytes_of_js (Js.Unsafe.get r "value")))

let put ?expiration ?expiration_ttl ?metadata kv key value =
  let options =
    obj
      [ ("expiration", Option.map (fun e -> Js.Unsafe.inject (Js.number_of_float e)) expiration);
        ("expirationTtl", Option.map (fun e -> Js.Unsafe.inject e) expiration_ttl);
        ("metadata", Option.map json_to_js metadata) ]
  in
  let value = Typed_array.Bytes.to_uint8Array (Bytes.of_string value) in
  call kv "put" [| Js.Unsafe.inject (Js.string key); Js.Unsafe.inject value; options |] ignore

let delete kv key = call kv "delete" [| Js.Unsafe.inject (Js.string key) |] ignore

let list ?prefix ?limit ?cursor kv =
  Lwt.bind (Cloudflare_kv.check_limit limit) @@ fun () ->
  let options =
    obj
      [ ("prefix", Option.map (fun p -> Js.Unsafe.inject (Js.string p)) prefix);
        ("limit", Option.map Js.Unsafe.inject limit);
        ("cursor", Option.map (fun c -> Js.Unsafe.inject (Js.string c)) cursor) ]
  in
  call kv "list" [| options |] (fun r ->
      let keys =
        Array.to_list
          (Js.to_array (Js.Unsafe.coerce (Js.Unsafe.get r "keys") : Js.Unsafe.any Js.js_array Js.t))
      in
      {
        Cloudflare_kv.keys =
          List.map
            (fun k ->
              {
                Cloudflare_kv.name = Js.to_string (Js.Unsafe.get k "name");
                expiration = opt (fun e -> Js.float_of_number (Js.Unsafe.coerce e)) (Js.Unsafe.get k "expiration");
                metadata = opt json_of_js (Js.Unsafe.get k "metadata");
              })
            keys;
        cursor =
          (if Js.to_bool (Js.Unsafe.get r "list_complete") then None
           else opt (fun c -> Js.to_string (Js.Unsafe.coerce c)) (Js.Unsafe.get r "cursor"));
      })
