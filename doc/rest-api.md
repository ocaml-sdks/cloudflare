# The REST API

Running the generated operations of the Cloudflare REST API, with Lwt, Eio or Async.

## Using the REST API

Operations describe a request and how to decode the response, with no I/O.
`Cloudflare_lwt` runs them:

```ocaml
let auth = Cloudflare_runtime.Token token

let print_records ~zone_name =
  let open Lwt.Syntax in
  let* zones = Cloudflare_lwt.all ~auth (Cloudflare_api_zones.list ~name:zone_name ()) in
  let zone = List.hd zones in
  let* records = Cloudflare_lwt.all ~auth (Cloudflare_api_dns.Records.list ~zone_id:zone.id ()) in
  List.iter (fun (r : Cloudflare_api_dns.Records.Dns_record_response.t) -> print_endline r.name) records;
  Lwt.return ()
```

- **Module paths** follow the API's groups: `dns.records` becomes
  `Cloudflare_api_dns.Records`, `dns.analytics.reports.bytimes` becomes
  `Cloudflare_api_dns.Analytics.Reports.Bytimes`, and an area's own
  operations sit at the top (`Cloudflare_api_zones.list`).
- **Results:** operations return the `result` of Cloudflare's response
  envelope, or a `'a Cloudflare_runtime.page` for paginated lists.
- **Pagination:** `all` and `fold_pages` follow the pages with what the
  response gives and what the operation accepts (its `paging`, from the
  spec): the next cursor (whether in `cursor`, `cursors.after`,
  `next_cursor` or `next_page_token`), the next page number while the
  totals say there are more (or, without totals, while pages are full),
  or the next offset. Some operations select their pages in the request
  body (searches, mostly): when such a response says there are more
  pages, `all` fails with `Invalid_argument` instead of returning only the
  first page. `page.info.raw` keeps the whole `result_info`.
