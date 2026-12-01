(* Cloudflare's API on top of Openapi_runtime: its base URL, response
   envelope, credentials, errors, transport helpers, retries, logs and
   settings. *)

include Openapi_runtime

let base_url = "https://api.cloudflare.com/client/v4"

(* Envelopes *)

let result_jsont ?zero t =
  let t, dec_absent = match zero with Some z -> (lenient z t, Some z) | None -> (t, None) in
  Jsont.Object.map ~kind:"response" Fun.id
  |> Jsont.Object.mem "result" t ?dec_absent ~enc:Fun.id
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let unit_result_jsont =
  Jsont.Object.map ~kind:"response" () |> Jsont.Object.skip_unknown |> Jsont.Object.finish

(* [result_info], leniently: its members vary between operations. The next
   page's cursor is in [cursor], [cursors.after], [next_cursor] or
   [next_page_token]. *)
let page_info_of_json (j : Jsont.json) =
  let find o name = match o with Jsont.Object (m, _) -> List.find_map (fun ((n, _), v) -> if n = name then Some v else None) m | _ -> None in
  let int name = match find j name with Some (Jsont.Number (f, _)) when Float.is_integer f -> Some (Float.to_int f) | _ -> None in
  let str o name = match find o name with Some (Jsont.String (s, _)) when s <> "" -> Some s | _ -> None in
  let cursor =
    match str j "cursor" with
    | Some c -> Some c
    | None -> (
        match Option.bind (find j "cursors") (fun c -> str c "after") with
        | Some c -> Some c
        | None -> ( match str j "next_cursor" with Some c -> Some c | None -> str j "next_page_token"))
  in
  {
    page = int "page";
    per_page = int "per_page";
    count = int "count";
    total_count = int "total_count";
    total_pages = int "total_pages";
    cursor;
    raw = j;
  }

let page_info_jsont = Jsont.map ~kind:"result_info" ~dec:page_info_of_json ~enc:(fun i -> i.raw) Jsont.json

let page_jsont t =
  Jsont.Object.map ~kind:"response" (fun items info -> { items; info })
  |> Jsont.Object.mem "result" (lenient [] (Jsont.list t)) ~dec_absent:[] ~enc:(fun p -> p.items)
  |> Jsont.Object.mem "result_info" (Jsont.option page_info_jsont) ~dec_absent:None
       ~enc_omit:Option.is_none ~enc:(fun p -> p.info)
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

(* Errors *)

type message = { code : int; message : string; documentation_url : string option }

type error =
  | Api of { status : int; errors : message list; messages : message list }
  | Status of { status : int; kind : string option; message : string; body : string }
  | Unexpected of { status : int; reason : string; body : string }
  | Transport of string
  | Runtime of string

let message_jsont =
  Jsont.Object.map ~kind:"message" (fun code message documentation_url ->
      { code; message; documentation_url })
  |> Jsont.Object.mem "code" Jsont.int ~enc:(fun m -> m.code)
  |> Jsont.Object.mem "message" Jsont.string ~enc:(fun m -> m.message)
  |> Jsont.Object.mem "documentation_url" (Jsont.option Jsont.string) ~dec_absent:None
       ~enc_omit:Option.is_none ~enc:(fun m -> m.documentation_url)
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let failure_jsont =
  let raw =
    Jsont.Object.map ~kind:"failure" (fun success errors messages -> (success, errors, messages))
    |> Jsont.Object.mem "success" (Jsont.option Jsont.bool) ~dec_absent:None ~enc_omit:Option.is_none
         ~enc:(fun (s, _, _) -> s)
    |> Jsont.Object.mem "errors" (Jsont.option (Jsont.list message_jsont)) ~dec_absent:None
         ~enc_omit:Option.is_none ~enc:(fun (_, e, _) -> e)
    |> Jsont.Object.mem "messages" (Jsont.option (Jsont.list message_jsont)) ~dec_absent:None
         ~enc_omit:Option.is_none ~enc:(fun (_, _, m) -> m)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish
  in
  Jsont.map ~kind:"failure"
    ~dec:(fun (success, errors, messages) ->
      if success = Some false || errors <> None then
        (Option.value ~default:[] errors, Option.value ~default:[] messages)
      else Jsont.Error.msg Jsont.Meta.none "not a Cloudflare error envelope")
    ~enc:(fun (errors, messages) -> (Some false, Some errors, Some messages))
    raw

