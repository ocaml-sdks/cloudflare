open Js_of_ocaml
module Io = Cloudflare_lwt.Io

type any = Js.Unsafe.any
type t = any

let of_env env name = Js.Unsafe.get env (Js.string name)
let absent = Cloudflare_js.absent
let opt = Cloudflare_js.opt
let str = Cloudflare_js.str
let obj = Cloudflare_js.obj

let call bucket meth args f =
  Lwt.bind (Cloudflare_js.call ~what:"R2 binding call" bucket meth args) f

let info (o : Js.Unsafe.any) =
  {
    Cloudflare_r2.key = str (Js.Unsafe.get o "key");
    size = Js.float_of_number (Js.Unsafe.get o "size");
    etag = Cloudflare_r2.unquote (str (Js.Unsafe.get o "etag"));
    content_type =
      Option.bind
        (opt Fun.id (Js.Unsafe.get o "httpMetadata"))
        (fun m -> opt str (Js.Unsafe.get m "contentType"));
  }

let key k = Js.Unsafe.inject (Js.string k)
let head b k = call b "head" [| key k |] (fun o -> Lwt.return (opt info o))

let get b k =
  call b "get"
    [| key k |]
    (fun o ->
      if absent o then Lwt.return None
      else
        Lwt.map
          (fun buf -> Some (info o, Typed_array.String.of_arrayBuffer buf))
          (Cloudflare_js.call ~what:"R2 read" o "arrayBuffer" [||]
          |> Lwt.map Js.Unsafe.coerce))

let put_options ?content_type ?custom_metadata () =
  obj
    [
      ( "httpMetadata",
        Option.map
          (fun ct ->
            Js.Unsafe.inject
              (obj [ ("contentType", Some (Js.Unsafe.inject (Js.string ct))) ]))
          content_type );
      ( "customMetadata",
        Option.map
          (fun l ->
            Js.Unsafe.inject
              (Js.Unsafe.obj
                 (Array.of_list
                    (List.map
                       (fun (k, v) -> (k, Js.Unsafe.inject (Js.string v)))
                       l))))
          custom_metadata );
    ]

let put_body s =
  Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string s))

let put ?content_type b k v =
  call b "put"
    [| key k; put_body v; put_options ?content_type () |]
    (fun _ -> Lwt.return ())

let get_stream b k =
  call b "get"
    [| key k |]
    (fun o ->
      Lwt.return
        (if absent o then None
         else Some (info o, Cloudflare_stream.of_any (Js.Unsafe.get o "body"))))

(* A stream of known length goes through a FixedLengthStream; coordinate
   the pipeTo promise with the R2 call so neither can reject unhandled. *)
let with_stream_body ?length s f =
  match length with
  | None -> f (Cloudflare_stream.to_any s)
  | Some n ->
      Lwt.bind
        (Lwt.wrap (fun () ->
             Cloudflare_js.sync ~what:"FixedLengthStream" (fun () ->
                 let fixed =
                   Js.Unsafe.new_obj
                     (Js.Unsafe.get Js.Unsafe.global "FixedLengthStream")
                     [| Js.Unsafe.inject (Js.number_of_float n) |]
                 in
                 let pipe =
                   Cloudflare_js.await ~what:"R2 stream pipeTo"
                     (Js.Unsafe.meth_call
                        (Cloudflare_stream.to_any s)
                        "pipeTo"
                        [| Js.Unsafe.get fixed "writable" |])
                 in
                 (Js.Unsafe.get fixed "readable", pipe))))
        (fun (readable, pipe) ->
          let p_res =
            Lwt.catch
              (fun () -> Lwt.map Result.ok (f readable))
              (fun e -> Lwt.return (Error e))
          in
          let pipe_res =
            Lwt.catch
              (fun () -> Lwt.map Result.ok pipe)
              (fun e -> Lwt.return (Error e))
          in
          Lwt.bind (Lwt.both p_res pipe_res) (function
            | Ok v, Ok _ -> Lwt.return v
            | Error e, _ -> Lwt.fail e
            | Ok _, Error e -> Lwt.fail e))