- **Dates and times** are [Ptime](https://erratique.ch/software/ptime)
  values: `Ptime.t` for `date-time` members and parameters, `Ptime.date`
  for `date` ones, read from RFC 3339 strings with any offset (or none,
  read as UTC, as Pages' examples have them) and written in UTC
  (`Cloudflare_runtime.date_time_to_string`:
  `2026-11-16T20:45:29.697332Z`). Such members are options, even required
  ones (`null`, absent or `""` is `None`; a malformed value fails
  decoding), except in form bodies.
- **Integers** are `int`s, which hold 31 bits with wasm_of_ocaml and 32
  with js_of_ocaml (63 natively): those the specification says may be
  larger are `int64` (`format: int64`, read from JSON numbers or decimal
  strings) or `Openapi_runtime.Uint32.t` (`format: uint32`, a private
  `int64`: `(asn :> int64)`).
- **Request bodies** are records for JSON bodies, strings for raw ones,
  and records with one field per part for `multipart/form-data` (text,
  JSON, or a `Cloudflare_runtime.Multipart.file` for files). Uploading a
  module Worker:

  ```ocaml
  let upload_worker ~account_id ~script_name ~metadata code =
    Cloudflare_api_workers.Legacy.Scripts.update_multipart ~account_id ~script_name
      ~body:
        {
          metadata;
          files =
            [ Cloudflare_runtime.Multipart.file ~filename:"worker.js"
                ~content_type:"application/javascript+module" code ];
        }
      ()
  ```
- **Building values:** every record type has a `make` constructor, with
  optional arguments for the members that may be absent, so that only
  what is set needs writing:

  ```ocaml
  module Dns = Cloudflare_api_dns.Records

  let create_a ~zone_id ~name ip =
    Dns.create ~zone_id
      ~body:(Dns.Dns_record_post.make ~name ~ttl:300.
               ~type_:(A (Dns.A_record.make ~content:ip ())) ())
      ()
  ```

  Record literals work too (constructors and fields are found from the
  expected type). In types sent in requests, an optional member that may
  be `null` is an `option option`, to tell `null` from absent:
  `Dns.Dns_record_patch.make ~comment:None ~type_:… ()` clears a record's
  comment (`"comment": null`), while leaving `~comment` out leaves it as
  it is. An operation whose body or response is the same schema
  as an earlier operation's has a module named after it, an alias
  (`Cloudflare_api_r2.Buckets.Cors.Update_body`).
- **Failures** are Lwt failures with `Cloudflare_lwt.Error`:
  - `Api` for Cloudflare's errors, with their codes;
  - `Status` for other APIs' error bodies (`{"error": {"type",
    "message"}}`, as Anthropic's);
  - `Unexpected`, `Transport` and `Runtime`;
  - `Rate_limited`, around one of the above, for a rate limit (429):
    with the delay the server asked for and the rate-limit headers and
    request ids (`cf-ray`).
- **Retries and timeouts:** as in Cloudflare's official SDKs, requests are
  retried on transport errors and on HTTP 408, 409, 429 and 5xx
  (`Cloudflare_runtime.Api.retry_rules`; see openapi-gen's
  `Openapi_runtime.Retry`).
  - By default there are 2 retries, with exponential backoff and jitter,
    from 0.5 s up to 8 s.
  - The delay the server asks for is honoured: `retry-after-ms`, or
    `Retry-After` in seconds or as an HTTP date. It is waited for exactly,
    up to 60 s (`max_retry_after`); for a longer one, the request fails
    rather than retry inside the server's window.
  - Each attempt times out after 60 s by default. For streamed bodies
    (below), the timeout is an idle timeout.
  - `run`, `fold_pages` and `all` take `?timeout`, `?retry` (e.g.
    `Cloudflare_lwt.no_retry`) and `?on_retry`.
  - All methods are retried, POST included, as in the official SDKs: a
    request that timed out on the client's side may still have been
    performed, so a retried D1 `INSERT` or queue send can happen twice.
    Pass `~idempotent:false` (or `~retry:Cloudflare_lwt.no_retry`) where
    that matters: a rate-limited request (429), which was not performed,
    is still retried.
  - No runner reuses connections: each request (each page of `all`)
    opens its own, TLS handshake included.
  - Redirects are followed (301, 302, 307, 308; 303 as a `GET`), up to 5,
    credentials kept only on the same origin, except for operations that
    only redirect (whose response is `Raw`); `~follow_redirects` says
    otherwise (see openapi-gen's `Openapi_runtime.Redirect`). Requests are
    not paced (`Api.pacing` is `Pacing.none`).
  - `Cloudflare_runtime.Retry.make` builds a policy: number of retries,
    delays, and the longest delay waited for; which statuses are retried is
    the API's (`Api.retry_rules`).
  - openapi-gen's `checks/robust` checks all this against a
    fault-injection server, with every runner (curl, cohttp, fetch in
    node, Eio, Async); `checks/robust_check` here checks Cloudflare's
    instances (envelope, `CLOUDFLARE_*` settings, services through a
    client), natively and in Workers.
- **Streaming large bodies:** `Cloudflare_lwt.download` streams a raw
  response body as a `string Lwt_stream.t`, and `Cloudflare_lwt.upload`
  streams a request body from one (with or without a length). Neither holds
  the body in memory.
  - Each backend streams: the curl one drives libcurl directly, in a
    thread of its own per transfer, with a bounded stream for
    backpressure; cohttp uses its body streams; `fetch` uses JS streams.
  - **Timeouts:** `timeout` (60 s by default) bounds the wait for the
    response headers. For the bodies, it is an idle timeout: a transfer may
    last any time as long as it moves, but is aborted, with a timeout
    error, once nothing has happened for `timeout` seconds. For a
    download, that means no data arriving while a read waits, or no read
    being made: a body left unread is aborted. For an upload, it means the
    stream giving no chunk, or the response not coming.
  - A body that fails is never cut short silently: reading it raises
    `Cloudflare_runtime.Error`. `download`'s `close` gives up on a body at
    once, releasing the connection.
  - **Early answers:** a server may answer before it has read a request
    body (an authentication error, a body too large) and close the
    connection. Every runner reports that answer (e.g. HTTP 401) rather
    than a broken connection: curl reads while it sends, and Eio and the
    cohttp backend write requests with a body themselves, reading the
    response at the same time. In a Worker, `fetch` does too with
    Cloudflare's API (checked on 2026-11-29: a 20 MB streamed upload with
    a bad token gets its 401); only from a server that resets the
    connection with the body unread does a streamed upload fail with
    workerd's "Network connection lost".
  - `Cloudflare_services_lwt.R2.get_stream` and `put_stream` build on them.
  - In a Worker, `Cloudflare_stream.of_lwt_stream` / `to_lwt_stream`
    connect REST streams to requests and responses.
  - `checks/stream_rest` streams 64 MiB through R2's REST API and back
    natively (byte-identical, peak memory 23–24 MiB with curl and cohttp),
    and 8 MiB from a Worker (js and wasm).
- **Same code natively and in a Worker:** `examples/dns_records/demo.ml` is
  linked with the curl backend in `native.ml` and with the fetch backend in
  `worker.ml`.

## Clients, credentials and logging

A client holds the settings shared by requests: credentials, base URL,
timeout, retry policy, logger and User-Agent. Every runner has one
(`Cloudflare_lwt.Client`, `Cloudflare_eio.Client`,
`Cloudflare_async.Client`), with the same functions as the runner, minus
the settings:

```ocaml
let client = Cloudflare_lwt.Client.from_env ~user_agent:"my-tool/1.0" () in
let* zones = Cloudflare_lwt.Client.all client (Cloudflare_api_zones.list ()) in
...
```

- **Credentials** (`Cloudflare_runtime.auth`): an API token (`Token`), the
  legacy global API key with its email (`Cloudflare_runtime.key ~email
  ~key`), or a user service key (`Cloudflare_runtime.service_key`, sent as
  `X-Auth-User-Service-Key`, for the Origin CA certificate operations).
  `Headers` sends credentials as given headers.
- **From the environment**, as in Cloudflare's official SDKs:
  `CLOUDFLARE_API_TOKEN`; or `CLOUDFLARE_API_KEY` and `CLOUDFLARE_EMAIL`; or
  `CLOUDFLARE_API_USER_SERVICE_KEY`. `CLOUDFLARE_BASE_URL` changes the base
  URL (e.g. for a mock server). `Client.from_env` raises `Failure` without
  credentials; `Cloudflare_runtime.Auth.from_env` returns an option.
  - Both take `?getenv`: in a Worker,
    `~getenv:(Cloudflare_worker.var env)` reads the Worker's variables and
    secrets.
- **Logging:** pass `~log` to a runner function or a client to receive
  every request, response (status, duration, and rate-limit headers and
  request ids), redirect, retry and failure, as `Cloudflare_runtime.Log.event`s
  (request headers, and so credentials, are never included; secrets in
  query parameters are replaced, `Api.log_redact`). `Cloudflare_runtime.Log.to_stderr` prints them.
  - Without `~log`, `CLOUDFLARE_LOG=debug` prints every event on stderr,
    and `CLOUDFLARE_LOG=info` only retries and failures.

  ```
  [cloudflare] GET https://api.cloudflare.com/client/v4/zones: 503 in 0.084s
  [cloudflare] GET https://api.cloudflare.com/client/v4/zones: attempt 1 failed (HTTP 503; …), retrying in 0.43s
  ```
- **User-Agent:** requests send
  `cloudflare-ocaml/VERSION (OCaml VERSION)`, after the application's own
  name if given (`~user_agent:"my-tool/1.0"`). An operation's own
  `User-Agent` header wins.
- **Services** (KV, R2, D1, Queues, Workers AI over REST) take a client:
  `Cloudflare_services_lwt.Kv.v ~account_id ~namespace_id client`, and likewise with
  `Cloudflare_services_eio` and `Cloudflare_services_async`. Their
  requests, streams included, use the client's settings.
- **Per-request headers and query parameters** need no option:
  operations are records, so `{ op with headers = ... }` adds headers and
  `{ op with query = ... }` adds parameters.

## Eio and Async

`Cloudflare_eio` and `Cloudflare_async` run the same operations natively,
with the same retries, timeouts and streaming as `Cloudflare_lwt`. All
three raise `Cloudflare_runtime.Error` (`Cloudflare_lwt.Error` is the same
exception), and share `Cloudflare_runtime.Retry`.

```ocaml
(* Eio: direct style; a connection holds the network, the clock and TLS. *)
Eio_main.run @@ fun env ->
let conn = Cloudflare_eio.make ~net:(Eio.Stdenv.net env) ~clock:(Eio.Stdenv.clock env) () in
let zones = Cloudflare_eio.all ~auth conn (Cloudflare_api_zones.list ()) in
...