let pp_error ppf = function
  | Api { status; errors; _ } ->
      Format.fprintf ppf "HTTP %d" status;
      List.iter (fun m -> Format.fprintf ppf "; error %d: %s" m.code m.message) errors
  | Status { status; kind; message; _ } ->
      Format.fprintf ppf "HTTP %d%s: %s" status (match kind with Some k -> ", " ^ k | None -> "") message
  | Unexpected { status; reason; _ } -> Format.fprintf ppf "HTTP %d, unexpected response: %s" status reason
  | Transport msg -> Format.fprintf ppf "transport error: %s" msg
  | Runtime msg -> Format.fprintf ppf "%s" msg

(* Transports *)

type auth =
  | Token of string
  | Key of { email : string; key : string }
  | Service_key of string
  | Headers of (string * string) list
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

let strip_trailing_slash s =
  let rec go i = if i > 0 && s.[i - 1] = '/' then go (i - 1) else String.sub s 0 i in
  go (String.length s)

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
    | Headers h -> h
  in
  let body, content_type =
    match op.body with
    | None -> (None, [])
    | Some (Json_body (t, v)) -> (
        match Tagged.protect (fun () -> Jsont_bytesrw.encode_string t v) with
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
  (* An operation's header (e.g. a Content-Type parameter) replaces the
     credentials' and the default ones; a credentials' header (Headers)
     replaces a default one. *)
  let names l = List.map (fun (k, _) -> String.lowercase_ascii k) l in
  let without l hs = List.filter (fun (k, _) -> not (List.mem (String.lowercase_ascii k) (names l))) hs in
  let auth_headers = without op.headers auth_headers in
  let content_type = without (op.headers @ auth_headers) content_type in
  let user_agent =
    without (op.headers @ auth_headers)
      [ ("User-Agent", match user_agent with Some app -> app ^ " " ^ default_user_agent | None -> default_user_agent) ]
  in
  let headers = auth_headers @ content_type @ user_agent @ op.headers in
  List.iter
    (fun (k, v) ->
      check_header_name ~what:"Cloudflare_runtime.to_http" k;
      check_header_value ~what:"Cloudflare_runtime.to_http" v)
    headers;
  let base_url = strip_trailing_slash base_url in
  { meth; url = base_url ^ op.path ^ query; headers; body }

(* What errors keep of a body, and of a decoding error (jsont styles its
   messages with ANSI escapes, which do not belong in logs). *)
let max_error_body = 65536

let error_body body =
  if String.length body <= max_error_body then body else String.sub body 0 max_error_body

let unexpected ~status ~reason body = Unexpected { status; reason = plain reason; body = error_body body }

(* The general forms of error bodies: {"error": {"type": T, "message": M}}
   (Anthropic's, among others; a top-level "message" if the error object
   has none), {"error": M}, {"message": M}, and FastAPI's {"detail": M}. *)
let status_error ~status body =
  let mem k = function Jsont.Object (m, _) -> List.find_map (fun ((n, _), v) -> if n = k then Some v else None) m | _ -> None in
  let str = function Some (Jsont.String (s, _)) -> Some s | _ -> None in
  match Jsont_bytesrw.decode_string Jsont.json body with
  | Error _ -> None
  | Ok j -> (
      let top = match str (mem "message" j) with Some m -> Some m | None -> str (mem "detail" j) in
      let found =
        match mem "error" j with
        | Some (Jsont.Object _ as e) -> (
            match (str (mem "message" e), top) with
            | Some m, _ | None, Some m -> Some (str (mem "type" e), m)
            | None, None -> None)
        | Some (Jsont.String (m, _)) -> Some (None, m)
        | _ -> Option.map (fun m -> (None, m)) top
      in
      match found with
      | Some (kind, message) -> Some (Status { status; kind; message; body = error_body body })
      | None -> None)

(* The value of [param] in the URL of a Link header's rel="next" entry:
   <https://api.github.com/repos/o/r/issues?per_page=2&page=3>; rel="next". *)
let link_cursor link param =
  let pct s =
    let b = Buffer.create (String.length s) in
    let n = String.length s in
    let rec go i =
      if i < n then
        if s.[i] = '%' && i + 2 < n then (
          match int_of_string_opt ("0x" ^ String.sub s (i + 1) 2) with
          | Some c -> Buffer.add_char b (Char.chr c); go (i + 3)
          | None -> Buffer.add_char b s.[i]; go (i + 1))
        else (
          Buffer.add_char b (if s.[i] = '+' then ' ' else s.[i]);
          go (i + 1))
    in
    go 0;
    Buffer.contents b
  in
  let entries = String.split_on_char ',' link in
  List.find_map
    (fun e ->
      match (String.index_opt e '<', String.index_opt e '>') with
      | Some i, Some j when j > i ->
          let url = String.sub e (i + 1) (j - i - 1) and attrs = String.sub e (j + 1) (String.length e - j - 1) in
          let is_next =
            List.exists
              (fun a ->
                match String.split_on_char '=' (String.trim a) with
                | [ "rel"; v ] -> List.mem "next" (String.split_on_char ' ' (String.trim (String.map (function '"' -> ' ' | c -> c) v)))
                | _ -> false)
              (String.split_on_char ';' attrs)
          in
          if not is_next then None
          else
            Option.bind (String.index_opt url '?') (fun q ->
                List.find_map
                  (fun kv ->
                    match String.index_opt kv '=' with
                    | Some k when pct (String.sub kv 0 k) = param ->
                        let v = pct (String.sub kv (k + 1) (String.length kv - k - 1)) in
                        if v = "" then None else Some v
                    | _ -> None)
                  (String.split_on_char '&' (String.sub url (q + 1) (String.length url - q - 1))))
      | _ -> None)
    entries

let of_http : type a. ?headers:(string * string) list -> a op -> status:int -> string -> (a, error) result =
 fun ?(headers = []) op ~status body ->
  if status >= 200 && status < 300 then
    match op.response with
    | Json t -> (
        match decode_json t body with
        | Ok v -> Ok v
        | Error reason -> Error (unexpected ~status ~reason body))
    | Text -> Ok body
    | Empty -> Ok ()
    | Raw -> Ok { status; headers = List.map (fun (k, v) -> (String.lowercase_ascii k, v)) headers; body }
    | Link_page (t, member) -> (
        let decoded =
          match member with
          | None -> Result.map (fun items -> (items, None)) (decode_json (Jsont.list t) body)
          | Some name ->
              (* The list inside an object, with maybe its total count. *)
              let wrapped =
                Jsont.Object.map (fun items total -> (items, total))
                |> Jsont.Object.mem name (Jsont.list t) ~enc:fst
                |> Jsont.Object.opt_mem "total_count" Jsont.int ~enc:snd
                |> Jsont.Object.skip_unknown |> Jsont.Object.finish
              in
              decode_json wrapped body
        in
        match decoded with
        | Error reason -> Error (unexpected ~status ~reason body)
        | Ok (items, total_count) ->
            let link = List.find_map (fun (k, v) -> if String.lowercase_ascii k = "link" then Some v else None) headers in
            let cursor =
              match (link, op.paging.cursor_param) with
              | Some link, Some param -> link_cursor link param
              | _ -> None
            in
            let raw = Jsont.Json.object' (match link with Some l -> [ Jsont.Json.mem (Jsont.Json.name "link") (Jsont.Json.string l) ] | None -> []) in
            Ok
              {
                items;
                info =
                  Some
                    { page = None; per_page = None; count = Some (List.length items); total_count; total_pages = None; cursor; raw };
              })
  else
    match decode_json failure_jsont body with
    | Ok ([], []) when status_error ~status body <> None -> Error (Option.get (status_error ~status body))
    | Ok (errors, messages) -> Error (Api { status; errors; messages })
    | Error reason -> (
        match status_error ~status body with Some e -> Error e | None -> Error (unexpected ~status ~reason body))

exception Error of error

let () =
  Printexc.register_printer (function
    | Error e -> Some (Format.asprintf "Cloudflare error: %a" pp_error e)
    | _ -> None)

let make_op = make

module Retry = struct
  let retryable_status s = s = 408 || s = 409 || s = 429 || s >= 500

  type t = {
    max_retries : int;
    initial_delay : float;
    max_delay : float;
    max_retry_after : float;
    retryable : int -> bool;
  }

  let default =
    { max_retries = 2; initial_delay = 0.5; max_delay = 8.; max_retry_after = 60.; retryable = retryable_status }
  let none = { default with max_retries = 0 }

  let make ?(max_retries = default.max_retries) ?(initial_delay = default.initial_delay) ?(max_delay = default.max_delay)
      ?(max_retry_after = default.max_retry_after) ?(retryable = retryable_status) () =
    if max_retries < 0 then invalid_arg "Cloudflare_runtime.Retry.make: max_retries < 0";
    if not (initial_delay >= 0.) then invalid_arg "Cloudflare_runtime.Retry.make: initial_delay < 0";
    if not (max_delay >= 0.) then invalid_arg "Cloudflare_runtime.Retry.make: max_delay < 0";
    if not (max_retry_after >= 0.) then invalid_arg "Cloudflare_runtime.Retry.make: max_retry_after < 0";
    { max_retries; initial_delay; max_delay; max_retry_after; retryable }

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

  let days_in_month y m =
    match m with
    | 1 | 3 | 5 | 7 | 8 | 10 | 12 -> 31
    | 4 | 6 | 9 | 11 -> 30
    | 2 -> if (y mod 4 = 0 && y mod 100 <> 0) || y mod 400 = 0 then 29 else 28
    | _ -> 0

  (* An HTTP date (IMF-fixdate, "Sun, 06 Nov 1994 08:49:37 GMT"), as
     seconds since the epoch. Floats: wasm_of_ocaml's ints are 31-bit. *)
  let http_date s =
    try
      Scanf.sscanf (String.trim s) "%_s %d %s %d %d:%d:%d GMT%!" (fun d mon y h mi sec ->
          let rec index i = function [] -> None | m :: r -> if m = mon then Some i else index (i + 1) r in
          match index 1 months with
          | Some m
            when y >= 1970 && y <= 9999 && d >= 1 && d <= days_in_month y m && h >= 0 && h <= 23 && mi >= 0 && mi <= 59
                 && sec >= 0 && sec <= 60 ->
              Some ((float (days_from_civil y m d) *. 86400.) +. float ((h * 3600) + (mi * 60) + sec))
          | _ -> None)
    with _ -> None

  let header headers name =
    Option.map snd (List.find_opt (fun (k, _) -> String.lowercase_ascii k = name) headers)

  (* retry-after-ms (milliseconds), then Retry-After: seconds, or an HTTP
     date (with [now]). *)
  let retry_after ?now headers =
    let non_negative d = if Float.is_finite d && d >= 0. then Some d else None in
    (* Decimal numbers only (not "0x10" or "1e3", which float_of_string
       takes). *)
    let number v =
      let v = String.trim v in
      let digits_or_dot = String.for_all (fun c -> (c >= '0' && c <= '9') || c = '.') v in
      if v <> "" && v.[0] <> '.' && digits_or_dot then float_of_string_opt v else None
    in
    let from_ms =
      Option.bind (Option.bind (header headers "retry-after-ms") number) (fun ms -> non_negative (ms /. 1000.))
    in
    match from_ms with
    | Some _ as d -> d
    | None -> (
        match header headers "retry-after" with
        | None -> None
        | Some v -> (
            match number v with
            | Some d -> non_negative d
            | None -> (
                match (now, http_date v) with
                | Some now, Some t -> Some (Float.max 0. (t -. now))
                | _ -> None)))

  (* Exponential backoff with jitter (between 75% and 100% of the delay). *)
  let backoff t attempt =
    if t.initial_delay <= 0. || t.max_delay <= 0. then 0.
    else
      let exp = max 0 (attempt - 1) in
      let d = if exp >= 60 then t.max_delay else Float.min t.max_delay (ldexp t.initial_delay exp) in
      d *. (1. -. Random.State.float (Domain.DLS.get rng) 0.25)

  let delay t ~attempt ~retry_after =
    if attempt < 1 || attempt > t.max_retries then None
    else
      match retry_after with
      (* The server's delay, if it is acceptable; retrying sooner would
         only spend the retries inside its window. *)
      | Some d when d <= t.max_retry_after -> Some (Float.max 0. d)
      | Some _ -> None
      | None -> Some (backoff t attempt)

  let decode ?(retryable = retryable_status) ?now ~headers op ~status body =
    match of_http ~headers op ~status body with
    | Ok v -> `Ok v
    | Error e when retryable status -> `Retry (e, retry_after ?now headers)
    | Error e -> `Fail e

  let raw_op = make_op ~meth:`GET ~path:"" ~response:Raw ()

  let failure ~headers ~status body =
    match of_http ~headers raw_op ~status body with
    | Error e -> e
    | Ok _ -> unexpected ~status ~reason:"unexpected status" body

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

  let to_stderr e = prerr_endline (Format.asprintf "[cloudflare] %a" pp e)

  let from_env ?(getenv = Sys.getenv_opt) () =
    match Option.map (fun s -> String.lowercase_ascii (String.trim s)) (getenv "CLOUDFLARE_LOG") with
    | Some "debug" -> Some to_stderr
    | Some "info" -> Some (function (Retry _ | Failure _) as e -> to_stderr e | Request _ | Response _ -> ())
    | _ -> None

  let default_cache : (event -> unit) option option Atomic.t = Atomic.make None

  let default () =
    match Atomic.get default_cache with
    | Some v -> v
    | None ->
        let v = from_env () in
        ignore (Atomic.compare_and_set default_cache None (Some v));
        Option.value ~default:v (Atomic.get default_cache)

  let resolve = function Some f -> Some f | None -> default ()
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

  let from_env ?(getenv = Sys.getenv_opt) ?(timeout = 60.) ?(retry = Retry.default) ?log ?user_agent () =
    match Auth.from_env ~getenv () with
    | None ->
        failwith
          "Cloudflare_runtime.Config.from_env: set CLOUDFLARE_API_TOKEN (or CLOUDFLARE_API_KEY and CLOUDFLARE_EMAIL, \
           or CLOUDFLARE_API_USER_SERVICE_KEY)"
    | Some auth ->
        let base_url =
          match getenv "CLOUDFLARE_BASE_URL" with
          | Some v when String.trim v <> "" -> Some (String.trim v)
          | _ -> None
        in
        let log = match log with Some _ -> log | None -> Log.from_env ~getenv () in
        { auth; base_url; timeout; retry; log; user_agent }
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

  val run : client -> 'a op -> ('a, error) result Io.t
  (** Run an operation, with the client's settings. *)
end
