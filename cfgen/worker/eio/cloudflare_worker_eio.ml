module P = Js_of_ocaml_eio.Eio_promise

module Io = struct
  type 'a t = 'a

  let return x = x
  let bind x f = f x
  let map f x = f x
  let fail e = raise e

  let catch f h =
    match f () with v -> v | exception (Eio.Cancel.Cancelled _ as e) -> raise e | exception e -> h e
end

let await p = P.await p

(* Resolved from the callbacks of the JavaScript calls behind [p], made by
   this fiber, hence in its context. *)
let await_lwt p =
  match Lwt.state p with
  | Lwt.Return v -> v
  | Lwt.Fail e -> raise e
  | Lwt.Sleep -> Eio_js_backend.await ~setup:(fun ~resolve ~reject -> Lwt.on_any p resolve reject) ~cancel:ignore

(* [f ()] in a new group of fibers, as an Lwt promise, with its exception
   kept as is. *)
let to_lwt f =
  Lwt.bind
    (Js_of_ocaml_lwt.Promise.to_lwt (P.run (fun () -> match f () with v -> Ok v | exception e -> Error e)))
    (function Ok v -> Lwt.return v | Error e -> Lwt.fail e)

let run ?fetch ?methods ?scheduled ?queue () =
  let h3 f a b c = to_lwt (fun () -> f a b c) in
  Cloudflare_worker.run ?fetch:(Option.map h3 fetch) ?methods ?scheduled:(Option.map h3 scheduled)
    ?queue:(Option.map h3 queue) ()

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

  let chunk_of_uint8array v = Typed_array.String.of_uint8Array (Js.Unsafe.coerce v)

  let reader s =
    let r = Js.Unsafe.meth_call (Cloudflare_stream.to_any s) "getReader" [||] in
    fun () ->
      let res = await (Promise.of_any (Js.Unsafe.meth_call r "read" [||])) in
      if Js.to_bool (Js.Unsafe.get res "done") then None else Some (chunk_of_uint8array (Js.Unsafe.get res "value"))

  let fold f acc s =
    let next = reader s in
    let rec loop acc = match next () with None -> acc | Some c -> loop (f acc c) in
    loop acc

  let iter f s = fold (fun () c -> f c) () s
  let to_string s = String.concat "" (List.rev (fold (fun l c -> c :: l) [] s))
  let of_chunks next = Cloudflare_stream.of_chunks (fun () -> to_lwt next)

  (* Without cstruct's C primitives, which wasm_of_ocaml lacks (cstruct
     only provides them in JavaScript, for js_of_ocaml). *)
  let new_buffer n = Cstruct.of_bigarray (Bigarray.Array1.create Bigarray.char Bigarray.c_layout n)
  let buffer_to_string buf n = String.init n (Cstruct.get_char buf)

  module Source = struct
    type t = { next : unit -> string option; mutable pending : string; mutable off : int }

    let read_methods = []

    let rec single_read t buf =
      if t.off >= String.length t.pending then (
        match t.next () with
        | None -> raise End_of_file
        | Some c ->
            t.pending <- c;
            t.off <- 0;
            single_read t buf)
      else
        let k = min (Cstruct.length buf) (String.length t.pending - t.off) in
        for i = 0 to k - 1 do
          Cstruct.set_char buf i t.pending.[t.off + i]
        done;
        t.off <- t.off + k;
        k
  end

  let to_source s =
    let ops = Eio.Flow.Pi.source (module Source) in
    Eio.Resource.T ({ Source.next = reader s; pending = ""; off = 0 }, ops)

  let of_source flow =
    let buf = new_buffer 65536 in
    of_chunks (fun () ->
        match Eio.Flow.single_read flow buf with
        | n -> Some (buffer_to_string buf n)
        | exception End_of_file -> None)
end

module Websocket = struct
  module S = Cloudflare_worker.Websocket

  type t = S.t
  type message = S.message = Text of string | Binary of string
  type ready_state = S.ready_state = Connecting | Open | Closing | Closed
  type close_event = S.close_event = { code : int; reason : string; was_clean : bool }

  let pair = S.pair
  let accept = S.accept
  let send = S.send
  let close = S.close
  let ready_state = S.ready_state
  let on_message t f = S.on_message t (fun m -> to_lwt (fun () -> f m))
  let on_close t f = S.on_close t (fun e -> to_lwt (fun () -> f e))
  let on_error t f = S.on_error t (fun e -> to_lwt (fun () -> f e))
  let set_attachment = S.set_attachment
  let attachment = S.attachment
  let of_response = S.of_response

  let connect ?headers ?fetch url =
    await_lwt (S.connect ?headers ?fetch:(Option.map (fun f r -> to_lwt (fun () -> f r)) fetch) url)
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

