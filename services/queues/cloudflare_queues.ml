type payload = [ `Text of string | `Json of Jsont.json ]
type body = [ payload | `Bytes of string ]

type message = {
  id : string;
  timestamp_ms : float;
  attempts : int;
  body : body;
}

module type Producer = sig
  module Io : Cloudflare_runtime.IO

  type t

  val send : ?delay_seconds:int -> t -> payload -> unit Io.t
  val send_batch : ?delay_seconds:int -> t -> payload list -> unit Io.t
end

module type Producer_ext = sig
  include Producer

  val send_json : ?delay_seconds:int -> t -> 'a Jsont.t -> 'a -> unit Io.t

  val send_batch_json :
    ?delay_seconds:int -> t -> 'a Jsont.t -> 'a list -> unit Io.t
end

let runtime_error e = Cloudflare_runtime.Error (Cloudflare_runtime.Runtime e)

let encode codec v =
  Result.map_error Cloudflare_runtime.json_error
    (Cloudflare_runtime.Tagged.protect (fun () -> Jsont.Json.encode' codec v))

(* A value its codec cannot encode is the caller's error, as for
   Cloudflare_worker.Response.json. *)
let unencodable e = Invalid_argument ("Cloudflare_queues.send_json: " ^ e)

module Make_producer (P : Producer) = struct
  include P

  let send_json ?delay_seconds q codec v =
    match encode codec v with
    | Ok j -> P.send ?delay_seconds q (`Json j)
    | Error e -> P.Io.fail (unencodable e)

  let send_batch_json ?delay_seconds q codec vs =
    let rec encode_all acc = function
      | [] -> Ok (List.rev acc)
      | v :: vs -> (
          match encode codec v with
          | Ok j -> encode_all (`Json j :: acc) vs
          | Error e -> Error e)
    in
    match encode_all [] vs with
    | Ok ps -> P.send_batch ?delay_seconds q ps
    | Error e -> P.Io.fail (unencodable e)
end

let json codec (m : message) =
  let decode j =
    Result.map_error Cloudflare_runtime.json_error
      (Cloudflare_runtime.Tagged.protect (fun () -> Jsont.Json.decode' codec j))
  in
  let result =
    match m.body with
    | `Json j -> decode j
    | `Text s -> (
        (* A JSON string delivered as text, or JSON pulled without its
           content type. *)
        match decode (Jsont.Json.string s) with
        | Ok v -> Ok v
        | Error e -> (
            match Cloudflare_runtime.decode_json codec s with
            | Ok v -> Ok v
            | Error _ -> Error e))
    | `Bytes _ ->
        Error "Cloudflare_queues.json: the message body is bytes, not JSON"
  in
  match result with Ok v -> v | Error e -> raise (runtime_error e)