let put_stream ?content_type ?length b k s =
  with_stream_body ?length s (fun body ->
      call b "put"
        [| key k; body; put_options ?content_type () |]
        (fun _ -> Lwt.return ()))

let put_with_metadata ?content_type ~custom_metadata b k v =
  call b "put"
    [| key k; put_body v; put_options ?content_type ~custom_metadata () |]
    (fun _ -> Lwt.return ())

let string_map m =
  if absent m then []
  else
    let keys : Js.js_string Js.t Js.js_array Js.t = Js.object_keys m in
    List.map
      (fun k -> (Js.to_string k, str (Js.Unsafe.get m k)))
      (Array.to_list (Js.to_array keys))

let custom_metadata b k =
  call b "head"
    [| key k |]
    (fun o ->
      Lwt.return
        (opt (fun o -> string_map (Js.Unsafe.get o "customMetadata")) o))

let delete b k = call b "delete" [| key k |] (fun _ -> Lwt.return ())

let list ?prefix ?delimiter ?limit ?cursor b =
  let s v = Option.map (fun x -> Js.Unsafe.inject (Js.string x)) v in
  let options =
    obj
      [
        ("prefix", s prefix);
        ("delimiter", s delimiter);
        ("cursor", s cursor);
        ( "limit",
          Option.map
            (fun l -> Js.Unsafe.inject (Js.number_of_float (float_of_int l)))
            limit );
        ( "include",
          Some (Js.Unsafe.inject (Js.array [| Js.string "httpMetadata" |])) );
      ]
  in
  call b "list" [| options |] (fun r ->
      let arr name =
        let v = Js.Unsafe.get r name in
        if absent v then []
        else
          Array.to_list
            (Js.to_array (Js.Unsafe.coerce v : Js.Unsafe.any Js.js_array Js.t))
      in
      Lwt.return
        {
          Cloudflare_r2.objects = List.map info (arr "objects");
          prefixes = List.map str (arr "delimitedPrefixes");
          cursor =
            (if Js.to_bool (Js.Unsafe.get r "truncated") then
               opt str (Js.Unsafe.get r "cursor")
             else None);
        })

(* Object details *)

type checksums = {
  md5 : string option;
  sha1 : string option;
  sha256 : string option;
  sha384 : string option;
  sha512 : string option;
}

type http_metadata = {
  content_type : string option;
  content_language : string option;
  content_disposition : string option;
  content_encoding : string option;
  cache_control : string option;
  cache_expiry : float option;
}

let http_metadata ?content_type ?content_language ?content_disposition
    ?content_encoding ?cache_control ?cache_expiry () =
  {
    content_type;
    content_language;
    content_disposition;
    content_encoding;
    cache_control;
    cache_expiry;
  }

type range =
  | Bytes of { offset : float; length : float option }
  | Suffix of float

type object_info = {
  key : string;
  version : string;
  size : float;
  etag : string;
  http_etag : string;
  uploaded : float;
  storage_class : string;
  checksums : checksums;
  http_metadata : http_metadata;
  custom_metadata : (string * string) list;
  range : range option;
}

let to_info (i : object_info) =
  {
    Cloudflare_r2.key = i.key;
    size = i.size;
    etag = i.etag;
    content_type = i.http_metadata.content_type;
  }

let num x = Js.Unsafe.inject (Js.number_of_float x)

let date ms : any =
  Js.Unsafe.new_obj (Js.Unsafe.get Js.Unsafe.global "Date") [| num ms |]

let time d = Cloudflare_js.float (Cloudflare_js.meth_call d "getTime" [||])

(* Member [name] of [o], if both are there. *)
let field f o name = if absent o then None else opt f (Js.Unsafe.get o name)

