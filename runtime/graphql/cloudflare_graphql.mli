(** Cloudflare's GraphQL Analytics API.

    Cloudflare's analytics, such as how many requests a Worker served each
    day, are read through a GraphQL API at
    [https://api.cloudflare.com/client/v4/graphql], which the OpenAPI
    specification does not describe. This module makes its queries
    {b operations}, as the REST API's functions do, so that Cloudflare's
    runners send them with their credentials, retries and logs.

    A query is written either as a GraphQL document, for {!op}, or as a
    typed query of [Graphql_select], for {!query}. The typed queries need
    one OCaml module for each GraphQL type they use. The schema has over
    two thousand types, and a generator is to write these modules. Until
    it exists, this module has a few of them, written by hand: the roots,
    an account and the invocations of its Workers, a zone and its daily
    HTTP traffic. They may change once they are generated.

    This function prints how many requests each Worker of an account
    served each day since 1 December 2026, with Lwt:
    {[
      module G = Cloudflare_graphql
      module W = G.Workers_invocations
      module Graphql = Graphql_select_openapi.Make (Cloudflare_lwt.Runner)

      let per_day =
        let open Graphql_select.Selection in
        let+ day = W.dimensions W.Dimensions.date
        and+ script = W.dimensions W.Dimensions.script_name
        and+ requests = W.sum W.Sum.requests in
        (day, script, requests)

      let requests_per_day ~account_tag =
        G.Query.viewer
          (G.Viewer.account ~account_tag
             (G.Account.workers_invocations ~limit:100
                ~filter:(W.filter ~date_geq:(2026, 12, 1) ())
                ~order_by:[ `Date_asc ] per_day))

      let print_requests ~account_tag =
        let client = Cloudflare_lwt.Client.from_env () in
        let open Lwt.Syntax in
        let+ r = Graphql.run client (G.query (requests_per_day ~account_tag)) in
        match r with
        | Ok (Some (Some rows)) ->
            List.iter
              (function
                | Some (y, m, d), Some script, Some n ->
                    Printf.printf "%04d-%02d-%02d %s %Ld\n" y m d script n
                | _ -> ())
              rows
        | Ok _ -> print_endline "no such account"
        | Error e -> Format.printf "%a@." Graphql_select_openapi.pp_failure e
    ]}
    The options come from the schema: [viewer], [sum] and [dimensions] may
    be [null], and [Viewer.account] is an option too, though Cloudflare
    answers an account that the token cannot see with an [authz] error,
    not with [None].

    {b Credentials.} The token needs the permission Account Analytics:
    Read for accounts, and Zone Analytics: Read for zones.

    {b Limits.} Cloudflare allows 300 GraphQL queries over five minutes for
    each user or token, on top of the REST API's limits. A query beyond
    that gets a 429 status, which the runners retry with backoff. With
    the header [X-Rate-Limit-Type: account-based], limits apply to each
    account and zone instead, and a query beyond them gets an error with
    the code [budget], which Cloudflare's retry rules also treat as a rate
    limit. A query that asks for too much, such as too long a time range or
    too large a [limit], fails with a 400 status and a message that says
    which limit it exceeded. *)

(** {1 Operations} *)

val op :
  ?operation_name:string ->
  ?variables:(string * Jsont.json) list ->
  query:string ->
  'a Jsont.t ->
  'a Graphql_select.Response.reply Openapi_runtime.op
(** [op ~query data] sends the GraphQL document [query] and decodes the
    response's data with [data]. It is [Graphql_select_openapi.op] with
    Cloudflare's endpoint: see that function for [variables] and for how
    errors are reported. *)

val query :
  ?operation_name:string -> 'a Graphql_select.Query.t -> ('a, Graphql_select.Error.t) result Openapi_runtime.op
(** [query q] sends the typed query [q], and decodes its response into
    [q]'s value. [Graphql_select_openapi.Make (Cloudflare_lwt.Runner)]
    runs it, as in the example above, and likewise with Eio or Async. *)

(** {1 Scalars}

    The codecs of Cloudflare's scalar types. *)

val uint64 : int64 Jsont.t
(** [uint64], an [int64] so that it fits with js_of_ocaml and
    wasm_of_ocaml: costs and budgets are already beyond 2{^30}. *)

val date : Ptime.date Jsont.t
(** [Date], such as ["2026-12-04"]. *)

val time : Ptime.t Jsont.t
(** [Time], an RFC 3339 date and time. *)

(** {1 Types}

    A few of the schema's types, and of their fields. Each type is a
    phantom type, and each field a [Graphql_select.Selection.t]. *)

type viewer
type account
type workers_invocations
type workers_invocations_sum
type workers_invocations_dimensions
type zone
type http_requests_1d
type http_requests_1d_sum
type http_requests_1d_uniq
type http_requests_1d_dimensions

(** The root of queries, [Query]. *)
module Query : sig
  val cost : (int64, Graphql_select.query) Graphql_select.Selection.t
  (** [cost]: what the query costs. Cloudflare does not document its
      unit. *)

  val viewer : ('a, viewer) Graphql_select.Selection.t -> ('a option, Graphql_select.query) Graphql_select.Selection.t
  (** [viewer]: what the token can see. *)
end

(** [viewer]. *)
module Viewer : sig
  type t = viewer

  val budget : (int64, t) Graphql_select.Selection.t
  (** [budget]: what is left of the token's budget. *)

  val account : account_tag:string -> ('a, account) Graphql_select.Selection.t -> ('a option, t) Graphql_select.Selection.t
  (** [account ~account_tag sel] is the account whose id is [account_tag],
      as [accounts(filter: {accountTag: ...})] gives it, or [None] if the
      response has none. An account that the token cannot see is an
      [authz] error. A query can ask for one account only. *)

  val zone : zone_tag:string -> ('a, zone) Graphql_select.Selection.t -> ('a option, t) Graphql_select.Selection.t
  (** [zone ~zone_tag sel] is the zone whose id is [zone_tag], as
      [zones(filter: {zoneTag: ...})] gives it, or [None] if the response
      has none. A zone that the token cannot see is an [authz] error. *)
end

(** [AccountWorkersInvocationsAdaptive]: a group of Worker invocations. *)
module Workers_invocations : sig
  type t = workers_invocations

  type filter
  (** [AccountWorkersInvocationsAdaptiveFilter_InputObject]. *)

  val filter :
    ?date:Ptime.date ->
    ?date_geq:Ptime.date ->
    ?date_leq:Ptime.date ->
    ?datetime_geq:Ptime.t ->
    ?script_name:string ->
    unit ->
    filter
  (** [filter ()] keeps the invocations on the date [date], from
      [date_geq], until [date_leq], from [datetime_geq], or of the Worker
      [script_name], those given. *)

  type order_by =
    [ `Date_asc
    | `Date_desc
    | `Datetime_hour_asc
    | `Datetime_hour_desc
    | `Script_name_asc
    | `Script_name_desc
    | `Sum_requests_asc
    | `Sum_requests_desc
    | `Sum_errors_asc
    | `Sum_errors_desc ]
  (** Some of the values of [AccountWorkersInvocationsAdaptiveOrderBy],
      such as [date_ASC]. *)

  val sum : ('a, workers_invocations_sum) Graphql_select.Selection.t -> ('a option, t) Graphql_select.Selection.t
  (** [sum]: the group's totals. *)

  val dimensions :
    ('a, workers_invocations_dimensions) Graphql_select.Selection.t -> ('a option, t) Graphql_select.Selection.t
  (** [dimensions]: what the group's invocations have in common. *)

  (** [AccountWorkersInvocationsAdaptiveSum]. *)
  module Sum : sig
    type t = workers_invocations_sum

    val requests : (int64, t) Graphql_select.Selection.t
    val errors : (int64, t) Graphql_select.Selection.t
    val subrequests : (int64, t) Graphql_select.Selection.t

    val cpu_time_us : (int64, t) Graphql_select.Selection.t
    (** [cpuTimeUs]: CPU time, in microseconds. *)

    val wall_time : (int64, t) Graphql_select.Selection.t
    (** [wallTime]: wall-clock time, in microseconds. *)

    val duration : (float, t) Graphql_select.Selection.t
    (** [duration]: GB-seconds, as Cloudflare bills them. *)
  end

  (** [AccountWorkersInvocationsAdaptiveDimensions]. *)
  module Dimensions : sig
    type t = workers_invocations_dimensions

    val date : (Ptime.date, t) Graphql_select.Selection.t
    val datetime_hour : (Ptime.t, t) Graphql_select.Selection.t

    val script_name : (string, t) Graphql_select.Selection.t
    (** [scriptName]: the Worker's name. *)

    val status : (string, t) Graphql_select.Selection.t
    (** [status]: how the invocations ended, such as ["success"]. *)
  end
end

(** [ZoneHttpRequests1dGroups]: a zone's HTTP traffic over one day, as the
    dashboard's Analytics page shows it. *)
module Http_requests_1d : sig
  type t = http_requests_1d

  type filter
  (** [ZoneHttpRequests1dGroupsFilter_InputObject]. *)

  val filter : ?date:Ptime.date -> ?date_geq:Ptime.date -> ?date_leq:Ptime.date -> unit -> filter
  (** [filter ()] keeps the days [date], from [date_geq], or until
      [date_leq], those given. *)

  type order_by =
    [ `Date_asc
    | `Date_desc
    | `Sum_requests_asc
    | `Sum_requests_desc
    | `Sum_bytes_asc
    | `Sum_bytes_desc
    | `Uniq_uniques_asc
    | `Uniq_uniques_desc ]
  (** Some of the values of [ZoneHttpRequests1dGroupsOrderBy], such as
      [date_ASC]. *)

  val sum : ('a, http_requests_1d_sum) Graphql_select.Selection.t -> ('a option, t) Graphql_select.Selection.t
  (** [sum]: the day's totals. *)

  val uniq : ('a, http_requests_1d_uniq) Graphql_select.Selection.t -> ('a option, t) Graphql_select.Selection.t
  (** [uniq]: the day's distinct visitors. *)

  val dimensions :
    ('a, http_requests_1d_dimensions) Graphql_select.Selection.t -> ('a option, t) Graphql_select.Selection.t
  (** [dimensions]: the day. *)

  (** [ZoneHttpRequests1dGroupsSum]. *)
  module Sum : sig
    type t = http_requests_1d_sum

    val requests : (int64, t) Graphql_select.Selection.t

    val bytes : (int64, t) Graphql_select.Selection.t
    (** [bytes]: the bytes sent to visitors. *)

    val cached_requests : (int64, t) Graphql_select.Selection.t
    (** [cachedRequests]: the requests served from Cloudflare's cache. *)

    val cached_bytes : (int64, t) Graphql_select.Selection.t

    val encrypted_requests : (int64, t) Graphql_select.Selection.t
    (** [encryptedRequests]: the requests over HTTPS. *)

    val page_views : (int64, t) Graphql_select.Selection.t
    (** [pageViews]: the requests for HTML pages. *)

    val threats : (int64, t) Graphql_select.Selection.t
    (** [threats]: the requests that Cloudflare took for attacks. *)
  end

  (** [ZoneHttpRequests1dGroupsUniq]. *)
  module Uniq : sig
    type t = http_requests_1d_uniq

    val uniques : (int64, t) Graphql_select.Selection.t
    (** [uniques]: the distinct IP addresses that the requests came from. *)
  end

  (** [ZoneHttpRequests1dGroupsDimensions]. *)
  module Dimensions : sig
    type t = http_requests_1d_dimensions

    val date : (Ptime.date, t) Graphql_select.Selection.t
  end
end

(** [account]. *)
module Account : sig
  type t = account

  val account_tag : (string, t) Graphql_select.Selection.t
  (** [accountTag]: the account's id. *)

  val workers_invocations :
    ?order_by:Workers_invocations.order_by list ->
    limit:int ->
    filter:Workers_invocations.filter ->
    ('a, workers_invocations) Graphql_select.Selection.t ->
    ('a list, t) Graphql_select.Selection.t
  (** [workersInvocationsAdaptive]: the invocations of the account's
      Workers, grouped by the dimensions that the selection asks for, at
      most [limit] groups. *)
end

(** [zone]. *)
module Zone : sig
  type t = zone

  val zone_tag : (string, t) Graphql_select.Selection.t
  (** [zoneTag]: the zone's id. *)

  val http_requests_1d :
    ?order_by:Http_requests_1d.order_by list ->
    limit:int ->
    filter:Http_requests_1d.filter ->
    ('a, http_requests_1d) Graphql_select.Selection.t ->
    ('a list, t) Graphql_select.Selection.t
  (** [httpRequests1dGroups]: the zone's traffic, one group per day, at
      most [limit] days. *)
end
