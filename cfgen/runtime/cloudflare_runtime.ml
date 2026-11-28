module String_map = Map.Make (String)

type meth = [ `GET | `POST | `PUT | `PATCH | `DELETE ]
type body = Json_body : 'a Jsont.t * 'a -> body | Raw_body of { content_type : string; data : string }
type raw = { status : int; headers : (string * string) list; body : string }

type 'a response =
  | Json : 'a Jsont.t -> 'a response
  | Text : string response
  | Empty : unit response
  | Raw : raw response

type 'a op = {
  meth : meth;
  path : string;
  query : (string * string) list;
  headers : (string * string) list;
  body : body option;
  response : 'a response;
}

let make ~meth ~path ?(query = []) ?(headers = []) ?body ~response () = { meth; path; query; headers; body; response }
let base_url = "https://api.cloudflare.com/client/v4"

let path_segment s =
  let b = Buffer.create (String.length s) in
  String.iter
    (fun c ->
      match c with
      | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' | '-' | '_' | '.' | '~' -> Buffer.add_char b c
      | c -> Printf.bprintf b "%%%02X" (Char.code c))
    s;
  Buffer.contents b

module Query = struct
  let opt name f = function None -> [] | Some v -> [ (name, f v) ]
  let list name f l = List.map (fun v -> (name, f v)) l
  let opt_list name f = function None -> [] | Some l -> list name f l

  let float f =
    if Float.is_integer f && Float.abs f < 1e15 then Printf.sprintf "%.0f" f
    else Printf.sprintf "%.17g" f

  (* Rare: object-valued query parameters, sent as JSON text. *)
  let json t v =
    match Jsont.Json.encode t v with
    | Ok j ->
        let b = Buffer.create 64 in
        let ppf = Format.formatter_of_buffer b in
        Format.pp_set_margin ppf max_int;
        Format.fprintf ppf "%a@?" Jsont.pp_json j;
        Buffer.contents b
    | Error e -> invalid_arg e
end

let lenient zero t =
  Jsont.map ~kind:"lenient"
    ~dec:(function Some v -> v | None -> zero)
    ~enc:Option.some (Jsont.option t)

(* Envelopes *)

let result_jsont ?zero t =
  let t, dec_absent = match zero with Some z -> (lenient z t, Some z) | None -> (t, None) in
  Jsont.Object.map ~kind:"response" Fun.id
  |> Jsont.Object.mem "result" t ?dec_absent ~enc:Fun.id
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let unit_result_jsont =
  Jsont.Object.map ~kind:"response" () |> Jsont.Object.skip_unknown |> Jsont.Object.finish

type page_info = {
  page : int option;
  per_page : int option;
  count : int option;
  total_count : int option;
  total_pages : int option;
  cursor : string option;
}

type 'a page = { items : 'a list; info : page_info option }

(* Counts are declared as JSON numbers. *)
let count = Jsont.map ~dec:Float.to_int ~enc:Float.of_int Jsont.number

let page_info_jsont =
  let mem name f obj =
    Jsont.Object.mem name (Jsont.option count) ~dec_absent:None ~enc_omit:Option.is_none ~enc:f obj
  in
  Jsont.Object.map ~kind:"result_info" (fun page per_page count total_count total_pages cursor ->
      { page; per_page; count; total_count; total_pages; cursor })
  |> mem "page" (fun i -> i.page)
  |> mem "per_page" (fun i -> i.per_page)
  |> mem "count" (fun i -> i.count)
  |> mem "total_count" (fun i -> i.total_count)
  |> mem "total_pages" (fun i -> i.total_pages)
  |> Jsont.Object.mem "cursor" (Jsont.option Jsont.string) ~dec_absent:None ~enc_omit:Option.is_none
       ~enc:(fun i -> i.cursor)
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let page_jsont t =
  Jsont.Object.map ~kind:"response" (fun items info -> { items; info })
  |> Jsont.Object.mem "result" (lenient [] (Jsont.list t)) ~dec_absent:[] ~enc:(fun p -> p.items)
  |> Jsont.Object.mem "result_info" (Jsont.option page_info_jsont) ~dec_absent:None
       ~enc_omit:Option.is_none ~enc:(fun p -> p.info)
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let set_query k v q = List.filter (fun (k', _) -> k' <> k) q @ [ (k, v) ]

let next_page op p =
  match p.info with
  | Some { cursor = Some c; _ } when c <> "" -> Some { op with query = set_query "cursor" c op.query }
  | Some { page = Some n; total_pages = Some t; _ } when n < t ->
      Some { op with query = set_query "page" (string_of_int (n + 1)) op.query }
  | _ -> None

module Untagged = struct
  type kind =
    | Object of string list * string list
    | Any_object
    | String
    | Enum of string list
    | Number
    | Integer
    | Bool
    | Array
    | Any
  type 'a case = Case : kind * 'b Jsont.t * ('b -> 'a) -> 'a case

  let case kind codec f = Case (kind, codec, f)

  (* Higher is tried first; None: not a candidate for this kind of value. *)
  let score (j : Jsont.json) (Case (kind, _, _)) =
    match (j, kind) with
    | Jsont.Object (mems, _), Object (known, required) ->
        let names = List.map (fun ((n, _), _) -> n) mems in
        let has_required = List.for_all (fun r -> List.mem r names) required in
        let overlap = List.length (List.filter (fun n -> List.mem n known) names) in
        let exact = has_required && overlap = List.length names in
        Some ((if exact then 3000000 else if has_required then 2000000 else 0) + overlap)
    | Jsont.Object _, Any_object -> Some 1000000
    | Jsont.String (s, _), Enum values -> if List.mem s values then Some 1000001 else None
    | Jsont.String _, String | Jsont.Number _, (Number | Integer) | Jsont.Bool _, Bool | Jsont.Array _, Array -> Some 1000000
    | _, Any -> Some 1
    | _ -> None

  let decode ~other cases j =
    let candidates =
      List.stable_sort (fun (a, _) (b, _) -> compare b a)
        (List.filter_map (fun c -> Option.map (fun s -> (s, c)) (score j c)) cases)
    in
    let rec try_ = function
      | [] -> other j
      | (_, Case (_, codec, f)) :: rest -> (
          match Jsont.Json.decode codec j with Ok v -> f v | Error _ -> try_ rest)
    in
    try_ candidates

  let encode codec v = match Jsont.Json.encode codec v with Ok j -> j | Error e -> invalid_arg e
end

module Tagged = struct
  type t = { name : string; tags : string Stack.t }

  let create ~name = { name; tags = Stack.create () }
  let pop t = Option.value ~default:"" (Stack.pop_opt t.tags)

  let tag_jsont t =
    Jsont.map ~kind:"tag"
      ~dec:(fun s ->
        Stack.push s t.tags;
        s)
      ~enc:(fun s -> if s = "" then pop t else s)
      Jsont.string

  let known t = ignore (pop t)

  let other t (j : Jsont.json) =
    let tag = pop t in
    match j with
    | Jsont.Object (mems, meta) ->
        Jsont.Object (((t.name, Jsont.Meta.none), Jsont.Json.string tag) :: mems, meta)
    | j -> j

  let encode_other t (j : Jsont.json) =
    match j with
    | Jsont.Object (mems, meta) ->
        let tag, rest = List.partition (fun ((n, _), _) -> n = t.name) mems in
        (match tag with (_, Jsont.String (s, _)) :: _ -> Stack.push s t.tags | _ -> Stack.push "" t.tags);
        Jsont.Object (rest, meta)
    | j ->
        Stack.push "" t.tags;
        j
end

(* Errors *)

type message = { code : int; message : string; documentation_url : string option }

type error =
  | Api of { status : int; errors : message list; messages : message list }
  | Unexpected of { status : int; reason : string; body : string }
  | Transport of string
  | Runtime of string

let message_jsont =
  Jsont.Object.map ~kind:"message" (fun code message documentation_url ->
      { code; message; documentation_url })
  |> Jsont.Object.mem "code" Jsont.int ~enc:(fun m -> m.code)
  |> Jsont.Object.mem "message" Jsont.string ~enc:(fun m -> m.message)
  |> Jsont.Object.opt_mem "documentation_url" Jsont.string ~enc:(fun m -> m.documentation_url)
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let failure_jsont =
  Jsont.Object.map ~kind:"failure" (fun errors messages -> (errors, messages))
  |> Jsont.Object.mem "errors" (Jsont.list message_jsont) ~dec_absent:[] ~enc:fst
  |> Jsont.Object.mem "messages" (Jsont.list message_jsont) ~dec_absent:[] ~enc:snd
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let pp_error ppf = function
  | Api { status; errors; _ } ->
      Format.fprintf ppf "HTTP %d" status;
      List.iter (fun m -> Format.fprintf ppf "; error %d: %s" m.code m.message) errors
  | Unexpected { status; reason; _ } -> Format.fprintf ppf "HTTP %d, unexpected response: %s" status reason
  | Transport msg -> Format.fprintf ppf "transport error: %s" msg
  | Runtime msg -> Format.fprintf ppf "%s" msg

(* Transports *)

type auth = Token of string | Key of { email : string; key : string }
type http_request = { meth : string; url : string; headers : (string * string) list; body : string option }

let query_encode s =
  let b = Buffer.create (String.length s) in
  String.iter
    (fun c ->
      match c with
      | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' | '-' | '_' | '.' | '~' -> Buffer.add_char b c
      | c -> Printf.bprintf b "%%%02X" (Char.code c))
    s;
  Buffer.contents b

let to_http ?(base_url = base_url) ~auth (op : _ op) =
  let meth = match op.meth with `GET -> "GET" | `POST -> "POST" | `PUT -> "PUT" | `PATCH -> "PATCH" | `DELETE -> "DELETE" in
  let query =
    match op.query with
    | [] -> ""
    | q -> "?" ^ String.concat "&" (List.map (fun (k, v) -> query_encode k ^ "=" ^ query_encode v) q)
  in
  let auth_headers =
    match auth with
    | Token t -> [ ("Authorization", "Bearer " ^ t) ]
    | Key { email; key } -> [ ("X-Auth-Email", email); ("X-Auth-Key", key) ]
  in
  let body, content_type =
    match op.body with
    | None -> (None, [])
    | Some (Json_body (t, v)) -> (
        match Jsont_bytesrw.encode_string t v with
        | Ok s -> (Some s, [ ("Content-Type", "application/json") ])
        | Error e -> invalid_arg ("Cloudflare_runtime.to_http: " ^ e))
    | Some (Raw_body { content_type; data }) -> (Some data, [ ("Content-Type", content_type) ])
  in
  (* An explicit header (e.g. a Content-Type parameter) replaces the
     default one. *)
  let lower = List.map (fun (k, _) -> String.lowercase_ascii k) op.headers in
  let content_type = List.filter (fun (k, _) -> not (List.mem (String.lowercase_ascii k) lower)) content_type in
  { meth; url = base_url ^ op.path ^ query; headers = auth_headers @ content_type @ op.headers; body }

let of_http : type a. ?headers:(string * string) list -> a op -> status:int -> string -> (a, error) result =
 fun ?(headers = []) op ~status body ->
  if status >= 200 && status < 300 then
    match op.response with
    | Json t -> (
        match Jsont_bytesrw.decode_string t body with
        | Ok v -> Ok v
        | Error reason -> Error (Unexpected { status; reason; body }))
    | Text -> Ok body
    | Empty -> Ok ()
    | Raw -> Ok { status; headers = List.map (fun (k, v) -> (String.lowercase_ascii k, v)) headers; body }
  else
    match Jsont_bytesrw.decode_string failure_jsont body with
    | Ok (errors, messages) -> Error (Api { status; errors; messages })
    | Error reason -> Error (Unexpected { status; reason; body })