let decode_range r =
  if absent r then None
  else
    match field Cloudflare_js.float r "suffix" with
    | Some n -> Some (Suffix n)
    | None ->
        Some
          (Bytes
             {
               offset =
                 Option.value ~default:0. (field Cloudflare_js.float r "offset");
               length = field Cloudflare_js.float r "length";
             })

let object_info o =
  (* toJSON: the checksums in hex, rather than ArrayBuffers. *)
  let c = Js.Unsafe.get o "checksums" in
  let c = if absent c then c else Cloudflare_js.meth_call c "toJSON" [||] in
  let m = Js.Unsafe.get o "httpMetadata" in
  {
    key = str (Js.Unsafe.get o "key");
    version = str (Js.Unsafe.get o "version");
    size = Cloudflare_js.float (Js.Unsafe.get o "size");
    etag = Cloudflare_r2.unquote (str (Js.Unsafe.get o "etag"));
    http_etag = str (Js.Unsafe.get o "httpEtag");
    uploaded = time (Js.Unsafe.get o "uploaded");
    storage_class = Option.value ~default:"" (field str o "storageClass");
    checksums =
      {
        md5 = field str c "md5";
        sha1 = field str c "sha1";
        sha256 = field str c "sha256";
        sha384 = field str c "sha384";
        sha512 = field str c "sha512";
      };
    http_metadata =
      {
        content_type = field str m "contentType";
        content_language = field str m "contentLanguage";
        content_disposition = field str m "contentDisposition";
        content_encoding = field str m "contentEncoding";
        cache_control = field str m "cacheControl";
        cache_expiry = field time m "cacheExpiry";
      };
    custom_metadata = string_map (Js.Unsafe.get o "customMetadata");
    range = decode_range (Js.Unsafe.get o "range");
  }

let head_object b k =
  call b "head" [| key k |] (fun o -> Lwt.return (opt object_info o))

(* Ranged and conditional reads *)

type conditional = any

let conditional ?etag_matches ?etag_does_not_match ?uploaded_before
    ?uploaded_after ?seconds_granularity () =
  let s = Option.map Cloudflare_js.js_str and d = Option.map date in
  obj
    [
      ("etagMatches", s etag_matches);
      ("etagDoesNotMatch", s etag_does_not_match);
      ("uploadedBefore", d uploaded_before);
      ("uploadedAfter", d uploaded_after);
      ( "secondsGranularity",
        Option.map (fun b -> Js.Unsafe.inject (Js.bool b)) seconds_granularity
      );
    ]

let encode_range = function
  | Bytes { offset; length } ->
      obj [ ("offset", Some (num offset)); ("length", Option.map num length) ]
  | Suffix n -> obj [ ("suffix", Some (num n)) ]

type 'body read =
  | Body of object_info * 'body
  | Precondition_failed of object_info
  | Missing

(* With [onlyIf], [get] gives an R2Object without a body when the condition
   does not hold. *)
let get_with ?range ?only_if b k body =
  let options =
    obj [ ("range", Option.map encode_range range); ("onlyIf", only_if) ]
  in
  call b "get"
    [| key k; options |]
    (fun o ->
      if absent o then Lwt.return Missing
      else
        let i = object_info o in
        if absent (Js.Unsafe.get o "body") then
          Lwt.return (Precondition_failed i)
        else Lwt.map (fun b -> Body (i, b)) (body o))

let get_object ?range ?only_if b k =
  get_with ?range ?only_if b k (fun o ->
      Lwt.map Cloudflare_js.bytes_of_buffer
        (Cloudflare_js.call ~what:"R2 read" o "arrayBuffer" [||]))

let get_object_stream ?range ?only_if b k =
  get_with ?range ?only_if b k (fun o ->
      Lwt.return (Cloudflare_stream.of_any (Js.Unsafe.get o "body")))

(* Writes with options *)

