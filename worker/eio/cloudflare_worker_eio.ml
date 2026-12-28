module P = Js_of_ocaml_eio.Eio_promise

module Io = struct
  type 'a t = 'a

  let return x = x
  let bind x f = f x
  let map f x = f x
  let fail e = raise e

  let catch f h =
    match f () with
    | v -> v
    | exception (Eio.Cancel.Cancelled _ as e) -> raise e
    | exception e -> h e

  (* [finally] also runs when the fibre is cancelled: it does not wait. *)
  let protect f ~finally =
    match f () with
    | v ->
        finally ();
        v
    | exception e ->
        let bt = Printexc.get_raw_backtrace () in
        finally ();
        Printexc.raise_with_backtrace e bt
end

let await p = P.await p

(* Resolved from the callbacks of the JavaScript calls behind [p], made by
   this fiber, hence in its context. *)
let await_lwt p =
  match Lwt.state p with
  | Lwt.Return v -> v
  | Lwt.Fail e -> raise e
  | Lwt.Sleep ->
      Eio_js_backend.await
        ~setup:(fun ~resolve ~reject -> Lwt.on_any p resolve reject)
        ~cancel:ignore

(* [f ()] in a new group of fibers, as an Lwt promise, with its exception
   kept as is. *)
let to_lwt f =
  Lwt.bind
    (Js_of_ocaml_lwt.Promise.to_lwt
       (P.run (fun () -> match f () with v -> Ok v | exception e -> Error e)))
    (function Ok v -> Lwt.return v | Error e -> Lwt.fail e)

let run ?fetch ?methods ?scheduled ?queue () =
  let h3 f a b c = to_lwt (fun () -> f a b c) in
  Cloudflare_worker.run ?fetch:(Option.map h3 fetch) ?methods
    ?scheduled:(Option.map h3 scheduled) ?queue:(Option.map h3 queue) ()

let wait_until ctx f = Cloudflare_worker.wait_until ctx (to_lwt f)
let fetch req = await_lwt (Cloudflare_worker.fetch req)

module Request = struct
  include Cloudflare_worker.Request

  let body r = await_lwt (body r)
  let json codec r = await_lwt (json codec r)
end

module Response = struct
  include Cloudflare_worker.Response

  let body r = await_lwt (body r)
end

module Stream = struct
  open Js_of_ocaml

  type t = Cloudflare_stream.t

  let chunk_of_uint8array v =
    Typed_array.String.of_uint8Array (Js.Unsafe.coerce v)

  let release r =
    try ignore (Js.Unsafe.meth_call r "releaseLock" [||]) with _ -> ()

  let open_reader s =
    let r =
      Cloudflare_js.sync ~what:"ReadableStream.getReader" (fun () ->
          Js.Unsafe.meth_call (Cloudflare_stream.to_any s) "getReader" [||])
    in
    let next () =
      try
        let res =
          await_lwt
            (Cloudflare_js.await ~what:"ReadableStream read"
               (Js.Unsafe.meth_call r "read" [||]))
        in
        if Js.to_bool (Js.Unsafe.get res "done") then (
          release r;
          None)
        else Some (chunk_of_uint8array (Js.Unsafe.get res "value"))
      with e ->
        release r;
        raise e
    in
    (r, next)

  let reader s = snd (open_reader s)

  let fold f acc s =
    let r, next = open_reader s in
    Fun.protect
      ~finally:(fun () -> release r)
      (fun () ->
        let rec loop acc =
          match next () with None -> acc | Some c -> loop (f acc c)
        in
        loop acc)

  let iter f s = fold (fun () c -> f c) () s
  let to_string s = String.concat "" (List.rev (fold (fun l c -> c :: l) [] s))
  let of_chunks next = Cloudflare_stream.of_chunks (fun () -> to_lwt next)
end

module Websocket = struct
  module S = Cloudflare_worker.Websocket

  type t = S.t
  type message = S.message = Text of string | Binary of string
  type ready_state = S.ready_state = Connecting | Open | Closing | Closed

  type close_event = S.close_event = {
    code : int;
    reason : string;
    was_clean : bool;
  }

  let pair = S.pair
  let accept = S.accept
  let send = S.send
  let send_json = S.send_json
  let json = S.json
  let close = S.close
  let ready_state = S.ready_state
  let on_message t f = S.on_message t (fun m -> to_lwt (fun () -> f m))
  let on_close t f = S.on_close t (fun e -> to_lwt (fun () -> f e))
  let on_error t f = S.on_error t (fun e -> to_lwt (fun () -> f e))
  let set_attachment = S.set_attachment
  let attachment = S.attachment
  let of_response = S.of_response

  let connect ?headers ?fetch url =
    await_lwt
      (S.connect ?headers
         ?fetch:(Option.map (fun f r -> to_lwt (fun () -> f r)) fetch)
         url)
end

module Cache = struct
  module C = Cloudflare_worker.Cache

  type t = C.t

  let default = C.default
  let open_ name = await_lwt (C.open_ name)
  let match_ ?ignore_method t req = await_lwt (C.match_ ?ignore_method t req)
  let put t req resp = await_lwt (C.put t req resp)
  let delete ?ignore_method t req = await_lwt (C.delete ?ignore_method t req)
