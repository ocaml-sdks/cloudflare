(** Transport using the JavaScript [fetch] API (through Brr), for Workers
    and browsers, with js_of_ocaml or wasm_of_ocaml. Results are Brr
    futures; [Fut.to_promise] turns them into JavaScript promises, as
    expected from a Worker's [fetch] handler. *)

val run :
  ?base_url:string ->
  auth:Cloudflare_runtime.auth ->
  'a Cloudflare_runtime.op ->
  ('a, Cloudflare_runtime.error) result Fut.t

val all :
  ?base_url:string ->
  auth:Cloudflare_runtime.auth ->
  'a Cloudflare_runtime.page Cloudflare_runtime.op ->
  ('a list, Cloudflare_runtime.error) result Fut.t
(** All the items of a paginated list. *)
