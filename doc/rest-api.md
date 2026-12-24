# The REST API

The `cloudflare-api` package has one OCaml function for each operation of
Cloudflare's REST API. Calling such a function sends nothing: it returns an
**operation**, a value that describes the request and how to decode its
response. A **runner** sends it. There is one runner per I/O library:

- `Cloudflare_lwt` (package `cloudflare-api-lwt`), for Lwt, natively
  (with httpc, or libcurl or cohttp) or in a Worker (with `fetch`);
- `Cloudflare_eio` (`cloudflare-api-eio`), for Eio;
- `Cloudflare_async` (`cloudflare-api-async`), for Async.

The examples below use Lwt. The last sections show what changes with Eio
and Async.

## A first request

A **client** holds the credentials and the settings that every request
needs. Every function of a runner takes a client first, then the
operation. This prints the names of a zone's DNS records:

```ocaml
let auth = Cloudflare_runtime.Token (Sys.getenv "CLOUDFLARE_API_TOKEN")
let client = Cloudflare_lwt.Client.make auth

let print_records ~zone_name =
  let open Lwt.Syntax in
  let* zones = Cloudflare_lwt.all client (Cloudflare_api_zones.list ~name:zone_name ()) in
  let zone = List.hd zones in
  let* records = Cloudflare_lwt.all client (Cloudflare_api_dns.Records.list ~zone_id:zone.id ()) in
  List.iter (fun (r : Cloudflare_api_dns.Records.Dns_record_response.t) -> print_endline r.name) records;
  Lwt.return ()
```

`Cloudflare_api_zones.list` and `Cloudflare_api_dns.Records.list` build
the operations. `Cloudflare_lwt.all` sends them, and keeps requesting
pages until it has the whole list. A zone or a DNS record is an OCaml
record, so `zone.id` and `r.name` are ordinary field accesses.