end

module Socket = struct
  module S = Cloudflare_socket

  type t = S.t
  type secure_transport = S.secure_transport

  type info = S.info = {
    remote_address : string option;
    local_address : string option;
  }

  let connect = S.connect
  let connect_to = S.connect_to
  let opened t = await_lwt (S.opened t)
  let closed t = await_lwt (S.closed t)
  let secure_transport = S.secure_transport
  let upgraded = S.upgraded
  let read t = await_lwt (S.read t)
  let read_all t = await_lwt (S.read_all t)
  let readable = S.readable
  let write t s = await_lwt (S.write t s)
  let close_write t = await_lwt (S.close_write t)
  let close t = await_lwt (S.close t)
  let start_tls = S.start_tls
  let to_any = S.to_any
  let of_any = S.of_any
end

module Rpc = struct
  module Method = Cloudflare_rpc.Method

  let implement m f =
    Cloudflare_rpc.implement m (fun ctx x -> to_lwt (fun () -> f ctx x))

  let implement_js name f =
    Cloudflare_rpc.implement_js name (fun ctx args ->
        to_lwt (fun () -> f ctx args))

  let call target m x = await_lwt (Cloudflare_rpc.call target m x)

  let call_js target name args =
    await_lwt (Cloudflare_rpc.call_js target name args)
end

module Service = struct
  type t = Cloudflare_worker.Service.t

  let of_env = Cloudflare_worker.Service.of_env
  let fetch t req = await_lwt (Cloudflare_worker.Service.fetch t req)
  let call t m x = await_lwt (Cloudflare_worker.Service.call t m x)

  let call_js t name args =
    await_lwt (Cloudflare_worker.Service.call_js t name args)
end

(* A pull function over an Lwt stream. *)
let pull_of_lwt_stream s () = await_lwt (Lwt_stream.get s)

module Kv = struct
  module Io = Io
  module B = Cloudflare_worker.Kv

  type t = B.t

  let of_env = B.of_env
  let get t k = await_lwt (B.get t k)
  let get_with_metadata t k = await_lwt (B.get_with_metadata t k)

  let put ?expiration ?expiration_ttl ?metadata t k v =
    await_lwt (B.put ?expiration ?expiration_ttl ?metadata t k v)

  let delete t k = await_lwt (B.delete t k)

  let list ?prefix ?limit ?cursor t =
    await_lwt (B.list ?prefix ?limit ?cursor t)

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
end

