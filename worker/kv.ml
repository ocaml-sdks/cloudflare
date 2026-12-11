open Js_of_ocaml
module Io = Cloudflare_lwt.Io

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)

(* JS failures (rejected promises) become Cloudflare_lwt.Error. *)
let call kv meth args f =
  Lwt.map f (Cloudflare_js.call ~what:"KV binding call" kv meth args)

let opt = Cloudflare_js.opt
let json_of_js = Cloudflare_js.to_json
let json_to_js = Cloudflare_js.of_json
let bytes_of_js = Cloudflare_js.bytes_of_buffer
let obj = Cloudflare_js.obj
let type_ t = obj [ ("type", Some (Js.Unsafe.inject (Js.string t))) ]

let get kv key =
  call kv "get"
    [| Js.Unsafe.inject (Js.string key); type_ "arrayBuffer" |]
    (opt bytes_of_js)

let get_with_metadata kv key =
  call kv "getWithMetadata"
    [| Js.Unsafe.inject (Js.string key); type_ "arrayBuffer" |]
    (fun r ->
      Option.map
        (fun value -> (value, opt json_of_js (Js.Unsafe.get r "metadata")))
        (opt bytes_of_js (Js.Unsafe.get r "value")))

let put ?expiration ?expiration_ttl ?metadata kv key value =
  Lwt.bind
    (Lwt.wrap (fun () ->
         obj
           [
             ( "expiration",
               Option.map
                 (fun e ->
                   Js.Unsafe.inject (Js.number_of_float (Float.floor e)))
                 expiration );
             ( "expirationTtl",
               Option.map
                 (fun e ->
                   Js.Unsafe.inject (Js.number_of_float (float_of_int e)))
                 expiration_ttl );
             ("metadata", Option.map json_to_js metadata);
           ]))
    (fun options ->
      let value = Typed_array.Bytes.to_uint8Array (Bytes.of_string value) in
      call kv "put"
        [| Js.Unsafe.inject (Js.string key); Js.Unsafe.inject value; options |]
        ignore)

let delete kv key =
  call kv "delete" [| Js.Unsafe.inject (Js.string key) |] ignore

let list ?prefix ?limit ?cursor kv =
  Lwt.bind (Lwt.wrap1 Cloudflare_kv.check_limit limit) @@ fun () ->
  let options =
    obj
      [
        ("prefix", Option.map (fun p -> Js.Unsafe.inject (Js.string p)) prefix);
        ( "limit",
          Option.map
            (fun l -> Js.Unsafe.inject (Js.number_of_float (float_of_int l)))
            limit );
        ("cursor", Option.map (fun c -> Js.Unsafe.inject (Js.string c)) cursor);
      ]
  in
  call kv "list" [| options |] (fun r ->
      let keys =
        let ks = Js.Unsafe.get r "keys" in
        if Cloudflare_js.absent ks then []
        else
          Array.to_list
            (Js.to_array (Js.Unsafe.coerce ks : Js.Unsafe.any Js.js_array Js.t))
      in
      {
        Cloudflare_kv.keys =
          List.map
            (fun k ->
              {
                Cloudflare_kv.name = Js.to_string (Js.Unsafe.get k "name");
                expiration =
                  opt
                    (fun e -> Js.float_of_number (Js.Unsafe.coerce e))
                    (Js.Unsafe.get k "expiration");
                metadata = opt json_of_js (Js.Unsafe.get k "metadata");
              })
            keys;
        cursor =
          (if Js.to_bool (Js.Unsafe.get r "list_complete") then None
           else
             opt
               (fun c -> Js.to_string (Js.Unsafe.coerce c))
               (Js.Unsafe.get r "cursor"));
      })

module Ext = Cloudflare_kv.Make (struct
  module Io = Io

  type nonrec t = t

  let get = get
  let get_with_metadata = get_with_metadata
  let put = put
  let delete = delete
  let list = list
end)

let get_json = Ext.get_json
let put_json = Ext.put_json
let fold_keys = Ext.fold_keys
