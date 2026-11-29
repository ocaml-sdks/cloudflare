(** R2 object storage, with one interface for both ways of reaching it:
    [Cloudflare_worker.R2] (cloudflare-worker), over an R2 bucket binding inside a
    Worker, and [Cloudflare_services_lwt.R2] / [Cloudflare_services_eio.R2] /
    [Cloudflare_services_async.R2], over the Cloudflare REST API, anywhere.
    {!module-type:Cloudflare_r2.S} is what both support: for instance,
    setting custom metadata is only possible through the binding
    ([Cloudflare_worker.R2.put_with_metadata]).

    Bodies are byte strings here; all implementations also stream
    ([Cloudflare_worker.R2.get_stream], [Cloudflare_services_lwt.R2.get_stream],
    …). Failures are failures of [Io] with exception
    {!Cloudflare_runtime.Error}. *)

type info = {
  key : string;
  size : float;
      (** Bytes (0 if unknown, e.g. a chunked REST [get_stream] response without
          [Content-Length]). A float: sizes above 1 GiB overflow OCaml ints
          under wasm_of_ocaml. *)
  etag : string;  (** Without quotes. *)
  content_type : string option;
}

type page = {
  objects : info list;
  prefixes : string list;  (** With [~delimiter]: the "directories". *)
  cursor : string option;  (** [None] on the last page. *)
}

module type S = sig
  module Io : Cloudflare_runtime.IO
  (** E.g. [Cloudflare_lwt.Io] for the Lwt implementations. *)

  type t
  (** A bucket. *)

  val head : t -> string -> info option Io.t
  val get : t -> string -> (info * string) option Io.t
  val put : ?content_type:string -> t -> string -> string -> unit Io.t
  val delete : t -> string -> unit Io.t
  (** Deleting a missing object is not an error. *)

  val list : ?prefix:string -> ?delimiter:string -> ?limit:int -> ?cursor:string -> t -> page Io.t
  (** [limit]: 1 to 1000. *)
end

(**/**)

val unquote : string -> string