A native program needs no other library: the requests go through httpc
([navette](https://github.com/ocaml-sdks/navette)), unless the program
links another backend, `openapi-lwt-curl` or `openapi-lwt-cohttp`. In a
Worker, link `openapi-lwt-js`, which uses `fetch`.

## Finding an operation

Cloudflare's documentation groups operations, and the modules follow
those groups. Each top-level group, such as `dns` or `zones`, is a
library, and each subgroup is a submodule:

| Cloudflare's group | Module |
|---|---|
| `zones` | `Cloudflare_api_zones` |
| `dns.records` | `Cloudflare_api_dns.Records` |
| `dns.analytics.reports.bytimes` | `Cloudflare_api_dns.Analytics.Reports.Bytimes` |

Within a module, the functions are named after what they do: `list`,
`get`, `create`, `edit`, `update`, `delete`, and a few others. Their
documentation gives the HTTP method and path. To find an operation by
its path, search a group's page in the
[API documentation](https://ocaml-sdks.github.io/cloudflare/cloudflare-api/areas.html),
or the installed interfaces, with
`grep -rl dns_records $(opam var lib)/cloudflare-api`.

## Lists that span several pages

Operations that return lists return them a page at a time. `all` collects
every page. `fold_pages` gives you each page as it arrives, so you need
not hold the whole list in memory:

```ocaml
let count_records ~zone_id =
  Cloudflare_lwt.fold_pages client
    (fun n (page : _ Cloudflare_runtime.page) -> Lwt.return (n + List.length page.items))
    0
    (Cloudflare_api_dns.Records.list ~zone_id ())
```

`items` gives the items one at a time, as an `Lwt_seq.t`, and requests a
page only when the items of the one before have been used. With Eio, it
gives a `Seq.t`, and with Async, a pipe of results.

Cloudflare paginates in several ways: cursors, page numbers or offsets.
The runner knows which one each operation uses.

A few operations, mostly searches, take their page in the request body.
The runner cannot follow those pages, so `all` raises `Invalid_argument`
when such a response says there are more pages, rather than return only
the first one.

## Request bodies

Request bodies are OCaml records, and every record type has a `make`
function. Its arguments for optional members are optional, so you only
write what you set. This creates an `A` record:

```ocaml
module Dns = Cloudflare_api_dns.Records

let create_a ~zone_id ~name ip =
  Cloudflare_lwt.run client
    (Dns.create ~zone_id
       ~body:(Dns.Dns_record_post.make ~name ~ttl:300.
                ~type_:(A (Dns.A_record.make ~content:ip ())) ())
       ())
```

Record literals work as well, since OCaml finds the fields from the
expected type.

**Clearing a value.** Some members may be set to `null`, for example to
remove a DNS record's comment. In a request, such a member is an
`option option` field: `Some None` sends `null`, and `None` leaves the
member out, which leaves the value as it is. `make` takes the value
itself, `?comment:string`, so to send `null`, update the record it
gives. This removes a comment:

```ocaml
let clear_comment ~zone_id ~dns_record_id =
  Cloudflare_lwt.run client
    (Dns.edit ~zone_id ~dns_record_id
       ~body:{ (Dns.Dns_record_patch.make ~type_:(A (Dns.A_record.make ())) ()) with comment = Some None }
       ())
```

**Files.** A `multipart/form-data` body is a record with one field per
part. A file part is a `Cloudflare_runtime.Multipart.file`. This uploads
a Worker written as an ES module:

```ocaml
let upload_worker ~account_id ~script_name ~metadata code =
  Cloudflare_lwt.run client
    (Cloudflare_api_workers.Legacy.Scripts.update_multipart ~account_id ~script_name
       ~body:
         {
           metadata;
           files =
             [ Cloudflare_runtime.Multipart.file ~filename:"worker.js"
                 ~content_type:"application/javascript+module" code ];
         }
       ())
```

**Patches.** The few operations that take a JSON merge patch (the Workers
`edit` operations) take a `patch` value instead of a record. Its
`patch` function takes the members to change, and `patch_of ~before
after` computes the patch between two records.

## What you get back

An operation returns the `result` part of Cloudflare's response. The
rest of the response (`success`, `errors`, `messages`) is checked by the
runner: errors become exceptions (next section).

- **Dates and times** are [Ptime](https://erratique.ch/software/ptime)
  values: `Ptime.t` for date-times, `Ptime.date` for dates. Such members
  are options even when the specification says they are always present,
  because Cloudflare sometimes sends `null` or `""` for them.
- **Integers** are OCaml `int`s. When the specification says a number may
  be larger than 32 bits, it is an `int64` instead (or an `Openapi_runtime.Uint32.t` for
unsigned 32-bit numbers), so that it fits on every platform: an `int` has 63 bits natively, but only 32 bits with
  js_of_ocaml and 31 with wasm_of_ocaml.
- **Paginated lists** come as `'a Cloudflare_runtime.page` values when you
  use `run` rather than `all`. `page.info.raw` keeps Cloudflare's whole
  `result_info`.

## When a request fails

Failures raise `Cloudflare_runtime.Error` (also available as
`Cloudflare_lwt.Error`). Its argument says what went wrong:

- `Api`: Cloudflare answered with an error status. It carries the status
  and Cloudflare's error list, each error with its `code` and `message`.
- `Rate_limited`: a rate limit (HTTP 429). It wraps the error above, with
  how long the server asked to wait.
- `Transport`: no HTTP response at all, such as a network error, a TLS
  error or a timeout.
- `Unexpected`: a response that could not be decoded.

This deletes a DNS record, and treats "already gone" as success:

```ocaml
let delete_record ~zone_id ~dns_record_id =
  Lwt.catch
    (fun () ->
      let open Lwt.Syntax in
      let+ _ = Cloudflare_lwt.run client (Dns.delete ~zone_id ~dns_record_id ()) in
      ())
    (function
      | Cloudflare_runtime.Error (Api { status = 404; _ }) -> Lwt.return ()
      | e -> Lwt.fail e)
```

## Retries and timeouts

Like Cloudflare's official SDKs, the runners retry a request that failed
on a network error, a timeout, or HTTP 408, 409, 429 or 5xx.

- A request is tried at most 3 times: the first attempt and 2 retries.
  The runner waits between attempts, starting at 0.5 s and doubling up to
  8 s, with some randomness.
- When the server says how long to wait (`Retry-After`), the runner waits
  that long, if it is at most 60 s. If the server asks for longer, the
  request fails at once, with the wait in the `Rate_limited` error.
- Each attempt times out after 60 s.

Cloudflare's SDKs retry every request, `POST` included, and so do the
runners. A request that timed out may still have been performed, though,
so a retried D1 `INSERT` or queue message could happen twice.
`Cloudflare_runtime.with_idempotent false` marks an operation that must
not be sent twice. A rate-limited request (429) was not performed, so it
is retried anyway.

```ocaml
let insert ~account_id ~database_id sql =
  Cloudflare_lwt.run client
    (Cloudflare_runtime.with_idempotent false
       (Cloudflare_api_d1.query ~account_id ~database_id
          ~body:(Single_query (Cloudflare_api_d1.Single_query.make ~sql ()))
          ()))
```

A client's `?timeout` (in seconds) and `?retry` apply to all its
requests. `Cloudflare_lwt.Client.with_` gives a copy of a client other
ones, for some calls; the copy shares the client's pacing and
credentials. `Cloudflare_runtime.Retry.make` builds a retry policy, and
`Cloudflare_lwt.no_retry` turns retries off:

```ocaml
let patient = Cloudflare_runtime.Retry.make ~max_retries:5 ~max_delay:30. ()

let list_zones () =
  Cloudflare_lwt.all
    (Cloudflare_lwt.Client.with_ ~timeout:120. ~retry:patient client)
    (Cloudflare_api_zones.list ())
```

Redirects are followed, up to 5 of them. Credentials are only sent along
when the redirect stays on the same scheme, host and port.

## Large bodies

`run` holds the whole response in memory. For large bodies, such as R2
objects, `download` streams the response body, and `upload` streams the
request body:

```ocaml
let save_object ~account_id ~bucket_name ~object_key file =
  let open Lwt.Syntax in
  let* d =
    Cloudflare_lwt.download client
      (Cloudflare_api_r2.Objects.get ~account_id ~bucket_name ~object_key ())
  in
  Lwt_io.with_file ~mode:Output file (fun oc -> Lwt_stream.iter_s (Lwt_io.write oc) d.body)
```

For streamed bodies, the timeout applies to inactivity: a transfer may
take as long as it needs, but it is aborted once nothing has moved for
`timeout` seconds. That includes a downloaded body that you stop reading.
When a body fails half-way, reading it raises `Cloudflare_runtime.Error`,
so a truncated body cannot be mistaken for a complete one.

`Cloudflare_r2_lwt.get_stream` and `put_stream` do the same for
R2 objects, with R2's metadata.

## Clients, credentials and logging

Besides the credentials, a client holds a timeout, a retry policy, a
logger and a `User-Agent`. `Client.from_env` makes one from the
environment:

```ocaml
let list_zone_names () =
  let open Lwt.Syntax in
  let client = Cloudflare_lwt.Client.from_env ~user_agent:"my-tool/1.0" () in
  let+ zones = Cloudflare_lwt.all client (Cloudflare_api_zones.list ()) in
  List.map (fun (z : Cloudflare_api_zones.Zone.t) -> z.name) zones
```

**Credentials** come in three forms: an API token
(`Cloudflare_runtime.Token`), the legacy global API key with its account
email (`Cloudflare_runtime.key ~email ~key`), or a user service key
(`Cloudflare_runtime.service_key`), which only the Origin CA certificate
operations accept.

**`Client.from_env`** reads the same environment variables as
Cloudflare's official SDKs: `CLOUDFLARE_API_TOKEN`, or
`CLOUDFLARE_API_KEY` with `CLOUDFLARE_EMAIL`, or
`CLOUDFLARE_API_USER_SERVICE_KEY`. It raises `Failure` when none is set.
`CLOUDFLARE_BASE_URL` sends the requests elsewhere, to a mock server for
instance. In a Worker, pass `~getenv:(Cloudflare_worker.var env)` to read
the Worker's variables and secrets instead.

**Logging.** Set `CLOUDFLARE_LOG=debug` to see every request on stderr,
or `CLOUDFLARE_LOG=info` to see only retries and failures:

```
[cloudflare] GET https://api.cloudflare.com/client/v4/zones: 503 in 0.084s
[cloudflare] GET https://api.cloudflare.com/client/v4/zones: attempt 1 failed (HTTP 503; …), retrying in 0.43s
```

To handle the events yourself, pass `~log` to `Client.make` or
`Client.from_env`. Logs never contain request headers, so they never contain
the token.

`CLOUDFLARE_LOG=trace` also prints the bodies of requests and responses,
the first 4 KB of each. They hold whatever the API exchanges, such as
the value of a Worker's secret when `Workers.Secrets` sets it, so use
`trace` to debug, not in logs that others read.

**Extra headers and callbacks.** `Client.make ~headers` sends headers
with every request of a client, on top of the operation's own, and
`Client.with_ ~headers` with those of a copy. `Client.with_` also gives
a copy functions called with each response (`~on_response`) and before
each retry (`~on_retry`).

## Connections

How connections are reused depends on the backend:

- httpc, which sends the native requests of the three runners by
  default, keeps a pool of connections within a program, over HTTP/1.1
  or HTTP/2, and sends concurrent requests to the same host over one
  HTTP/2 connection. A request that must not be sent twice (see
  [Retries and timeouts](#retries-and-timeouts)) reuses an HTTP/1.1
  connection only if that connection was used a moment ago.
- The libcurl backends (`openapi-lwt-curl`, and Async's
  `openapi-async-curl`), which a program may link instead, share a pool
  of connections too. Requests that must not be sent twice and streamed
  uploads get a connection of their own.
- In a Worker, `fetch` manages its own connections.
- The cohttp backend opens a connection for each request.

## Eio

`Cloudflare_eio` runs the same operations in direct style. Its clients
hold a connection value made from a switch, which holds its connections,
and Eio's network and clock:

```ocaml
let print_zone_names () =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let conn = Cloudflare_eio.make ~sw ~net:(Eio.Stdenv.net env) ~clock:(Eio.Stdenv.clock env) () in
  let client = Cloudflare_eio.Client.make auth conn in
  let zones = Cloudflare_eio.all client (Cloudflare_api_zones.list ()) in
  List.iter (fun (z : Cloudflare_api_zones.Zone.t) -> print_endline z.name) zones
```

The requests go through httpc. TLS is done by ocaml-tls, and
certificates are checked against the system's CA certificates
(`?authenticator` changes that).

At the debug level of [Logs](https://erratique.ch/software/logs), the
`tls` library's source `tls.tracing` dumps the data that goes through
each TLS connection, the API token and the response bodies included. So
do not set every Logs source to debug, or keep that one above it:

```ocaml
let quiet_tls_tracing () =
  List.iter
    (fun src -> if Logs.Src.name src = "tls.tracing" then Logs.Src.set_level src (Some Logs.Info))
    (Logs.Src.list ())
```

With
`download`, you read the body inside the function you pass; if nothing
is read for `timeout` seconds, the body is aborted, and reading it
raises. `upload` reads its
body from any `Eio.Flow.source`.

## Async

`Cloudflare_async` returns Async deferreds, and uses httpc:

```ocaml
let zone_names () =
  Async.Deferred.map
    (Cloudflare_async.all (Cloudflare_async.Client.make auth) (Cloudflare_api_zones.list ()))
    ~f:(List.map (fun (z : Cloudflare_api_zones.Zone.t) -> z.name))
```

Errors are raised to the current monitor: catch them with
`Async.Monitor.try_with ~extract_exn:true`. Streamed bodies are
`string Pipe.Reader.t`s, and closing the pipe aborts the transfer.

## Services: KV, R2, D1, Queues and Workers AI

For a few products, `cloudflare-services-lwt` (and its `-eio` and
`-async` siblings) offer smaller interfaces than the generated
operations. They take a client:

```ocaml
let read_setting ~account_id ~namespace_id key =
  let client = Cloudflare_lwt.Client.from_env () in
  let kv = Cloudflare_kv_lwt.v ~account_id ~namespace_id client in
  Cloudflare_kv_lwt.get kv key
```

The same interfaces exist in a Worker, where they use the Worker's
bindings rather than the REST API. Code written against them, such as
`Cloudflare_kv.S`, runs unchanged in both places: see
[Writing Workers](workers.md).

## Analytics, through GraphQL

Cloudflare's analytics, such as how many requests each Worker served,
are not in the REST API. They come from a GraphQL API, at
`https://api.cloudflare.com/client/v4/graphql`. `cloudflare-api.graphql`
turns its queries into operations, so the same runners send them, with
the same credentials, retries and logs. The token needs the permission
Account Analytics: Read for an account's data, and Zone Analytics: Read
for a zone's.

A query is built from typed selections, with
[graphql-select](https://github.com/ocaml-sdks/graphql-gen). This one
asks, for each day since 1 December 2026 and each Worker of an account,
how many requests it served:

```ocaml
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
            G.Account_workers_invocations_adaptive_filter_input_object.(
              make [ G.Filter.geq date (2026, 12, 1) ])
          ~order_by:
            [ G.Order.asc G.Account_workers_invocations_adaptive_order_by.date ]
          per_day))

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
```

`per_day` combines three fields of a group of invocations, and
`requests_per_day` places it inside the account. `Graphql.Client.make`
makes a GraphQL client from a client, whose token, retries and logs it
uses, and `Graphql.run` sends the query with it. graphql-select prints
the whole as one GraphQL document, with the account, the filter and the
limit as variables, and decodes the response into the selection's value.
The options and lists follow the schema: `viewer`, `dimensions` and
`sum` may be `null`, and `accounts` is a list, of the one account that
the filter names. An error that Cloudflare reports, such as a missing
permission or an account that the token cannot see, comes back as
`Error`, with its message and code: `authz` for permissions.

`Cloudflare_graphql`'s modules are generated from Cloudflare's schema,
one for each GraphQL type: `Account_workers_invocations_adaptive` is the
type `AccountWorkersInvocationsAdaptive`, its fields are functions, and
an input object is built with `make`. A dataset's filter is the
exception: its module has a value for each column, such as `date`, and
its `make` takes a list of conditions on them, `G.Filter.geq date d`,
`G.Filter.in_ script_name l`, and so on. A column's type says which
conditions it allows, so `G.Filter.like` applies to a column of strings
only, and `G.Filter.or_` and `G.Filter.and_` combine lists of them. A
dataset's order has a value for each column too, which `G.Order.asc`
and `G.Order.desc` take. The schema has
more than two thousand types, and the library keeps those of an account
and of the services that the SDK binds (the invocations and subrequests
of Workers, KV, R2, D1, Durable Objects, Queues, Workers AI, Workflows,
Hyperdrive, Vectorize, Analytics Engine, Containers, Email, Browser
Rendering and Images), and of a zone, its traffic of each day
(`G.Zone.http_requests1d_groups`), each hour and in detail
(`G.Zone.http_requests_adaptive_groups`), its firewall's events
(`G.Zone.firewall_events_adaptive`), its DNS queries, its routed email
and its Workers' invocations, with the types they lead to. A query that
needs another dataset is written as a GraphQL document, and goes
through `G.op` with a codec for its data.

A query must select at least one of a dataset's fields, such as a
dimension: Cloudflare gives no rows to a selection of `__typename`
alone, even when the dataset has some.

Cloudflare allows 300 GraphQL queries over five minutes for each token.
A query beyond that gets a 429, which the runners retry with backoff, as
any other rate limit. A query that asks for too much, such as too long a
time range, fails with a message that says which limit it hit.
