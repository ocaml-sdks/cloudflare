(** HTMLRewriter: rewriting HTML as it streams through a Worker.

    A {b rewriter} edits an HTML response while it passes through the
    Worker, without waiting for the whole page. Handlers, chosen by CSS
    selectors, are called on the elements, comments and text of the page,
    and change them. This handler fetches a page, marks its outgoing links
    [nofollow], and removes its scripts:
    {[
      let rewrite req _env _ctx =
        let open Lwt.Syntax in
        let module H = Cloudflare_html_rewriter in
        let rewriter =
          H.create ()
          |> H.on "a[href^='http:']" ~element:(fun a ->
                 H.Element.set_attribute a "rel" "nofollow";
                 Lwt.return ())
          |> H.on "script" ~element:(fun s -> H.Element.remove s; Lwt.return ())
        in
        let+ page = Cloudflare_worker.fetch req in
        H.transform rewriter page
    ]}

    A handler can wait, for a [fetch] for instance: the rewriter holds the
    stream back until the handler's promise resolves. The values that a
    handler receives, such as an {!Element.t}, can be used only until then.

    An exception in a handler makes the response body fail. On Cloudflare,
    the status and headers have been sent by then, so the client sees a
    200 with a body cut short where the handler failed. [wrangler dev]
    answers with a 500 instead. The functions of this module raise
    [Cloudflare_lwt.Error] when the runtime refuses a call. *)

type t
(** A rewriter: a set of handlers. *)

val create : unit -> t
(** A rewriter without handlers. *)

(** What to insert into the page. [Text] is escaped, so that it shows as
    it is written; [Html] is inserted as it is. [Stream] is read from a
    stream, such as a fetched fragment, as HTML if [html] is [true], as
    text otherwise. *)
type content = Text of string | Html of string | Stream of { stream : Cloudflare_stream.t; html : bool }

(** The end tag of an element, which a handler given to
    {!Element.on_end_tag} receives. *)
module End_tag : sig
  type t
  (** An end tag. *)

  val name : t -> string
  (** The tag's name. *)

  val set_name : t -> string -> unit
  (** Renames the tag. *)

  val before : t -> content -> unit
  (** Inserts content before the end tag. *)

  val after : t -> content -> unit
  (** Inserts content after the end tag. *)

  val remove : t -> unit
  (** Removes the end tag. *)
end

(** Elements, which [element] handlers receive. *)
module Element : sig
  type t
  (** An element. *)

  val tag_name : t -> string
  (** The tag's name, in lowercase, such as ["div"]. *)

  val set_tag_name : t -> string -> unit
  (** Renames the tag. *)

  val namespace_uri : t -> string
  (** The element's namespace URI, which tells HTML elements from SVG and
      MathML ones. *)

  val attributes : t -> (string * string) list
  (** The element's attributes, as pairs of a name and a value. *)

  val attribute : t -> string -> string option
  (** [attribute e name] is the value of the attribute [name], or [None]
      if there is none. *)

  val has_attribute : t -> string -> bool
  (** Whether the element has an attribute of this name. *)

  val set_attribute : t -> string -> string -> unit
  (** [set_attribute e name v] sets the attribute [name] to [v], adding it
      if needed. *)

  val remove_attribute : t -> string -> unit
  (** Removes an attribute. *)

  val before : t -> content -> unit
  (** Inserts content before the start tag. *)

  val after : t -> content -> unit
  (** Inserts content after the end tag. *)

  val prepend : t -> content -> unit
  (** Inserts content after the start tag. *)

  val append : t -> content -> unit
  (** Inserts content before the end tag. *)

  val replace : t -> content -> unit
  (** Replaces the element, with its content, by the given content. *)

  val set_inner_content : t -> content -> unit
  (** Replaces what is between the start and end tags. *)

  val remove : t -> unit
  (** Removes the element and its content. *)

  val remove_and_keep_content : t -> unit
  (** Removes the start and end tags, and keeps what is between them. *)

  val removed : t -> bool
  (** Whether an earlier handler removed or replaced the element. *)

  val on_end_tag : t -> (End_tag.t -> unit Lwt.t) -> unit
  (** [on_end_tag e f] calls [f] on the element's end tag. Void elements,
      such as [<br>], have none. *)
end

(** Pieces of text, which [text] handlers receive. The text between two
    tags can arrive in several chunks, as the page streams through the
    Worker, so a handler that needs it whole must put the chunks
    together. *)
module Text_chunk : sig
  type t
  (** A chunk of text. *)

  val text : t -> string
  (** The chunk's text. The last chunk of a text may be empty. *)

  val last_in_text_node : t -> bool
  (** Whether this is the last chunk of its text. *)

  val before : t -> content -> unit
  (** Inserts content before the chunk. *)

  val after : t -> content -> unit
  (** Inserts content after the chunk. *)

  val replace : t -> content -> unit
  (** Replaces the chunk. *)

  val remove : t -> unit
  (** Removes the chunk. *)

  val removed : t -> bool
  (** Whether an earlier handler removed or replaced the chunk. *)
end

(** HTML comments, which [comments] handlers receive. The functions that
    insert content take [Text] and [Html] only: they raise
    [Invalid_argument] for [Stream]. *)
module Comment : sig
  type t
  (** A comment. *)

  val text : t -> string
  (** The comment's text, without [<!--] and [-->]. *)

  val set_text : t -> string -> unit
  (** Replaces the comment's text. *)

  val before : t -> content -> unit
  (** Inserts content before the comment. *)

  val after : t -> content -> unit
  (** Inserts content after the comment. *)

  val replace : t -> content -> unit
  (** Replaces the comment. *)

  val remove : t -> unit
  (** Removes the comment. *)

  val removed : t -> bool
  (** Whether an earlier handler removed or replaced the comment. *)
end

(** The doctype of a page, which a [doctype] handler receives. *)
module Doctype : sig
  type t
  (** A doctype. *)

  val name : t -> string option
  (** The doctype's name, ["html"] for an HTML page. *)

  val public_id : t -> string option
  (** The doctype's public identifier, if any. *)

  val system_id : t -> string option
  (** The doctype's system identifier, if any. *)
end

(** The end of a page, which an [end_] handler receives. *)
module Document_end : sig
  type t
  (** The end of the page. *)

  val append : t -> content -> unit
  (** Adds content at the end of the page. Raises [Invalid_argument] for
      [Stream] content. *)
end

val on :
  ?element:(Element.t -> unit Lwt.t) ->
  ?comments:(Comment.t -> unit Lwt.t) ->
  ?text:(Text_chunk.t -> unit Lwt.t) ->
  string ->
  t ->
  t
(** [on selector ~element rw] adds handlers to [rw], and returns it: they
    are called on the elements that match the CSS selector [selector],
    such as [div.main > p], [a[href]] or [img:not([alt])], and on the
    comments and text inside them. Raises [Cloudflare_lwt.Error] if the
    selector is invalid. *)

val on_document :
  ?doctype:(Doctype.t -> unit Lwt.t) ->
  ?comments:(Comment.t -> unit Lwt.t) ->
  ?text:(Text_chunk.t -> unit Lwt.t) ->
  ?end_:(Document_end.t -> unit Lwt.t) ->
  t ->
  t
(** [on_document rw] adds handlers for the whole page to [rw], and returns
    it: for its doctype, all its comments and text, and its end. *)

val transform : t -> Cloudflare_worker.response -> Cloudflare_worker.response
(** [transform rw r] is the response [r], with its body rewritten by [rw]
    as it is read. The status and headers stay the same, except for
    [Content-Length], which is dropped. *)
