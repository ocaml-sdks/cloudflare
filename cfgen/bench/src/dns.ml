(* The shape of a "list DNS records" response, decoded two ways. *)

type record_type = A | AAAA | CNAME | TXT | MX

type record = {
  id : string;
  name : string;
  type_ : record_type;
  content : string;
  proxiable : bool;
  proxied : bool;
  ttl : int;
  priority : int option;
  comment : string option;
  tags : string list;
  created_on : string;
  modified_on : string;
}

type message = { code : int; message : string }

type result_info = {
  page : int;
  per_page : int;
  count : int;
  total_count : int;
  total_pages : int;
}

type response = {
  success : bool;
  errors : message list;
  messages : message list;
  result : record list;
  result_info : result_info option;
}

let record_types = [ ("A", A); ("AAAA", AAAA); ("CNAME", CNAME); ("TXT", TXT); ("MX", MX) ]

(* ---- jsont: one description for both directions ---- *)

module Jsont_codec = struct
  let record_type = Jsont.enum ~kind:"record type" record_types

  let record =
    Jsont.Object.map ~kind:"DNS record"
      (fun id name type_ content proxiable proxied ttl priority comment tags
           created_on modified_on ->
        { id; name; type_; content; proxiable; proxied; ttl; priority; comment;
          tags; created_on; modified_on })
    |> Jsont.Object.mem "id" Jsont.string ~enc:(fun r -> r.id)
    |> Jsont.Object.mem "name" Jsont.string ~enc:(fun r -> r.name)
    |> Jsont.Object.mem "type" record_type ~enc:(fun r -> r.type_)
    |> Jsont.Object.mem "content" Jsont.string ~enc:(fun r -> r.content)
    |> Jsont.Object.mem "proxiable" Jsont.bool ~enc:(fun r -> r.proxiable)
    |> Jsont.Object.mem "proxied" Jsont.bool ~enc:(fun r -> r.proxied)
    |> Jsont.Object.mem "ttl" Jsont.int ~enc:(fun r -> r.ttl)
    |> Jsont.Object.opt_mem "priority" Jsont.int ~enc:(fun r -> r.priority)
    |> Jsont.Object.mem "comment" (Jsont.option Jsont.string) ~dec_absent:None
         ~enc:(fun r -> r.comment)
    |> Jsont.Object.mem "tags" (Jsont.list Jsont.string) ~dec_absent:[]
         ~enc:(fun r -> r.tags)
    |> Jsont.Object.mem "created_on" Jsont.string ~enc:(fun r -> r.created_on)
    |> Jsont.Object.mem "modified_on" Jsont.string ~enc:(fun r -> r.modified_on)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let message =
    Jsont.Object.map ~kind:"message" (fun code message -> { code; message })
    |> Jsont.Object.mem "code" Jsont.int ~enc:(fun m -> m.code)
    |> Jsont.Object.mem "message" Jsont.string ~enc:(fun m -> m.message)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let result_info =
    Jsont.Object.map ~kind:"result info"
      (fun page per_page count total_count total_pages ->
        { page; per_page; count; total_count; total_pages })
    |> Jsont.Object.mem "page" Jsont.int ~enc:(fun r -> r.page)
    |> Jsont.Object.mem "per_page" Jsont.int ~enc:(fun r -> r.per_page)
    |> Jsont.Object.mem "count" Jsont.int ~enc:(fun r -> r.count)
    |> Jsont.Object.mem "total_count" Jsont.int ~enc:(fun r -> r.total_count)
    |> Jsont.Object.mem "total_pages" Jsont.int ~enc:(fun r -> r.total_pages)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let response =
    Jsont.Object.map ~kind:"DNS records list response"
      (fun success errors messages result result_info ->
        { success; errors; messages; result; result_info })
    |> Jsont.Object.mem "success" Jsont.bool ~enc:(fun r -> r.success)
    |> Jsont.Object.mem "errors" (Jsont.list message) ~enc:(fun r -> r.errors)
    |> Jsont.Object.mem "messages" (Jsont.list message) ~enc:(fun r -> r.messages)
    |> Jsont.Object.mem "result" (Jsont.list record) ~enc:(fun r -> r.result)
    |> Jsont.Object.opt_mem "result_info" result_info ~enc:(fun r -> r.result_info)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish
end

(* ---- yojson: tree walking, in the style ocaml-smithy generates ---- *)

module Yojson_codec = struct
  open Yojson.Safe.Util

  let opt f = function `Null -> None | j -> Some (f j)
  let mem_opt k j f = match member k j with `Null -> None | v -> Some (f v)

  let record_type j =
    let s = to_string j in
    match List.assoc_opt s record_types with
    | Some t -> t
    | None -> raise (Type_error ("unknown record type " ^ s, j))

  let record j =
    {
      id = member "id" j |> to_string;
      name = member "name" j |> to_string;
      type_ = member "type" j |> record_type;
      content = member "content" j |> to_string;
      proxiable = member "proxiable" j |> to_bool;
      proxied = member "proxied" j |> to_bool;
      ttl = member "ttl" j |> to_int;
      priority = mem_opt "priority" j to_int;
      comment = member "comment" j |> opt to_string;
      tags = (match member "tags" j with `Null -> [] | l -> convert_each to_string l);
      created_on = member "created_on" j |> to_string;
      modified_on = member "modified_on" j |> to_string;
    }

  let message j =
    { code = member "code" j |> to_int; message = member "message" j |> to_string }

  let result_info j =
    {
      page = member "page" j |> to_int;
      per_page = member "per_page" j |> to_int;
      count = member "count" j |> to_int;
      total_count = member "total_count" j |> to_int;
      total_pages = member "total_pages" j |> to_int;
    }

  let response j =
    {
      success = member "success" j |> to_bool;
      errors = member "errors" j |> convert_each message;
      messages = member "messages" j |> convert_each message;
      result = member "result" j |> convert_each record;
      result_info = mem_opt "result_info" j result_info;
    }

  let decode_string s = response (Yojson.Safe.from_string s)
end

let summary r =
  Printf.sprintf "%d records, %d proxied, %d with comments"
    (List.length r.result)
    (List.length (List.filter (fun x -> x.proxied) r.result))
    (List.length (List.filter (fun x -> x.comment <> None) r.result))

(* Run [f] for about [budget] seconds, in batches of [batch] calls (the
   JS/wasm clock has a 1 ms resolution). Reports the minimum and median
   time per call over the batches. *)
let bench ?(budget = 2.0) ?(batch = 10) name f =
  ignore (Sys.opaque_identity (f ()));
  let t0 = Unix.gettimeofday () in
  let times = ref [] in
  while Unix.gettimeofday () -. t0 < budget do
    let t = Unix.gettimeofday () in
    for _ = 1 to batch do
      ignore (Sys.opaque_identity (f ()))
    done;
    times := ((Unix.gettimeofday () -. t) /. float batch) :: !times
  done;
  let a = Array.of_list !times in
  Array.sort compare a;
  Printf.printf "  %-48s min %7.2f ms  median %7.2f ms  (%d batches)\n%!" name
    (1000. *. a.(0)) (1000. *. a.(Array.length a / 2)) (Array.length a)

let read_file f = In_channel.with_open_bin f In_channel.input_all