module R2 = struct
  module Io = Io
  module B = Cloudflare_worker.R2

  type t = B.t

  let of_env = B.of_env
  let head t k = await_lwt (B.head t k)
  let get t k = await_lwt (B.get t k)
  let put ?content_type t k v = await_lwt (B.put ?content_type t k v)
  let delete t k = await_lwt (B.delete t k)

  let list ?prefix ?delimiter ?limit ?cursor t =
    await_lwt (B.list ?prefix ?delimiter ?limit ?cursor t)

  let put_with_metadata ?content_type ~custom_metadata t k v =
    await_lwt (B.put_with_metadata ?content_type ~custom_metadata t k v)

  let custom_metadata t k = await_lwt (B.custom_metadata t k)
  let get_stream t k = await_lwt (B.get_stream t k)

  let put_stream ?content_type ?length t k s =
    await_lwt (B.put_stream ?content_type ?length t k s)

  type checksums = B.checksums = {
    md5 : string option;
    sha1 : string option;
    sha256 : string option;
    sha384 : string option;
    sha512 : string option;
  }

  type http_metadata = B.http_metadata = {
    content_type : string option;
    content_language : string option;
    content_disposition : string option;
    content_encoding : string option;
    cache_control : string option;
    cache_expiry : float option;
  }

  let http_metadata = B.http_metadata

  type range = B.range =
    | Bytes of { offset : float; length : float option }
    | Suffix of float

  type object_info = B.object_info = {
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

  let to_info = B.to_info
  let head_object t k = await_lwt (B.head_object t k)

  type conditional = B.conditional

  let conditional = B.conditional

  type 'body read = 'body B.read =
    | Body of object_info * 'body
    | Precondition_failed of object_info
    | Missing

  let get_object ?range ?only_if t k =
    await_lwt (B.get_object ?range ?only_if t k)

  let get_object_stream ?range ?only_if t k =
    await_lwt (B.get_object_stream ?range ?only_if t k)

  type checksum = B.checksum =
    | Md5 of string
    | Sha1 of string
    | Sha256 of string
    | Sha384 of string
    | Sha512 of string

  let put_object ?http_metadata ?custom_metadata ?checksum ?storage_class
      ?only_if t k v =
    await_lwt
      (B.put_object ?http_metadata ?custom_metadata ?checksum ?storage_class
         ?only_if t k v)

  let put_object_stream ?http_metadata ?custom_metadata ?checksum ?storage_class
      ?only_if ?length t k s =
    await_lwt
      (B.put_object_stream ?http_metadata ?custom_metadata ?checksum
         ?storage_class ?only_if ?length t k s)

  module Multipart = struct
    module M = B.Multipart

    type upload = M.upload
    type part = M.part = { part_number : int; etag : string }

    let create ?http_metadata ?custom_metadata ?storage_class t k =
      await_lwt (M.create ?http_metadata ?custom_metadata ?storage_class t k)

    let resume = M.resume
    let key = M.key
    let upload_id = M.upload_id
    let upload_part u n s = await_lwt (M.upload_part u n s)

    let upload_part_stream ?length u n s =
      await_lwt (M.upload_part_stream ?length u n s)

    let complete u parts = await_lwt (M.complete u parts)
    let abort u = await_lwt (M.abort u)
  end
end

module D1 = struct
  module Io = Io
  module B = Cloudflare_worker.D1

  type t = B.t

  let of_env = B.of_env
  let all ?params t row sql = await_lwt (B.all ?params t row sql)
  let first ?params t row sql = await_lwt (B.first ?params t row sql)
  let run ?params t sql = await_lwt (B.run ?params t sql)
  let batch t stmts = await_lwt (B.batch t stmts)
end

module Queues = struct
  module Io = Io
  module B = Cloudflare_worker.Queues

  type t = B.t

  let of_env = B.of_env
  let send ?delay_seconds t p = await_lwt (B.send ?delay_seconds t p)

  let send_batch ?delay_seconds t ps =
    await_lwt (B.send_batch ?delay_seconds t ps)

  let send_bytes ?delay_seconds t b =
    await_lwt (B.send_bytes ?delay_seconds t b)

  module Ext = Cloudflare_queues.Make_producer (struct
    module Io = Io

    type nonrec t = t

    let send = send
    let send_batch = send_batch
  end)

  let send_json = Ext.send_json
  let send_batch_json = Ext.send_batch_json
end

module Ai = struct
  module Io = Io
  module B = Cloudflare_worker.Ai

  type t = B.t

  let of_env = B.of_env
  let run t m x = await_lwt (B.run t m x)
  let run_json t m x = await_lwt (B.run_json t m x)
  let run_bytes t m x = await_lwt (B.run_bytes t m x)

  let stream_text t model input =
    let s, close = await_lwt (B.stream_text t model input) in
    (pull_of_lwt_stream s, close)
end

module Runner = struct
  module Io = Io

  type client = Cloudflare_lwt.Client.t

  let run client op = await_lwt (Cloudflare_lwt.Runner.run client op)
  let with_ = Cloudflare_lwt.Runner.with_
  let now = Cloudflare_lwt.Runner.now
  let sleep client d = await_lwt (Cloudflare_lwt.Runner.sleep client d)
end

let run_op client op =
  match Runner.run client op with
  | Ok v -> v
  | Error e -> raise (Cloudflare_runtime.Error e)

module Rest = struct
  module Kv = Cloudflare_services_rest.Kv.Make (Runner)

  module R2 = struct
    include Cloudflare_services_rest.R2.Make (Runner)

    (* Over Cloudflare_lwt's streaming, as JS streams (as the binding's). *)
    let get_stream t key =
      await_lwt
        (Lwt.catch
           (fun () ->
             Lwt.map
               (fun (d : Cloudflare_lwt.download) ->
                 Some
                   ( info_of_headers key d.headers,
                     Cloudflare_stream.of_lwt_stream ~on_cancel:d.close d.body
                   ))
               (Cloudflare_lwt.download (client t) (get_op t key)))
           (function
             | Cloudflare_runtime.Error
                 (Cloudflare_runtime.Api { status = 404; errors; _ })
               when not
                      (Cloudflare_services_rest.Common.is_missing_container
                         errors) ->
                 Lwt.return None
             | e -> Lwt.fail e))

    let put_stream ?content_type ?length t key s =
      ignore
        (await_lwt
           (Cloudflare_lwt.upload ?content_type ?length (client t)
              (Cloudflare_stream.to_lwt_stream s)
              (put_op t key)))
  end

  module D1 = Cloudflare_services_rest.D1.Make (Runner)
  module Queues = Cloudflare_services_rest.Queues.Make (Runner)

  module Ai = struct
    include Cloudflare_services_rest.Ai.Make (Runner)

    let stream_text t model input =
      let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
      let d = await_lwt (Cloudflare_lwt.download (client t) op) in
      let p = Cloudflare_ai.Text_stream.parser () in
      let pending = ref [] in
      let finished = ref false in
      let rec next () =
        match !pending with
        | x :: xs ->
            pending := xs;
            Some x
        | [] when !finished -> None
        | [] -> (
            match await_lwt (Lwt_stream.get d.body) with
            | Some chunk ->
                pending := Cloudflare_ai.Text_stream.feed p chunk;
                next ()
            | None ->
                finished := true;
                pending := Cloudflare_ai.Text_stream.finish p;
                next ())
      in
      (next, d.close)
  end
end
