type t = Jv.t

include (Jv.Id : Jv.CONV with type t := t)

(* null and undefined are both "absent". *)
let opt f v = if Jv.is_none v then None else Some (f v)

let obj fields =
  let o = Jv.obj [||] in
  List.iter (fun (k, v) -> match v with Some v -> Jv.set o k v | None -> ()) fields;
  o

let get_options ?cache_ttl type_ = obj [ ("type", Some (Jv.of_string type_)); ("cacheTtl", Option.map Jv.of_int cache_ttl) ]

let call kv meth args ~ok = Fut.of_promise ~ok (Jv.call kv meth args)

let string_of_array_buffer b =
  let a = Brr.Tarray.to_bigarray1 (Brr.Tarray.of_buffer Brr.Tarray.Uint8 b) in
  String.init (Bigarray.Array1.dim a) (fun i -> Char.chr a.{i})

let array_buffer_of_string s =
  let a = Bigarray.Array1.init Bigarray.int8_unsigned Bigarray.c_layout (String.length s) (fun i -> Char.code s.[i]) in
  Brr.Tarray.buffer (Brr.Tarray.of_bigarray1 a)

let get_text ?cache_ttl kv key =
  call kv "get" [| Jv.of_string key; get_options ?cache_ttl "text" |] ~ok:(opt Jv.to_string)

let get_json ?cache_ttl kv codec key =
  Fut.map
    (function
      | Error e -> Error e
      | Ok None -> Ok None
      | Ok (Some s) -> (
          match Jsont_bytesrw.decode_string codec s with
          | Ok v -> Ok (Some v)
          | Error msg -> Error (Jv.Error.v (Jstr.v msg))))
    (get_text ?cache_ttl kv key)

let get_bytes ?cache_ttl kv key =
  call kv "get" [| Jv.of_string key; get_options ?cache_ttl "arrayBuffer" |]
    ~ok:(opt (fun v -> string_of_array_buffer (Brr.Tarray.Buffer.of_jv v)))

let get_stream ?cache_ttl kv key = call kv "get" [| Jv.of_string key; get_options ?cache_ttl "stream" |] ~ok:(opt Fun.id)

(* The multi-key form returns a JS Map. *)
let get_texts ?cache_ttl kv keys =
  call kv "get" [| Jv.of_list Jv.of_string keys; get_options ?cache_ttl "text" |] ~ok:(fun map ->
      List.map (fun k -> (k, opt Jv.to_string (Jv.call map "get" [| Jv.of_string k |]))) keys)

type 'a with_metadata = { value : 'a option; metadata : Jv.t option; cache_status : string option }

let get_text_with_metadata ?cache_ttl kv key =
  call kv "getWithMetadata" [| Jv.of_string key; get_options ?cache_ttl "text" |] ~ok:(fun r ->
      {
        value = opt Jv.to_string (Jv.get r "value");
        metadata = opt Fun.id (Jv.get r "metadata");
        cache_status = opt Jv.to_string (Jv.get r "cacheStatus");
      })

type value = [ `Text of string | `Bytes of string | `Stream of Jv.t ]

let put ?expiration ?expiration_ttl ?metadata kv key (value : value) =
  let v =
    match value with
    | `Text s -> Jv.of_string s
    | `Bytes s -> Brr.Tarray.Buffer.to_jv (array_buffer_of_string s)
    | `Stream s -> s
  in
  let options =
    obj
      [ ("expiration", Option.map Jv.of_float expiration);
        ("expirationTtl", Option.map Jv.of_int expiration_ttl);
        ("metadata", metadata) ]
  in
  call kv "put" [| Jv.of_string key; v; options |] ~ok:ignore

let delete kv key = call kv "delete" [| Jv.of_string key |] ~ok:ignore

type key = { name : string; expiration : float option; metadata : Jv.t option }
type list_result = { keys : key list; list_complete : bool; cursor : string option; cache_status : string option }

let list ?limit ?prefix ?cursor kv =
  let options =
    obj
      [ ("limit", Option.map Jv.of_int limit);
        ("prefix", Option.map Jv.of_string prefix);
        ("cursor", Option.map Jv.of_string cursor) ]
  in
  call kv "list" [| options |] ~ok:(fun r ->
      {
        keys =
          Jv.to_list
            (fun k ->
              {
                name = Jv.to_string (Jv.get k "name");
                expiration = opt Jv.to_float (Jv.get k "expiration");
                metadata = opt Fun.id (Jv.get k "metadata");
              })
            (Jv.get r "keys");
        list_complete = Jv.to_bool (Jv.get r "list_complete");
        cursor = opt Jv.to_string (Jv.get r "cursor");
        cache_status = opt Jv.to_string (Jv.get r "cacheStatus");
      })
