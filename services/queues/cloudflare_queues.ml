type payload = [ `Text of string | `Json of Jsont.json ]
type body = [ payload | `Bytes of string ]
type message = { id : string; timestamp_ms : float; attempts : int; body : body }

module type Producer = sig
  module Io : Cloudflare_runtime.IO

  type t

  val send : ?delay_seconds:int -> t -> payload -> unit Io.t
  val send_batch : ?delay_seconds:int -> t -> payload list -> unit Io.t
end
