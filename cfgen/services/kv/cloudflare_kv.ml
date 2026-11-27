type key = { name : string; expiration : float option; metadata : Jsont.json option }
type page = { keys : key list; cursor : string option }

module type S = sig
  type t

  val get : t -> string -> string option Lwt.t
  val get_with_metadata : t -> string -> (string * Jsont.json option) option Lwt.t
  val put : ?expiration:float -> ?expiration_ttl:int -> ?metadata:Jsont.json -> t -> string -> string -> unit Lwt.t
  val delete : t -> string -> unit Lwt.t
  val list : ?prefix:string -> ?limit:int -> ?cursor:string -> t -> page Lwt.t
end

let check_limit = function
  | Some l when l < 10 || l > 1000 ->
      Lwt.fail (Invalid_argument (Printf.sprintf "Cloudflare_kv.list: limit %d not in [10, 1000]" l))
  | _ -> Lwt.return ()

let json_of_string s =
  match Jsont_bytesrw.decode_string Jsont.json s with Ok j -> j | Error e -> failwith e

let json_to_string j =
  match Jsont_bytesrw.encode_string Jsont.json j with Ok s -> s | Error e -> failwith e

module Make (K : S) = struct
  include K

  let get_json kv codec key =
    Lwt.map
      (Option.map (fun s ->
           match Jsont_bytesrw.decode_string codec s with Ok v -> v | Error e -> failwith e))
      (K.get kv key)

  let put_json ?expiration ?expiration_ttl kv codec key v =
    match Jsont_bytesrw.encode_string codec v with
    | Ok s -> K.put ?expiration ?expiration_ttl kv key s
    | Error e -> Lwt.fail (Failure e)

  let fold_keys ?prefix kv f acc =
    let rec loop acc cursor =
      Lwt.bind (K.list ?prefix ?cursor kv) (fun page ->
          Lwt.bind
            (List.fold_left (fun acc k -> Lwt.bind acc (fun acc -> f acc k)) (Lwt.return acc) page.keys)
            (fun acc -> match page.cursor with Some c -> loop acc (Some c) | None -> Lwt.return acc))
    in
    loop acc None
end
