(** Cloudflare's GraphQL Analytics API.

    Cloudflare's analytics, such as how many requests a Worker served each
    day, are read through a GraphQL API at
    [https://api.cloudflare.com/client/v4/graphql], which the OpenAPI
    specification does not describe. This module makes its queries
    {b operations}, as the REST API's functions do, so that Cloudflare's
    runners send them with their credentials, retries and logs.

    A query is written either as a GraphQL document, for {!op}, or as a
    typed query of [Graphql_select], for {!query}. The typed queries use
    one OCaml module for each GraphQL type, generated from Cloudflare's
    schema and included below. The schema has over two thousand types, and
    this module has those of an account and of the services that Workers
    use: the invocations and subrequests of its Workers, the operations
    and storage of KV, R2 and D1, the invocations of Durable Objects, the
    messages and backlog of Queues, and the inferences of Workers AI; and
    those of a zone and its daily HTTP traffic. These are the types that
    [gen/graphql.keep] names in the repository, and those they lead to.
    A query that needs another dataset, such as a zone's firewall events,
    is written as a document, for {!op}.

    This function prints how many requests each Worker of an account
    served each day since 1 December 2026, with Lwt:
    {[
      module G = Cloudflare_graphql
      module W = G.Account_workers_invocations_adaptive
      module Graphql = Graphql_select_openapi.Make (Cloudflare_lwt.Runner)

      let per_day =
        let open Graphql_select.Selection in
        let+ day = W.dimensions G.Account_workers_invocations_adaptive_dimensions.date
        and+ script = W.dimensions G.Account_workers_invocations_adaptive_dimensions.script_name
        and+ requests = W.sum G.Account_workers_invocations_adaptive_sum.requests in
        (day, script, requests)

      let requests_per_day ~account_tag =
        G.Query.viewer
          (G.Viewer.accounts
             ~filter:(G.Account_filter_input_object.make ~account_tag ())
             (G.Account.workers_invocations_adaptive ~limit:100
                ~filter:
                  (G.Account_workers_invocations_adaptive_filter_input_object.make
                     ~date_geq:(2026, 12, 1) ())
                ~order_by:[ `Date_ASC ] per_day))

      let print_requests ~account_tag =
        let graphql = Graphql.Client.make (Cloudflare_lwt.Client.from_env ()) in
        let open Lwt.Syntax in
        let+ r = Graphql.run graphql (G.query (requests_per_day ~account_tag)) in
        match r with
        | Ok (Some [ rows ]) ->
            List.iter
              (function
                | Some (y, m, d), Some script, Some n ->
                    Printf.printf "%04d-%02d-%02d %s %Ld\n" y m d script n
                | _ -> ())
              rows
        | Ok _ -> print_endline "no such account"
        | Error e -> Format.printf "%a@." Graphql_select_openapi.Failure.pp e
    ]}
    The names are the schema's: a module per type, such as
    [Account_workers_invocations_adaptive] for
    [AccountWorkersInvocationsAdaptive], a function per field, and an
    input object's [make]. The options and lists come from the schema
    too: [viewer], [sum] and [dimensions] may be [null], and [accounts]
    is a list, of one account here, though Cloudflare answers an account
    that the token cannot see with an [authz] error rather than with an
    empty list.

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
    response's data with [data]. It is [Graphql_select_openapi.Document.op] with
    Cloudflare's endpoint: see that function for [variables] and for how
    errors are reported. *)

val query :
  ?operation_name:string ->
  'a Graphql_select.Query.t ->
  ('a, Graphql_select.Error.t) result Openapi_runtime.op
(** [query q] sends the typed query [q], and decodes its response into
    [q]'s value. [Graphql_select_openapi.Make (Cloudflare_lwt.Runner)]
    runs it, as in the example above, and likewise with Eio or Async. *)

(** {1 Scalars}

    The codecs of Cloudflare's scalar types, for the data of {!op}. *)

val uint64 : int64 Jsont.t
(** [uint64], an [int64] so that it fits with js_of_ocaml and
    wasm_of_ocaml: costs and budgets are already beyond 2{^30}. *)

val date : Ptime.date Jsont.t
(** [Date], such as ["2026-12-04"]. *)

val time : Ptime.t Jsont.t
(** [Time], an RFC 3339 date and time. *)

(** {1 Types}

    The schema's types that this module binds, generated: the roots
    ([Query]), the [Viewer], an [Account] and a [Zone], and the types
    that their fields lead to. *)

include module type of struct
  include Cloudflare_graphql_schema
end
