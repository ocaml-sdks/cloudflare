(* Cloudflare's API on top of Openapi_runtime and Openapi_runner: its base
   URL, response envelope, credentials, errors, transport helpers,
   retries, logs and settings. *)

include Openapi_runtime
include Openapi_runner

let base_url = "https://api.cloudflare.com/client/v4"

(* Envelopes *)

let result_jsont ?zero t =
  let t, dec_absent =
    match zero with Some z -> (lenient z t, Some z) | None -> (t, None)
  in
  Jsont.Object.map ~kind:"response" Fun.id
  |> Jsont.Object.mem "result" t ?dec_absent ~enc:Fun.id
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let unit_result_jsont =
  Jsont.Object.map ~kind:"response" ()
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

(* [result_info], leniently: its members vary between operations. The next
   page's cursor is in [cursor], [cursors.after], [next_cursor] or
   [next_page_token]. *)
let page_info_of_json (j : Jsont.json) =
  let find o name =
    match o with
    | Jsont.Object (m, _) ->
        List.find_map (fun ((n, _), v) -> if n = name then Some v else None) m
    | _ -> None
  in
  let int name =
    match find j name with
    | Some (Jsont.Number (f, _)) when Float.is_integer f ->
        Some (Float.to_int f)
    | _ -> None
  in
  let str o name =
    match find o name with
    | Some (Jsont.String (s, _)) when s <> "" -> Some s
    | _ -> None
  in
  let cursor =
    match str j "cursor" with
    | Some c -> Some c
    | None -> (
        match Option.bind (find j "cursors") (fun c -> str c "after") with
        | Some c -> Some c
        | None -> (
            match str j "next_cursor" with
            | Some c -> Some c
            | None -> str j "next_page_token"))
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

let page_info_jsont =
  Jsont.map ~kind:"result_info" ~dec:page_info_of_json
    ~enc:(fun i -> i.raw)
    Jsont.json

let page_jsont t =
  Jsont.Object.map ~kind:"response" (fun items info -> { items; info })
  |> Jsont.Object.mem "result"
       (lenient [] (Jsont.list t))
       ~dec_absent:[]
       ~enc:(fun p -> p.items)
  |> Jsont.Object.mem "result_info" (Jsont.option page_info_jsont)
       ~dec_absent:None ~enc_omit:Option.is_none ~enc:(fun p -> p.info)
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

(* Credentials *)

let key ~email ~key = Headers [ ("X-Auth-Email", email); ("X-Auth-Key", key) ]
let service_key k = Headers [ ("X-Auth-User-Service-Key", k) ]

(* Transports *)

(* "%%VERSION_NUM%%" is replaced by dune subst in releases. *)
let version =
  let v = "%%VERSION_NUM%%" in
  if String.length v >= 2 && String.sub v 0 2 = "%%" then "dev" else v

let default_user_agent =
  Printf.sprintf "cloudflare-ocaml/%s (OCaml %s)" version Sys.ocaml_version

let to_http ?(base_url = base_url) ?user_agent ~auth op =
  Openapi_runner.to_http ~base_url ~agent:default_user_agent ?user_agent ~auth
    op

module Auth = struct
  let from_env ?(getenv = Sys.getenv_opt) () =
    let get k =
      match getenv k with
      | Some v when String.trim v <> "" -> Some (String.trim v)
      | _ -> None
    in
    match
      ( get "CLOUDFLARE_API_TOKEN",
        get "CLOUDFLARE_API_KEY",
        get "CLOUDFLARE_EMAIL" )
    with
    | Some t, _, _ -> Some (Token t)
    | None, Some k, Some email -> Some (key ~email ~key:k)
    | _ -> Option.map service_key (get "CLOUDFLARE_API_USER_SERVICE_KEY")
end

module Log = struct
  include Log

  let to_stderr e = to_stderr ~name:"cloudflare" e

  let from_env ?getenv () =
    from_env ~var:"CLOUDFLARE_LOG" ~name:"cloudflare" ?getenv ()

  let resolve = resolver (fun () -> from_env ())
end

module Config = struct
  include Config

  let make ?base_url ?timeout ?retry ?log ?user_agent ?allow_http auth =
    make ?base_url ?timeout ?retry ?log:(Log.resolve log) ?user_agent
      ?allow_http auth

  let from_env ?(getenv = Sys.getenv_opt) ?(timeout = 60.)
      ?(retry = Retry.default) ?log ?user_agent () =
    match Auth.from_env ~getenv () with
    | None ->
        failwith
          "Cloudflare_runtime.Config.from_env: set CLOUDFLARE_API_TOKEN (or \
           CLOUDFLARE_API_KEY and CLOUDFLARE_EMAIL, or \
           CLOUDFLARE_API_USER_SERVICE_KEY)"
    | Some auth ->
        let base_url =
          match getenv "CLOUDFLARE_BASE_URL" with
          | Some v when String.trim v <> "" -> Some (String.trim v)
          | _ -> None
        in
        let log =
          match log with Some _ -> log | None -> Log.from_env ~getenv ()
        in
        { auth; base_url; timeout; retry; log; user_agent; allow_http = false }
end

module Api = struct
  let base_url = Some base_url
  let user_agent = default_user_agent
  let headers = []
  let log = Log.resolve
  let config_from_env = Config.from_env
  let timeout = 60.

  (* As Cloudflare's official SDKs: 409 retried, and every method. The
     GraphQL Analytics API reports some rate limits as an error whose
     code is "budget" (Cloudflare_graphql); a REST envelope's errors have
     numeric codes, which never match. *)
  let retry_rules =
    {
      Retry.default_rules with
      classify =
        Retry.graphql_rate_limits
          ~codes:("budget" :: Retry.graphql_rate_limit_codes)
          (Retry.classify ~conflict:true);
      retry_all_methods = true;
    }

  (* Cloudflare documents no pacing beyond its rate limits. *)
  let pacing = Pacing.none

  (* Credentials go in headers; the default list keeps presigned URLs'
     signatures (R2) out of the logs, should they go through a runner. *)
  let log_redact = Log.default_redact
end
