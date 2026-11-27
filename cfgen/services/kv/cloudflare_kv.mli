(** Workers KV, with one interface for both ways of reaching it:

    - {!module-type:S} implemented by [Kv_binding] (cfgen.kv.binding),
      over a KV binding, inside a Worker;
    - {!module-type:S} implemented by [Kv_rest] (cfgen.kv.rest), over the
      Cloudflare REST API, anywhere (natively or in a Worker).

    Code written against {!module-type:S} (or with {!Make}) runs with
    either. Values are byte strings. Failures are Lwt failures with
    exception [Cloudflare_lwt.Error]. *)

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
  type t
  (** A KV namespace. *)

  val get : t -> string -> string option Lwt.t
  (** [get kv key] is the value of [key], or [None] if there is none. *)

  val get_with_metadata : t -> string -> (string * Jsont.json option) option Lwt.t

  val put :
    ?expiration:float -> ?expiration_ttl:int -> ?metadata:Jsont.json -> t -> string -> string -> unit Lwt.t
  (** [put kv key value]. [expiration] is in seconds since the epoch,
      [expiration_ttl] in seconds from now (at least 60). *)

  val delete : t -> string -> unit Lwt.t
  (** Deleting a key that does not exist is not an error. *)

  val list : ?prefix:string -> ?limit:int -> ?cursor:string -> t -> page Lwt.t
  (** One page of keys, in lexicographic order. [limit] must be between 10
      and 1000 (default 1000): the REST API rejects smaller values, so both
      implementations do (with [Invalid_argument]). *)
end

(** Operations defined in terms of {!module-type:S}. *)
module Make (K : S) : sig
  include S with type t = K.t

  val get_json : t -> 'a Jsont.t -> string -> 'a option Lwt.t
  val put_json : ?expiration:float -> ?expiration_ttl:int -> t -> 'a Jsont.t -> string -> 'a -> unit Lwt.t

  val fold_keys : ?prefix:string -> t -> ('acc -> key -> 'acc Lwt.t) -> 'acc -> 'acc Lwt.t
  (** Over all the keys, following cursors. *)
end

(**/**)

val check_limit : int option -> unit Lwt.t
val json_of_string : string -> Jsont.json
val json_to_string : Jsont.json -> string