module Rpc = struct
  module Method = Cloudflare_rpc.Method

  let implement m f = Cloudflare_rpc.implement m (fun ctx x -> to_lwt (fun () -> f ctx x))
  let implement_js name f = Cloudflare_rpc.implement_js name (fun ctx args -> to_lwt (fun () -> f ctx args))
  let call target m x = await_lwt (Cloudflare_rpc.call target m x)
  let call_js target name args = await_lwt (Cloudflare_rpc.call_js target name args)
end

module Service = struct
  type t = Service_binding.t

  let of_env = Service_binding.of_env
  let fetch t req = await_lwt (Service_binding.fetch t req)
  let call t m x = await_lwt (Service_binding.call t m x)
  let call_js t name args = await_lwt (Service_binding.call_js t name args)
end

(* A pull function over an Lwt stream. *)
let pull_of_lwt_stream s () = await_lwt (Lwt_stream.get s)

module Kv = struct
  module Io = Io
  module B = Kv_binding

  type t = B.t

  let of_env = B.of_env
  let get t k = await_lwt (B.get t k)
  let get_with_metadata t k = await_lwt (B.get_with_metadata t k)
  let put ?expiration ?expiration_ttl ?metadata t k v = await_lwt (B.put ?expiration ?expiration_ttl ?metadata t k v)
  let delete t k = await_lwt (B.delete t k)
  let list ?prefix ?limit ?cursor t = await_lwt (B.list ?prefix ?limit ?cursor t)
end

module R2 = struct
  module Io = Io
  module B = R2_binding

  type t = B.t

  let of_env = B.of_env
  let head t k = await_lwt (B.head t k)
  let get t k = await_lwt (B.get t k)
  let put ?content_type t k v = await_lwt (B.put ?content_type t k v)
  let delete t k = await_lwt (B.delete t k)
  let list ?prefix ?delimiter ?limit ?cursor t = await_lwt (B.list ?prefix ?delimiter ?limit ?cursor t)

  let put_with_metadata ?content_type ~custom_metadata t k v =
    await_lwt (B.put_with_metadata ?content_type ~custom_metadata t k v)

  let custom_metadata t k = await_lwt (B.custom_metadata t k)
  let get_stream t k = await_lwt (B.get_stream t k)
  let put_stream ?content_type ?length t k s = await_lwt (B.put_stream ?content_type ?length t k s)
end

module D1 = struct
  module Io = Io
  module B = D1_binding

  type t = B.t

  let of_env = B.of_env
  let all ?params t row sql = await_lwt (B.all ?params t row sql)
  let first ?params t row sql = await_lwt (B.first ?params t row sql)
  let run ?params t sql = await_lwt (B.run ?params t sql)
  let batch t stmts = await_lwt (B.batch t stmts)
end

module Queue = struct
  module Io = Io
  module B = Queue_binding

  type t = B.t

  let of_env = B.of_env
  let send ?delay_seconds t p = await_lwt (B.send ?delay_seconds t p)
  let send_batch ?delay_seconds t ps = await_lwt (B.send_batch ?delay_seconds t ps)
  let send_bytes ?delay_seconds t b = await_lwt (B.send_bytes ?delay_seconds t b)
end

module Ai = struct
  module Io = Io
  module B = Ai_binding

  type t = B.t

  let of_env = B.of_env
  let run t m x = await_lwt (B.run t m x)
  let run_json t m x = await_lwt (B.run_json t m x)
  let run_bytes t m x = await_lwt (B.run_bytes t m x)
  let stream_text t model input = pull_of_lwt_stream (await_lwt (B.stream_text t model input))
end

module Runner = struct
  module Io = Io

  type client = unit

  let run ?base_url ~auth () op = await_lwt (Cloudflare_lwt.Runner.run ?base_url ~auth () op)
end

let run_op ?base_url ~auth op =
  match Runner.run ?base_url ~auth () op with Ok v -> v | Error e -> raise (Cloudflare_runtime.Error e)

module Rest = struct
  module Kv = Cloudflare_services_rest.Kv.Make (Runner)
  module R2 = Cloudflare_services_rest.R2.Make (Runner)
  module D1 = Cloudflare_services_rest.D1.Make (Runner)
  module Queue = Cloudflare_services_rest.Queues.Make (Runner)
  module Ai = struct
    include Cloudflare_services_rest.Ai.Make (Runner)

    let stream_text t model input =
      let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
      let d = await_lwt (Cloudflare_lwt.download ?base_url:(base_url t) ~auth:(auth t) op) in
      let p = Cloudflare_ai.Text_stream.parser () in
      pull_of_lwt_stream (Lwt_stream.flatten (Lwt_stream.map (fun c -> Cloudflare_ai.Text_stream.feed p c) d.body))
  end
end
