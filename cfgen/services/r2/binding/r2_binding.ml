open Js_of_ocaml
open Js_of_ocaml_lwt

type t = Js.Unsafe.any

let of_env env name = Js.Unsafe.get env (Js.string name)
let absent v = Js.Unsafe.equals v Js.null
let opt f (v : Js.Unsafe.any) = if absent v then None else Some (f v)
let str v = Js.to_string (Js.Unsafe.coerce v)
let obj l = Js.Unsafe.obj (Array.of_list (List.filter_map (fun (k, v) -> Option.map (fun v -> (k, v)) v) l))

let call bucket meth args f =
  Lwt.catch
    (fun () -> Lwt.bind (Promise.to_lwt (Promise.of_any (Js.Unsafe.meth_call bucket meth args))) f)
    (function
      | Promise.Rejected e ->
          let m = Js.Unsafe.get (Promise.error_to_any e) "message" in
          Lwt.fail
            (Cloudflare_lwt.Error
               (Cloudflare_runtime.Runtime (if absent m then "R2 binding call failed" else Js.to_string m)))
      | e -> Lwt.fail e)

let info (o : Js.Unsafe.any) =
  {
    Cloudflare_r2.key = str (Js.Unsafe.get o "key");
    size = Js.float_of_number (Js.Unsafe.get o "size");
    etag = Cloudflare_r2.unquote (str (Js.Unsafe.get o "etag"));
    content_type = Option.bind (opt Fun.id (Js.Unsafe.get o "httpMetadata")) (fun m -> opt str (Js.Unsafe.get m "contentType"));
  }

let key k = Js.Unsafe.inject (Js.string k)
let head b k = call b "head" [| key k |] (fun o -> Lwt.return (opt info o))

let get b k =
  call b "get" [| key k |] (fun o ->
      if absent o then Lwt.return None
      else
        Lwt.map
          (fun buf -> Some (info o, Typed_array.String.of_arrayBuffer buf))
          (Promise.to_lwt (Promise.of_any (Js.Unsafe.meth_call o "arrayBuffer" [||]))))

let put_options ?content_type ?custom_metadata () =
  obj
    [ ("httpMetadata", Option.map (fun ct -> Js.Unsafe.inject (obj [ ("contentType", Some (Js.Unsafe.inject (Js.string ct))) ])) content_type);
      ( "customMetadata",
        Option.map
          (fun l -> Js.Unsafe.inject (Js.Unsafe.obj (Array.of_list (List.map (fun (k, v) -> (k, Js.Unsafe.inject (Js.string v))) l))))
          custom_metadata ) ]

let put_body s = Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string s))

let put ?content_type b k v =
  call b "put" [| key k; put_body v; put_options ?content_type () |] (fun _ -> Lwt.return ())

let get_stream b k =
  call b "get" [| key k |] (fun o ->
      Lwt.return (if absent o then None else Some (info o, Cloudflare_stream.of_any (Js.Unsafe.get o "body"))))

(* A stream of unknown length goes through a FixedLengthStream. *)
let put_stream ?content_type ?length b k s =
  let body =
    match length with
    | None -> Cloudflare_stream.to_any s
    | Some n ->
        let fixed = Js.Unsafe.new_obj (Js.Unsafe.get Js.Unsafe.global "FixedLengthStream") [| Js.Unsafe.inject (Js.number_of_float n) |] in
        ignore (Js.Unsafe.meth_call (Cloudflare_stream.to_any s) "pipeTo" [| Js.Unsafe.get fixed "writable" |]);
        Js.Unsafe.get fixed "readable"
  in
  call b "put" [| key k; body; put_options ?content_type () |] (fun _ -> Lwt.return ())

let put_with_metadata ?content_type ~custom_metadata b k v =
  call b "put" [| key k; put_body v; put_options ?content_type ~custom_metadata () |] (fun _ -> Lwt.return ())

let custom_metadata b k =
  call b "head" [| key k |] (fun o ->
      Lwt.return
        (opt
           (fun o ->
             let m = Js.Unsafe.get o "customMetadata" in
             let keys : Js.js_string Js.t Js.js_array Js.t = Js.object_keys m in
             List.map (fun k -> (Js.to_string k, str (Js.Unsafe.get m k))) (Array.to_list (Js.to_array keys)))
           o))

let delete b k = call b "delete" [| key k |] (fun _ -> Lwt.return ())

let list ?prefix ?delimiter ?limit ?cursor b =
  let s v = Option.map (fun x -> Js.Unsafe.inject (Js.string x)) v in
  let options =
    obj
      [ ("prefix", s prefix); ("delimiter", s delimiter); ("cursor", s cursor);
        ("limit", Option.map Js.Unsafe.inject limit);
        ("include", Some (Js.Unsafe.inject (Js.array [| Js.string "httpMetadata" |]))) ]
  in
  call b "list" [| options |] (fun r ->
      let arr name = Array.to_list (Js.to_array (Js.Unsafe.coerce (Js.Unsafe.get r name) : Js.Unsafe.any Js.js_array Js.t)) in
      Lwt.return
        {
          Cloudflare_r2.objects = List.map info (arr "objects");
          prefixes = List.map str (arr "delimitedPrefixes");
          cursor = (if Js.to_bool (Js.Unsafe.get r "truncated") then opt str (Js.Unsafe.get r "cursor") else None);
        })
