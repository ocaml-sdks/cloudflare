(** Rate limiting, through a rate limiting binding, in a Worker.

    A rate limiting binding, declared under [ratelimits] in the wrangler
    configuration, counts requests per key, and allows a given number of
    them per period of 10 or 60 seconds. Each Cloudflare location counts
    on its own, and the limit is approximate. *)

type t
(** A rate limiter. *)

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "LIMITER"] is the rate limiter bound as [LIMITER] in the
    Worker's environment. Nothing is checked until the first call. *)

val limit : ?delta:int -> t -> string -> bool Lwt.t
(** [limit rl key] counts a request for [key], such as a client's address
    or a user's id, and is [true] if the request is within the limit.
    [delta] is how much the request counts, 1 by default. *)
