(** D1 through a D1 binding, inside a Worker. *)

include Cloudflare_d1.S with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
