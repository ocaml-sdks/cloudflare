type payload = [ `Text of string | `Json of Jsont.json ]
type body = [ payload | `Bytes of string ]
type message = { id : string; timestamp_ms : float; attempts : int; body : body }

module type Producer = sig
  type t

  val send : ?delay_seconds:int -> t -> payload -> unit Lwt.t
  val send_batch : ?delay_seconds:int -> t -> payload list -> unit Lwt.t
end
