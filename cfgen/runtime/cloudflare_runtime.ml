module String_map = Map.Make (String)

type meth = [ `GET | `POST | `PUT | `PATCH | `DELETE ]
module Multipart = struct
  type file = { filename : string option; content_type : string option; data : string }

  let file ?filename ?content_type data = { filename; content_type; data }

  type part = string * file

  let text name data = (name, { filename = None; content_type = None; data })

  let json name t v =
    match Jsont_bytesrw.encode_string t v with
    | Ok data -> (name, { filename = None; content_type = Some "application/json"; data })
    | Error e -> invalid_arg ("Cloudflare_runtime.Multipart.json: " ^ e)

  let by_filename name f = ((match f.filename with Some n -> n | None -> name), f)

  let contains ~sub s =
    let n = String.length sub and m = String.length s in
    let rec matches i j = j = n || (s.[i + j] = sub.[j] && matches i (j + 1)) in
    let rec at i = i + n <= m && (matches i 0 || at (i + 1)) in
    at 0

  (* Names and filenames are quoted strings: escape quotes and line breaks
     as browsers do. *)
  let quote s =
    let b = Buffer.create (String.length s + 2) in
    Buffer.add_char b '"';
    String.iter
      (function
        | '"' -> Buffer.add_string b "%22"
        | '\r' -> Buffer.add_string b "%0D"
        | '\n' -> Buffer.add_string b "%0A"
        | c -> Buffer.add_char b c)
      s;
    Buffer.add_char b '"';
    Buffer.contents b

  (* Deterministic: the first candidate that occurs in no part. *)
  let boundary parts =
    let occurs b =
      let has = contains ~sub:b in
      List.exists
        (fun (name, f) ->
          has name || has f.data
          || Option.fold ~none:false ~some:has f.filename
          || Option.fold ~none:false ~some:has f.content_type)
        parts
    in
    let rec go i =
      let b = "cfgen-" ^ Digest.to_hex (Digest.string (string_of_int i)) in
      if occurs b then go (i + 1) else b
    in
    go 0

  let encode parts =
    let boundary = boundary parts in
    let b = Buffer.create 1024 in
    List.iter
      (fun (name, f) ->
        Printf.bprintf b "--%s\r\nContent-Disposition: form-data; name=%s" boundary (quote name);
        Option.iter (fun n -> Printf.bprintf b "; filename=%s" (quote n)) f.filename;
        Buffer.add_string b "\r\n";
        Option.iter (fun ct -> Printf.bprintf b "Content-Type: %s\r\n" ct) f.content_type;
        Buffer.add_string b "\r\n";
        Buffer.add_string b f.data;
        Buffer.add_string b "\r\n")
      parts;
    Printf.bprintf b "--%s--\r\n" boundary;
    ("multipart/form-data; boundary=" ^ boundary, Buffer.contents b)
end

type body =
  | Json_body : 'a Jsont.t * 'a -> body
  | Raw_body of { content_type : string; data : string }
  | Multipart_body of Multipart.part list
  | Form_body of (string * string) list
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

type auth = Token of string | Key of { email : string; key : string } | Service_key of string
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

(* "%%VERSION_NUM%%" is replaced by dune subst in releases. *)
let version =
  let v = "%%VERSION_NUM%%" in
  if String.length v >= 2 && String.sub v 0 2 = "%%" then "dev" else v

let default_user_agent = Printf.sprintf "cloudflare-ocaml/%s (OCaml %s)" version Sys.ocaml_version

let to_http ?(base_url = base_url) ?user_agent ~auth (op : _ op) =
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
    | Service_key k -> [ ("X-Auth-User-Service-Key", k) ]
  in
  let body, content_type =
    match op.body with
    | None -> (None, [])
    | Some (Json_body (t, v)) -> (
        match Jsont_bytesrw.encode_string t v with
        | Ok s -> (Some s, [ ("Content-Type", "application/json") ])
        | Error e -> invalid_arg ("Cloudflare_runtime.to_http: " ^ e))
    | Some (Raw_body { content_type; data }) -> (Some data, [ ("Content-Type", content_type) ])
    | Some (Multipart_body parts) ->
        let content_type, data = Multipart.encode parts in
        (Some data, [ ("Content-Type", content_type) ])
    | Some (Form_body fields) ->
        ( Some (String.concat "&" (List.map (fun (k, v) -> query_encode k ^ "=" ^ query_encode v) fields)),
          [ ("Content-Type", "application/x-www-form-urlencoded") ] )
  in
  (* An explicit header (e.g. a Content-Type parameter) replaces the
     default one. *)
  let lower = List.map (fun (k, _) -> String.lowercase_ascii k) op.headers in
  let content_type = List.filter (fun (k, _) -> not (List.mem (String.lowercase_ascii k) lower)) content_type in
  let user_agent =
    if List.mem "user-agent" lower then []
    else
      [ ("User-Agent", match user_agent with Some app -> app ^ " " ^ default_user_agent | None -> default_user_agent) ]
  in
  { meth; url = base_url ^ op.path ^ query; headers = auth_headers @ content_type @ user_agent @ op.headers; body }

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

exception Error of error

let () =
  Printexc.register_printer (function
    | Error e -> Some (Format.asprintf "Cloudflare error: %a" pp_error e)
    | _ -> None)

let make_op = make

module Retry = struct
  let retryable_status s = s = 408 || s = 409 || s = 429 || s >= 500

  type t = { max_retries : int; initial_delay : float; max_delay : float; retryable : int -> bool }

  let default = { max_retries = 2; initial_delay = 0.5; max_delay = 8.; retryable = retryable_status }
  let none = { default with max_retries = 0 }

  let make ?(max_retries = default.max_retries) ?(initial_delay = default.initial_delay) ?(max_delay = default.max_delay)
      ?(retryable = retryable_status) () =
    { max_retries; initial_delay; max_delay; retryable }

  (* Days since 1970-01-01 of a date of the proleptic Gregorian calendar
     (H. Hinnant's days_from_civil). *)
  let days_from_civil y m d =
    let y = if m <= 2 then y - 1 else y in
    let era = (if y >= 0 then y else y - 399) / 400 in
    let yoe = y - (era * 400) in
    let mp = (m + 9) mod 12 in
    let doy = (((153 * mp) + 2) / 5) + d - 1 in
    let doe = (yoe * 365) + (yoe / 4) - (yoe / 100) + doy in
    (era * 146097) + doe - 719468

  let months = [ "Jan"; "Feb"; "Mar"; "Apr"; "May"; "Jun"; "Jul"; "Aug"; "Sep"; "Oct"; "Nov"; "Dec" ]

  (* An HTTP date (IMF-fixdate, "Sun, 06 Nov 1994 08:49:37 GMT"), as
     seconds since the epoch. Floats: wasm_of_ocaml's ints are 31-bit. *)
  let http_date s =
    try
      Scanf.sscanf (String.trim s) "%_s %d %s %d %d:%d:%d GMT" (fun d mon y h mi sec ->
          let rec index i = function [] -> None | m :: r -> if m = mon then Some i else index (i + 1) r in
          Option.map
            (fun m ->
              (float (days_from_civil y m d) *. 86400.) +. float ((h * 3600) + (mi * 60) + sec))
            (index 1 months))
    with _ -> None

  let header headers name =
    Option.map snd (List.find_opt (fun (k, _) -> String.lowercase_ascii k = name) headers)

  (* retry-after-ms (milliseconds), then Retry-After: seconds, or an HTTP
     date (with [now]). *)
  let retry_after ?now headers =
    let non_negative d = if d >= 0. then Some d else None in
    match Option.bind (header headers "retry-after-ms") (fun v -> float_of_string_opt (String.trim v)) with
    | Some ms -> non_negative (ms /. 1000.)
    | None -> (
        match header headers "retry-after" with
        | None -> None
        | Some v -> (
            match float_of_string_opt (String.trim v) with
            | Some d -> non_negative d
            | None -> (
                match (now, http_date v) with
                | Some now, Some t -> Some (Float.max 0. (t -. now))
                | _ -> None)))

  (* Seeded on first use, in each domain: Workers forbid generating random
     values at global scope (module initialisation), and the first retry
     happens inside a handler. *)
  let rng = Domain.DLS.new_key (fun () -> Random.State.make_self_init ())

  (* Exponential backoff with jitter (between 75% and 100% of the delay). *)
  let backoff t attempt =
    let d = Float.min t.max_delay (t.initial_delay *. (2. ** float (attempt - 1))) in
    d *. (1. -. Random.State.float (Domain.DLS.get rng) 0.25)

  let delay t ~attempt ~retry_after =
    if attempt > t.max_retries then None
    else Some (match retry_after with Some d -> Float.min d t.max_delay | None -> backoff t attempt)

  let decode ?(retryable = retryable_status) ?now ~headers op ~status body =
    match of_http ~headers op ~status body with
    | Ok v -> `Ok v
    | Error e when retryable status -> `Retry (e, retry_after ?now headers)
    | Error e -> `Fail e

  let raw_op = make_op ~meth:`GET ~path:"" ~response:Raw ()

  let failure ~headers ~status body =
    match of_http ~headers raw_op ~status body with
    | Error e -> e
    | Ok _ -> Unexpected { status; reason = "unexpected status"; body }

  let timed_out timeout = Transport (Printf.sprintf "timed out after %gs" timeout)
end

module Auth = struct
  let from_env ?(getenv = Sys.getenv_opt) () =
    let get k = match getenv k with Some v when String.trim v <> "" -> Some (String.trim v) | _ -> None in
    match (get "CLOUDFLARE_API_TOKEN", get "CLOUDFLARE_API_KEY", get "CLOUDFLARE_EMAIL") with
    | Some t, _, _ -> Some (Token t)
    | None, Some key, Some email -> Some (Key { email; key })
    | _ -> Option.map (fun k -> Service_key k) (get "CLOUDFLARE_API_USER_SERVICE_KEY")
end

module Log = struct
  type event =
    | Request of { meth : string; url : string; attempt : int }
    | Response of { meth : string; url : string; attempt : int; status : int; duration : float }
    | Retry of { meth : string; url : string; attempt : int; delay : float; error : error }
    | Failure of { meth : string; url : string; attempt : int; error : error }

  let pp ppf = function
    | Request { meth; url; attempt } ->
        Format.fprintf ppf "%s %s%s" meth url (if attempt > 1 then Printf.sprintf " (attempt %d)" attempt else "")
    | Response { meth; url; status; duration; _ } -> Format.fprintf ppf "%s %s: %d in %.3fs" meth url status duration
    | Retry { meth; url; attempt; delay; error } ->
        Format.fprintf ppf "%s %s: attempt %d failed (%a), retrying in %.2fs" meth url attempt pp_error error delay
    | Failure { meth; url; attempt; error } ->
        Format.fprintf ppf "%s %s: failed after %d attempt%s: %a" meth url attempt (if attempt > 1 then "s" else "")
          pp_error error

  let to_stderr e = Format.eprintf "[cloudflare] %a@." pp e

  let from_env ?(getenv = Sys.getenv_opt) () =
    match Option.map String.lowercase_ascii (getenv "CLOUDFLARE_LOG") with
    | Some "debug" -> Some to_stderr
    | Some "info" -> Some (function (Retry _ | Failure _) as e -> to_stderr e | Request _ | Response _ -> ())
    | _ -> None

  let default = lazy (from_env ())
  let resolve = function Some f -> Some f | None -> Lazy.force default
end

module Config = struct
  type t = {
    auth : auth;
    base_url : string option;
    timeout : float;
    retry : Retry.t;
    log : (Log.event -> unit) option;
    user_agent : string option;
  }

  let make ?base_url ?(timeout = 60.) ?(retry = Retry.default) ?log ?user_agent auth =
    { auth; base_url; timeout; retry; log = Log.resolve log; user_agent }

  let from_env ?(getenv = Sys.getenv_opt) ?timeout ?retry ?log ?user_agent () =
    match Auth.from_env ~getenv () with
    | None ->
        failwith
          "Cloudflare_runtime.Config.from_env: set CLOUDFLARE_API_TOKEN (or CLOUDFLARE_API_KEY and CLOUDFLARE_EMAIL, \
           or CLOUDFLARE_API_USER_SERVICE_KEY)"
    | Some auth ->
        let log = match log with Some _ -> log | None -> Log.from_env ~getenv () in
        make ?base_url:(getenv "CLOUDFLARE_BASE_URL") ?timeout ?retry ?log ?user_agent auth
end

module type IO = sig
  type 'a t

  val return : 'a -> 'a t
  val bind : 'a t -> ('a -> 'b t) -> 'b t
  val map : ('a -> 'b) -> 'a t -> 'b t

  val fail : exn -> 'a t
  (** A failure with this exception. *)

  val catch : (unit -> 'a t) -> (exn -> 'a t) -> 'a t
  (** [catch f h] is [f ()], or [h e] if it fails with [e]. *)
end

module type RUNNER = sig
  module Io : IO

  type client
  (** What requests need besides the operation: [unit] for
      [Cloudflare_lwt] and [Cloudflare_async], a [Cloudflare_eio.t] for
      [Cloudflare_eio]. *)

  val run : ?base_url:string -> auth:auth -> client -> 'a op -> ('a, error) result Io.t
  (** Run an operation, with the runner's default retries and timeout. *)
end
