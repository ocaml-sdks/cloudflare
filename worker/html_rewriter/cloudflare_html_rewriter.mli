(** HTMLRewriter: rewriting HTML as it streams through a Worker, with CSS
    selectors.

    {[
      let rewrite response =
        Cloudflare_html_rewriter.(
          create ()
          |> on "a[href^='http:']" ~element:(fun a ->
                 Element.set_attribute a "rel" "nofollow";
                 Lwt.return_unit)
          |> on "script" ~element:(fun s -> Element.remove s; Lwt.return_unit)
          |> transform response)
    ]}

    Handlers may wait (e.g. for a fetch): the rewriter suspends the stream
    until their thread terminates. Handlers that return an already
    terminated thread ([Lwt.return_unit]) cost no promise. The objects
    handed to handlers are only valid during the call (and until its
    thread terminates). An exception in a handler makes the response body
    fail: as the status and headers are already sent, the body is cut
    short where the handler failed (locally, [wrangler dev] answers 500
    instead). *)

type t

val create : unit -> t

(** What to insert: text (escaped), HTML (as is), or a stream (e.g. a
    fetched fragment), read as text or HTML. *)
type content = Text of string | Html of string | Stream of { stream : Cloudflare_stream.t; html : bool }

module End_tag : sig
  type t

  val name : t -> string
  val set_name : t -> string -> unit
  val before : t -> content -> unit
  val after : t -> content -> unit
  val remove : t -> unit
end

module Element : sig
  type t

  val tag_name : t -> string
  (** Lowercase. *)

  val set_tag_name : t -> string -> unit
  val namespace_uri : t -> string
  val attributes : t -> (string * string) list
  val attribute : t -> string -> string option
  val has_attribute : t -> string -> bool
  val set_attribute : t -> string -> string -> unit
  val remove_attribute : t -> string -> unit

  val before : t -> content -> unit
  (** Before the start tag. *)

  val after : t -> content -> unit
  (** After the end tag. *)

  val prepend : t -> content -> unit
  (** After the start tag. *)

  val append : t -> content -> unit
  (** Before the end tag. *)

  val replace : t -> content -> unit
  val set_inner_content : t -> content -> unit
  val remove : t -> unit
  val remove_and_keep_content : t -> unit
  val removed : t -> bool

  val on_end_tag : t -> (End_tag.t -> unit Lwt.t) -> unit
  (** A handler for the element's end tag (none for void elements). *)
end

(** A piece of text: a text node may come in several chunks. *)
module Text_chunk : sig
  type t

  val text : t -> string
  val last_in_text_node : t -> bool
  val before : t -> content -> unit
  val after : t -> content -> unit
  val replace : t -> content -> unit
  val remove : t -> unit
  val removed : t -> bool
end

(** Comments ([Stream] content is not allowed: [Invalid_argument]). *)
module Comment : sig
  type t

  val text : t -> string
  val set_text : t -> string -> unit
  val before : t -> content -> unit
  val after : t -> content -> unit
  val replace : t -> content -> unit
  val remove : t -> unit
  val removed : t -> bool
end

module Doctype : sig
  type t

  val name : t -> string option
  val public_id : t -> string option
  val system_id : t -> string option
end

module Document_end : sig
  type t

  val append : t -> content -> unit
  (** [Stream] content is not allowed: [Invalid_argument]. *)
end

val on :
  ?element:(Element.t -> unit Lwt.t) ->
  ?comments:(Comment.t -> unit Lwt.t) ->
  ?text:(Text_chunk.t -> unit Lwt.t) ->
  string ->
  t ->
  t
(** [on selector ~element rw]: handlers for the elements matching a CSS
    selector ([div.main > p], [a[href]], [img:not([alt])], …), and for the
    comments and text inside them. Raises [Cloudflare_lwt.Error] if the
    selector is invalid. *)

val on_document :
  ?doctype:(Doctype.t -> unit Lwt.t) ->
  ?comments:(Comment.t -> unit Lwt.t) ->
  ?text:(Text_chunk.t -> unit Lwt.t) ->
  ?end_:(Document_end.t -> unit Lwt.t) ->
  t ->
  t
(** Handlers for the whole document. *)

val transform : t -> Cloudflare_worker.response -> Cloudflare_worker.response
(** A response whose body is rewritten as it is read (status and headers
    are kept; [Content-Length] is dropped). *)