(* Async *)
let%bind zones = Cloudflare_async.all ~auth (Cloudflare_api_zones.list ()) in
...
```

- **Eio** (`cloudflare-api-eio`): cohttp-eio, with TLS from tls-eio,
  checking certificates against the system's CA certificates
  (`?authenticator` to change that). `make` seeds mirage-crypto's random
  number generator if needed.
  - Requests without a body and downloads connect to the first address
    the host name resolves to; requests with a body (and uploads) try them
    in turn.
  - Each request has its own connection, on a switch that is finished
    when the request is over.
  - `download ~auth client op f` calls `f` with the response; its body (an
    `Eio.Flow.source`) can only be read within `f`. If nothing is read for
    `timeout` seconds, `f` is cancelled with a timeout error. `upload`
    reads its body from any `Eio.Flow.source`.
  - Uploads write the request themselves (through cohttp's IO functors
    and `Cohttp_eio.Private.IO`): cohttp-eio's client only sends a
    `Content-Length` with string bodies.
- **Async** (`cloudflare-api-async`): libcurl, one thread per transfer, as
  in `openapi-lwt-curl`. cohttp-async is not used: its only TLS
  path is async_ssl, which does not build against OpenSSL 4.
  - Catch errors with `Monitor.try_with ~extract_exn:true`.
  - A timed-out transfer is aborted (curl's progress callback), instead of
    running on in its thread.
  - Bodies are `string Pipe.Reader.t`s, with pushback. A download's
    `transfer` tells whether the body was complete (the pipe ends either
    way). Closing the pipe aborts the transfer at once.
- **Services:** `Cloudflare_services_eio` and `Cloudflare_services_async`
  (packages `cloudflare-services-eio`, `cloudflare-services-async`) give
  KV, R2, D1, Queues and Workers AI over the REST API:
  `Cloudflare_services_eio.Kv.v ~account_id ~namespace_id client`, with a
  `Cloudflare_eio.Client.t`.
  R2 also streams: `get_stream`/`put_stream`, with flows (Eio) or pipes
  (Async).
  - The service interfaces (`Cloudflare_kv.S`, `Cloudflare_r2.S`,
    `Cloudflare_d1.S`, `Cloudflare_queues.Producer`, `Cloudflare_ai.S`)
    have an `Io` submodule, the I/O library of the implementation:
    `Cloudflare_lwt.Io` for `Cloudflare_services_lwt.Kv` and `Cloudflare_worker.Kv`,
    `Cloudflare_eio.Io` (direct style), `Cloudflare_async.Io`. Code
    written against `S` and `S.Io` runs with every implementation
    (`checks/{kv,r2,d1,queue,ai}_check/check.ml`).
  - Code that uses Lwt with a service must say so:
    `module F (K : Cloudflare_kv.S with type 'a Io.t = 'a Lwt.t)`.
  - The REST implementations are functors over a runner
    (`Cloudflare_runtime.RUNNER`), in `cloudflare-services.rest`, which
    does not depend on any I/O library. `Cloudflare_services_lwt.Kv` and the others are its
    Lwt instances, with the same interfaces as before.
- **Checks** (2026-11-28): the fault-injection checks (`native_eio`,
  `native_async`, now in openapi-gen); `checks/live_check`
  (DNS pagination, TLS rejections on badssl.com, 64 MiB through R2's
  REST API and back with and without a length, peak memory 23 MiB with
  Eio and about 70 MiB with Async, mostly Async itself); the KV, R2, D1
  and Queues scenarios live with Lwt, Eio and Async (`native`,
  `native_eio`, `native_async` in `checks/{kv,r2,d1,queue}_check`),
  and through the bindings in local workerd; the Workers AI scenario
  once each with Eio and Async (`checks/ai_check`).
