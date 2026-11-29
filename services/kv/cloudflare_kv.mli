(** Workers KV, with one interface for both ways of reaching it:

    - {!module-type:S} implemented by [Cloudflare_worker.Kv] (cloudflare-worker),
      over a KV binding, inside a Worker;
    - {!module-type:S} implemented by [Cloudflare_services_lwt.Kv] (cloudflare-services-lwt), over the
      Cloudflare REST API, anywhere (natively or in a Worker).

    Code written against {!module-type:S} (or with {!Make}) runs with
    either. {!module-type:S} is also implemented over the REST API with Eio
    and Async ([Cloudflare_services_eio.Kv],
    [Cloudflare_services_async.Kv]): each implementation's [Io] is its I/O
    library. Values are byte strings. Failures are failures of [Io] with
    exception {!Cloudflare_runtime.Error}. *)

type key = {
  name : string;
  expiration : float option;  (** Seconds since the epoch. *)
  metadata : Jsont.json option;
}

type page = {
  keys : key list;
  cursor : string option;  (** [None] on the last page. *)
}

module type S = sig
  module Io : Cloudflare_runtime.IO
  (** E.g. [Cloudflare_lwt.Io] for the Lwt implementations: they match
      [S with type 'a Io.t = 'a Lwt.t]. *)

  type t
  (** A KV namespace. *)

  val get : t -> string -> string option Io.t
  (** [get kv key] is the value of [key], or [None] if there is none. *)

  val get_with_metadata : t -> string -> (string * Jsont.json option) option Io.t

  val put :
    ?expiration:float -> ?expiration_ttl:int -> ?metadata:Jsont.json -> t -> string -> string -> unit Io.t
  (** [put kv key value]. [expiration] is in seconds since the epoch
      (truncated to integer seconds), [expiration_ttl] in seconds from now
      (at least 60). *)

  val delete : t -> string -> unit Io.t
  (** Deleting a key that does not exist is not an error. *)

  val list : ?prefix:string -> ?limit:int -> ?cursor:string -> t -> page Io.t
  (** One page of keys, in lexicographic order. [limit] must be between 10
      and 1000 (default 1000): the REST API rejects smaller values, so both
      implementations do (with [Invalid_argument]). *)
end

(** {!module-type:S} and operations defined in terms of it, which the
    instances ([Cloudflare_worker.Kv], [Cloudflare_services_lwt.Kv], ...)
    have. *)
module type Ext = sig
  include S

  val get_json : t -> 'a Jsont.t -> string -> 'a option Io.t
  (** A value stored as JSON. Fails with [Cloudflare_runtime.Error
      (Runtime _)] if it does not decode. *)

  val put_json :
    ?expiration:float -> ?expiration_ttl:int -> ?metadata:Jsont.json -> t -> 'a Jsont.t -> string -> 'a -> unit Io.t

  val fold_keys : ?prefix:string -> t -> ('acc -> key -> 'acc Io.t) -> 'acc -> 'acc Io.t
  (** Over all the keys, following cursors. *)
end

(** The operations of {!module-type:Ext}, for another implementation of
    {!module-type:S}. *)
module Make (K : S) : Ext with module Io = K.Io and type t = K.t

(**/**)

val check_limit : int option -> unit
(** Raises [Invalid_argument]. *)

val json_of_string : string -> Jsont.json
val json_to_string : Jsont.json -> string
