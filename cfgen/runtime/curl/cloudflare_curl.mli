(** Native transport, using libcurl (through ezcurl). Calls are blocking
    (direct style); no concurrency library is involved. *)

val run :
  ?client:Ezcurl.t ->
  ?base_url:string ->
  auth:Cloudflare_runtime.auth ->
  'a Cloudflare_runtime.op ->
  ('a, Cloudflare_runtime.error) result
(** Send the request and decode the response. *)

val fold_pages :
  ?client:Ezcurl.t ->
  ?base_url:string ->
  auth:Cloudflare_runtime.auth ->
  ('acc -> 'a Cloudflare_runtime.page -> 'acc) ->
  'acc ->
  'a Cloudflare_runtime.page Cloudflare_runtime.op ->
  ('acc, Cloudflare_runtime.error) result
(** Fetch all the pages of a paginated list, in order. *)

val all :
  ?client:Ezcurl.t ->
  ?base_url:string ->
  auth:Cloudflare_runtime.auth ->
  'a Cloudflare_runtime.page Cloudflare_runtime.op ->
  ('a list, Cloudflare_runtime.error) result
(** All the items of a paginated list. *)
