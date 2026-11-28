(** The rate limiting binding ([ratelimits] in the wrangler
    configuration): a limit of requests per period (10 or 60 s), per key,
    counted in each Cloudflare location. *)

type t

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t

val limit : ?delta:int -> t -> string -> bool Lwt.t
(** [limit rl key]: add [delta] (default 1) to the key's counter; [true]
    if the request is within the limit. *)
