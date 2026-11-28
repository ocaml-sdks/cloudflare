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

let run ?fetch ?scheduled ?queue () =
  let h3 f a b c = to_lwt (fun () -> f a b c) in
  Cloudflare_worker.run ?fetch:(Option.map h3 fetch) ?scheduled:(Option.map h3 scheduled)
    ?queue:(Option.map h3 queue) ()

let wait_until ctx f = Cloudflare_worker.wait_until ctx (to_lwt f)
let fetch req = await_lwt (Cloudflare_worker.fetch req)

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
  module Ai = Cloudflare_services_rest.Ai.Make (Runner)
end
