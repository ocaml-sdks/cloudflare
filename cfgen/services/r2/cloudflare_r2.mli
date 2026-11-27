(** R2 object storage, with one interface for both ways of reaching it:
    [R2_binding] (cfgen.r2.binding), over an R2 bucket binding inside a
    Worker, and [R2_rest] (cfgen.r2.rest), over the Cloudflare REST API,
    anywhere. {!module-type:S} is what both support: for instance, setting
    custom metadata is only possible through the binding
    ([R2_binding.put_with_metadata]).

    Bodies are byte strings (no streaming yet). Failures are Lwt failures
    with exception [Cloudflare_lwt.Error]. *)

type info = {
  key : string;
  size : float;  (** Bytes. A float: sizes above 1 GiB overflow OCaml ints under wasm_of_ocaml. *)
  etag : string;  (** Without quotes. *)
  content_type : string option;
}

type page = {
  objects : info list;
  prefixes : string list;  (** With [~delimiter]: the "directories". *)
  cursor : string option;  (** [None] on the last page. *)
}

module type S = sig
  type t
  (** A bucket. *)

  val head : t -> string -> info option Lwt.t
  val get : t -> string -> (info * string) option Lwt.t
  val put : ?content_type:string -> t -> string -> string -> unit Lwt.t
  val delete : t -> string -> unit Lwt.t
  (** Deleting a missing object is not an error. *)

  val list : ?prefix:string -> ?delimiter:string -> ?limit:int -> ?cursor:string -> t -> page Lwt.t
  (** [limit]: 1 to 1000. *)
end

val unquote : string -> string
(**/**)