type checksum =
  | Md5 of string
  | Sha1 of string
  | Sha256 of string
  | Sha384 of string
  | Sha512 of string

let encode_http_metadata (m : http_metadata) =
  let s = Option.map Cloudflare_js.js_str in
  obj
    [
      ("contentType", s m.content_type);
      ("contentLanguage", s m.content_language);
      ("contentDisposition", s m.content_disposition);
      ("contentEncoding", s m.content_encoding);
      ("cacheControl", s m.cache_control);
      ("cacheExpiry", Option.map date m.cache_expiry);
    ]

let encode_metadata l =
  Js.Unsafe.obj
    (Array.of_list (List.map (fun (k, v) -> (k, Cloudflare_js.js_str v)) l))

let options ?http_metadata ?custom_metadata ?checksum ?storage_class ?only_if ()
    =
  let checksum =
    match checksum with
    | None -> []
    | Some c ->
        let name, v =
          match c with
          | Md5 v -> ("md5", v)
          | Sha1 v -> ("sha1", v)
          | Sha256 v -> ("sha256", v)
          | Sha384 v -> ("sha384", v)
          | Sha512 v -> ("sha512", v)
        in
        [ (name, Some (Cloudflare_js.js_str v)) ]
  in
  obj
    ([
       ("httpMetadata", Option.map encode_http_metadata http_metadata);
       ("customMetadata", Option.map encode_metadata custom_metadata);
       ("storageClass", Option.map Cloudflare_js.js_str storage_class);
       ("onlyIf", only_if);
     ]
    @ checksum)

let put_object ?http_metadata ?custom_metadata ?checksum ?storage_class ?only_if
    b k v =
  call b "put"
    [|
      key k;
      put_body v;
      options ?http_metadata ?custom_metadata ?checksum ?storage_class ?only_if
        ();
    |]
    (fun o -> Lwt.return (opt object_info o))

let put_object_stream ?http_metadata ?custom_metadata ?checksum ?storage_class
    ?only_if ?length b k s =
  with_stream_body ?length s (fun body ->
      call b "put"
        [|
          key k;
          body;
          options ?http_metadata ?custom_metadata ?checksum ?storage_class
            ?only_if ();
        |]
        (fun o -> Lwt.return (opt object_info o)))

(* Multipart uploads *)

module Multipart = struct
  type upload = any
  type part = { part_number : int; etag : string }

  let create ?http_metadata ?custom_metadata ?storage_class b k =
    call b "createMultipartUpload"
      [| key k; options ?http_metadata ?custom_metadata ?storage_class () |]
      Lwt.return

  (* Synchronous, unlike the other methods. *)
  let resume b k id =
    Cloudflare_js.sync ~what:"R2 resumeMultipartUpload" (fun () ->
        Cloudflare_js.meth_call b "resumeMultipartUpload"
          [| key k; Cloudflare_js.js_str id |])

  let key u = str (Js.Unsafe.get u "key")
  let upload_id u = str (Js.Unsafe.get u "uploadId")
  let number n = num (float_of_int n)

  let upload u n body =
    call u "uploadPart"
      [| number n; body |]
      (fun p ->
        Lwt.return
          {
            part_number =
              int_of_float (Cloudflare_js.float (Js.Unsafe.get p "partNumber"));
            etag = str (Js.Unsafe.get p "etag");
          })

  let upload_part u n v = upload u n (put_body v)

  let upload_part_stream ?length u n s =
    with_stream_body ?length s (fun body -> upload u n body)

  let complete u parts =
    let part p =
      obj
        [
          ("partNumber", Some (number p.part_number));
          ("etag", Some (Cloudflare_js.js_str p.etag));
        ]
    in
    call u "complete"
      [| Cloudflare_js.array (List.map part parts) |]
      (fun o -> Lwt.return (object_info o))

  let abort u = call u "abort" [||] (fun _ -> Lwt.return ())
end
