type key = { name : string; expiration : float option; metadata : Jsont.json option }
type page = { keys : key list; cursor : string option }

module type S = sig
  module Io : Cloudflare_runtime.IO

  type t

  val get : t -> string -> string option Io.t
  val get_with_metadata : t -> string -> (string * Jsont.json option) option Io.t
  val put : ?expiration:float -> ?expiration_ttl:int -> ?metadata:Jsont.json -> t -> string -> string -> unit Io.t
  val delete : t -> string -> unit Io.t
  val list : ?prefix:string -> ?limit:int -> ?cursor:string -> t -> page Io.t
end

let check_limit = function
  | Some l when l < 10 || l > 1000 -> invalid_arg (Printf.sprintf "Cloudflare_kv.list: limit %d not in [10, 1000]" l)
  | _ -> ()

let json_of_string s =
  match Jsont_bytesrw.decode_string Jsont.json s with Ok j -> j | Error e -> failwith e

let json_to_string j =
  match Jsont_bytesrw.encode_string Jsont.json j with Ok s -> s | Error e -> failwith e

module Make (K : S) = struct
  include K

  let get_json kv codec key =
    K.Io.map
      (Option.map (fun s ->
           match Jsont_bytesrw.decode_string codec s with Ok v -> v | Error e -> failwith e))
      (K.get kv key)

  let put_json ?expiration ?expiration_ttl kv codec key v =
    match Jsont_bytesrw.encode_string codec v with
    | Ok s -> K.put ?expiration ?expiration_ttl kv key s
    | Error e -> K.Io.fail (Failure e)

  let fold_keys ?prefix kv f acc =
    let rec fold acc = function
      | [] -> K.Io.return acc
      | k :: ks -> K.Io.bind (f acc k) (fun acc -> fold acc ks)
    in
    let rec loop acc cursor =
      K.Io.bind (K.list ?prefix ?cursor kv) (fun page ->
          K.Io.bind (fold acc page.keys) (fun acc ->
              match page.cursor with Some c -> loop acc (Some c) | None -> K.Io.return acc))
    in
    loop acc None
end
