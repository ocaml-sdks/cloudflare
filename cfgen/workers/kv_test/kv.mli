(** Workers KV (hand-written; the target for the generator).

    A KV namespace bound to a Worker, e.g. [env.MY_KV]. Values are strings,
    bytes, or JSON. Keys are strings. *)

type t
(** A KV namespace binding. *)

include Jv.CONV with type t := t

(** {1 Reading} *)

val get_text : ?cache_ttl:int -> t -> string -> string option Fut.or_error
(** [get_text kv key] is the value of [key] as text, or [None] if absent.
    [cache_ttl] (seconds, at least 60) is how long the value may be cached
    at the edge. *)

val get_json : ?cache_ttl:int -> t -> 'a Jsont.t -> string -> 'a option Fut.or_error
(** [get_json kv codec key] decodes the value of [key] with [codec]. *)

val get_bytes : ?cache_ttl:int -> t -> string -> string option Fut.or_error
(** [get_bytes kv key] is the raw value of [key] (an [ArrayBuffer] on the JS
    side), as an OCaml string of bytes. *)

val get_stream : ?cache_ttl:int -> t -> string -> Jv.t option Fut.or_error
(** The value as a JS [ReadableStream] (Brr has no binding for it). *)

val get_texts : ?cache_ttl:int -> t -> string list -> (string * string option) list Fut.or_error
(** Several keys at once (at most 100). *)

type 'a with_metadata = {
  value : 'a option;
  metadata : Jv.t option;  (** Arbitrary JSON metadata set by {!put}. *)
  cache_status : string option;
}

val get_text_with_metadata : ?cache_ttl:int -> t -> string -> string with_metadata Fut.or_error

(** {1 Writing} *)

type value = [ `Text of string | `Bytes of string | `Stream of Jv.t ]

val put :
  ?expiration:float ->
  ?expiration_ttl:int ->
  ?metadata:Jv.t ->
  t ->
  string ->
  value ->
  unit Fut.or_error
(** [put kv key value] stores [value] under [key].
    [expiration]: absolute expiry, in seconds since the epoch (a [float]:
    current timestamps do not fit a 31-bit OCaml [int]).
    [expiration_ttl]: expiry in seconds from now (at least 60). *)

val delete : t -> string -> unit Fut.or_error

(** {1 Listing} *)

type key = { name : string; expiration : float option; metadata : Jv.t option }

type list_result = {
  keys : key list;
  list_complete : bool;
  cursor : string option;  (** To fetch the next page, when not complete. *)
  cache_status : string option;
}

val list : ?limit:int -> ?prefix:string -> ?cursor:string -> t -> list_result Fut.or_error
(** Keys in lexicographic order, at most [limit] (default and maximum 1000). *)
