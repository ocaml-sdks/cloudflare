(* Unit tests for runtime edge cases, Workers AI SSE streaming, and REST
   service implementations driven through a pure mock runner. *)

module R = Cloudflare_runtime

let check cond msg = if not cond then failwith ("assertion failed: " ^ msg)

let check_raises f pred msg =
  match f () with
  | _ -> failwith ("expected exception: " ^ msg)
  | exception e ->
      if not (pred e) then
        failwith
          (Printf.sprintf "unexpected exception (%s): %s" msg
             (Printexc.to_string e))

(* --- Runtime: pagination, of_http, Retry, Log, Tagged, Untagged, headers --- *)

let test_pagination () =
  let base_op =
    R.make ~meth:`GET ~path:"/items"
      ~response:(R.Json (R.page_jsont Jsont.int))
      ()
  in
  let make_page ?page ?per_page ?count ?total_count ?total_pages ?cursor () =
    {
      R.items = [ 1 ];
      info =
        Some
          {
            page;
            per_page;
            count;
            total_count;
            total_pages;
            cursor;
            raw = Jsont.Json.null ();
          };
    }
  in
  (* Cursor progression; a repeated cursor is an error of the loop over
     pages (follow_page), rather than a silent stop. *)
  (match R.next_page base_op (make_page ~cursor:"c1" ()) with
  | Some op1 -> (
      check (List.assoc_opt "cursor" op1.query = Some "c1") "cursor set to c1";
      match
        R.follow_page (R.first_page op1) op1 (make_page ~cursor:"c1" ())
      with
      | _ -> failwith "repeated cursor should be a Page_cycle error"
      | exception R.Error (R.Page_cycle { query; _ }) ->
          check
            (List.assoc_opt "cursor" query = Some "c1")
            "Page_cycle names the cursor")
  | None -> failwith "expected next cursor page");
  (* Page / total_pages progression. *)
  (match R.next_page base_op (make_page ~page:1 ~total_pages:2 ()) with
  | Some op2 ->
      check (List.assoc_opt "page" op2.query = Some "2") "page=2";
      check
        (R.next_page op2 (make_page ~page:2 ~total_pages:2 ()) = None)
        "stop at total_pages"
  | None -> failwith "expected page 2");
  (* Fallback to per_page / total_count when total_pages = None. *)
  (match
     R.next_page base_op (make_page ~page:1 ~per_page:20 ~total_count:45 ())
   with
  | Some op2 ->
      check (List.assoc_opt "page" op2.query = Some "2") "fallback page=2"
  | None -> failwith "expected fallback page 2");
  check
    (R.next_page base_op (make_page ~page:3 ~per_page:20 ~total_count:45 ())
    = None)
    "fallback stops when page * per_page >= total_count"

let test_of_http_and_headers () =
  let json_op =
    R.make ~meth:`GET ~path:"/x"
      ~response:(R.Json (R.result_jsont Jsont.int))
      ()
  in
  (* Non-Cloudflare JSON error body falls back to Unexpected, not empty Api. *)
  (match R.of_http json_op ~status:502 {|{}|} with
  | Error (R.Unexpected { status = 502; body = "{}"; _ }) -> ()
  | _ -> failwith "expected Unexpected for {}");
  (* Cloudflare error with documentation_url: null decodes cleanly. *)
  let err_body =
    {|{"success":false,"errors":[{"code":1000,"message":"boom","documentation_url":null}],"messages":[]}|}
  in
  (match R.of_http json_op ~status:400 err_body with
  | Error
      (R.Api
         {
           status = 400;
           errors =
             [ { code = 1000; message = "boom"; documentation_url = None } ];
           _;
         }) ->
      ()
  | _ -> failwith "expected Api error with null documentation_url");
  (* Trailing slash stripped from base_url; blank CLOUDFLARE_BASE_URL ignored. *)
  let req =
    R.to_http ~base_url:"https://example.test/v4/" ~auth:(R.Token "t") json_op
  in
  check (req.url = "https://example.test/v4/x") "trailing slash stripped";
  let cfg =
    R.Config.from_env
      ~getenv:(function
        | "CLOUDFLARE_API_TOKEN" -> Some "tok"
        | "CLOUDFLARE_BASE_URL" -> Some "   "
        | "CLOUDFLARE_LOG" -> Some "   "
        | _ -> None)
      ()
  in
  check (cfg.base_url = None) "blank CLOUDFLARE_BASE_URL ignored";
  check (cfg.log = None) "blank CLOUDFLARE_LOG ignored";
  (* CRLF / NUL / invalid header name rejected. *)
  let bad_val =
    R.make ~meth:`GET ~path:"/x"
      ~headers:[ ("X-Test", "ok\r\nEvil: 1") ]
      ~response:R.Empty ()
  in
  check_raises
    (fun () -> R.to_http ~auth:(R.Token "t") bad_val)
    (function Invalid_argument _ -> true | _ -> false)
    "CRLF header value";
  let bad_name =
    R.make ~meth:`GET ~path:"/x"
      ~headers:[ ("Bad Header", "v") ]
      ~response:R.Empty ()
  in
  check_raises
    (fun () -> R.to_http ~auth:(R.Token "t") bad_name)
    (function Invalid_argument _ -> true | _ -> false)
    "invalid header name";
  (* Query.csv / opt_csv *)
  let q =
    R.Query.(
      opt_csv "ids" Fun.id (Some [ "a"; "b"; "c" ])
      @ opt_csv "empty" Fun.id (Some []))
  in
  check (q = [ ("ids", "a,b,c") ]) "Query.opt_csv"

let test_retry_and_log () =
  (* Retry.make validation *)
  check_raises
    (fun () -> R.Retry.make ~max_retries:(-1) ())
    (function Invalid_argument _ -> true | _ -> false)
    "negative max_retries";
  check_raises
    (fun () -> R.Retry.make ~initial_delay:(-1.) ())
    (function Invalid_argument _ -> true | _ -> false)
    "negative initial_delay";
  (* initial_delay = 0. with huge attempt must stay 0., not NaN/inf. *)
  let r0 = R.Retry.make ~max_retries:2000 ~initial_delay:0. ~max_delay:10. () in
  check
    (R.Retry.delay r0 ~attempt:1500 ~retry_after:None = Some 0.)
    "zero initial_delay stays finite";
  (* Negative retry-after-ms falls through to Retry-After. *)
  check
    (R.Retry.retry_after [ ("retry-after-ms", "-5"); ("Retry-After", "4") ]
    = Some 4.)
    "negative retry-after-ms falls back to Retry-After";
  (* Cloudflare's rules (as its SDKs): 408 and 409 retried, and every
     method. *)
  let rules = R.Api.retry_rules in
  let verdict status = rules.classify ~now:0. ~status ~headers:[] "{}" in
  check
    (match verdict 408 with R.Retry.Retry _ -> true | _ -> false)
    "408 retryable";
  check
    (match verdict 409 with R.Retry.Retry _ -> true | _ -> false)
    "409 retryable";
  check
    (match verdict 429 with R.Retry.Rate_limit _ -> true | _ -> false)
    "429 a rate limit";
  check rules.retry_all_methods "every method retried";
  check
    (R.Retry.decide R.Retry.default rules ~idempotent:true ~attempt:1
       (verdict 503)
    <> None)
    "503 retried";
  (* Invalid HTTP dates rejected. *)
  check
    (R.Retry.http_date "Sun, 32 Nov 1994 08:49:37 GMT" = None)
    "day 32 rejected";
  check
    (R.Retry.http_date "Sun, 06 Nov 1994 25:00:00 GMT" = None)
    "hour 25 rejected";
  check
    (R.Retry.http_date "Sun, 06 Nov 1994 08:49:37 GMT extra" = None)
    "trailing junk rejected";
  (* Log.from_env info vs debug *)
  check
    (R.Log.from_env
       ~getenv:(function "CLOUDFLARE_LOG" -> Some "info" | _ -> None)
       ()
    <> None)
    "info logger";
  check
    (R.Log.from_env
       ~getenv:(function "CLOUDFLARE_LOG" -> Some "off" | _ -> None)
       ()
    = None)
    "off logger"

let test_tagged_and_untagged () =
  (* Untagged.Integer rejects fractional floats and accepts integral floats. *)
  let module U = R.Untagged in
  let codec =
    Jsont.map
      ~dec:
        (U.decode
           ~other:(fun _ -> `Other)
           [
             U.case U.Integer Jsont.int (fun i -> `Int i);
             U.case U.Number Jsont.number (fun f -> `Float f);
           ])
      ~enc:(function
        | `Int i -> U.encode Jsont.int i
        | `Float f -> U.encode Jsont.number f
        | `Other -> Jsont.Json.null ())
      Jsont.json
  in
  check
    (Result.get_ok (Jsont_bytesrw.decode_string codec "2.0") = `Int 2)
    "2.0 decodes as Integer";
  check
    (Result.get_ok (Jsont_bytesrw.decode_string codec "2.5") = `Float 2.5)
    "2.5 decodes as Number";
  (* Tagged.opt_tag_jsont + Tagged.protect: error during decode must not leak tags. *)
  let tagged = R.Tagged.create ~name:"kind" in
  let known = [ "ok" ] in
  let ok_case =
    Jsont.Object.Case.map (Some "ok")
      (Jsont.Object.map Fun.id
      |> Jsont.Object.mem "v" Jsont.int ~enc:Fun.id
      |> Jsont.Object.finish)
      ~dec:(fun v -> `Ok v)
  in
  let other_case =
    Jsont.Object.Case.map None
      (Jsont.Object.map Fun.id
      |> Jsont.Object.keep_unknown Jsont.json_mems ~enc:Fun.id
      |> Jsont.Object.finish)
      ~dec:(fun j -> `Other (R.Tagged.other tagged j))
  in
  let u_jsont =
    Jsont.Object.map Fun.id
    |> Jsont.Object.case_mem "kind"
         (R.Tagged.opt_tag_jsont ~known tagged)
         ~tag_compare:(Option.compare String.compare)
         ~enc:Fun.id
         ~enc_case:(function
           | `Ok v -> Jsont.Object.Case.value ok_case v
           | `Other j ->
               Jsont.Object.Case.value other_case
                 (R.Tagged.encode_other tagged j))
         Jsont.Object.Case.[ make ok_case; make other_case ]
    |> Jsont.Object.finish
  in
  (* Trigger a decode failure inside the "ok" case after reading the tag. *)
  let bad =
    R.Tagged.protect (fun () ->
        Jsont_bytesrw.decode_string u_jsont {|{"kind":"ok","v":"not-an-int"}|})
  in
  check (Result.is_error bad) "bad ok case fails";
  (* Subsequent decode of unknown tag (including "") must get its own tag cleanly. *)
  match
    R.Tagged.protect (fun () ->
        Jsont_bytesrw.decode_string u_jsont {|{"kind":"","x":1}|})
  with
  | Ok (`Other j) ->
      let s = Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j) in
      check
        (s = {|{"kind":"","x":1}|} || s = {|{"x":1,"kind":""}|})
        ("empty tag preserved: " ^ s)
  | _ -> failwith "expected Other with empty string tag"

(* --- Workers AI: Text_stream & Embeddings --- *)

let test_ai_stream_and_embeddings () =
  let p = Cloudflare_ai.Text_stream.parser () in
  (* CRLF split across chunks, bare CR, and trailing event flushed by finish. *)
  let a = Cloudflare_ai.Text_stream.feed p "data: {\"response\":\"A\"}\r" in
  let b =
    Cloudflare_ai.Text_stream.feed p
      "\n\r\ndata: {\"response\":\"B\"}\r\rdata: {\"response\":\"C\"}"
  in
  let c = Cloudflare_ai.Text_stream.finish p in
  check
    (a = [] && b = [ "A"; "B" ] && c = [ "C" ])
    "split CRLF, bare CR, and finish";
  (* [DONE] latches: subsequent events and finish produce nothing. *)
  let p2 = Cloudflare_ai.Text_stream.parser () in
  let x =
    Cloudflare_ai.Text_stream.feed p2
      "data: {\"response\":\"hi\"}\n\n\
       data: [DONE]\n\n\
       data: {\"response\":\"ignored\"}\n\n"
  in
  let y =
    Cloudflare_ai.Text_stream.feed p2
      "data: {\"response\":\"still ignored\"}\n\n"
  in
  let z = Cloudflare_ai.Text_stream.finish p2 in
  check (x = [ "hi" ] && y = [] && z = []) "[DONE] latches";
  (* Embeddings with shape: null decodes cleanly. *)
  let emb =
    Result.get_ok
      (Jsont_bytesrw.decode_string Cloudflare_ai.Embeddings.output_jsont
         {|{"shape":null,"data":[[0.1,0.2]]}|})
  in
  check (emb.shape = [] && emb.data = [ [ 0.1; 0.2 ] ]) "embeddings null shape"

(* --- REST services via a pure mock runner --- *)

module Mock_io : R.IO with type 'a t = 'a = struct
  type 'a t = 'a

  let return x = x
  let bind x f = f x
  let map f x = f x
  let fail = raise
  let catch f h = try f () with e -> h e
  let protect f ~finally = Fun.protect ~finally f
end

module Mock_runner :
  R.RUNNER
    with module Io = Mock_io
     and type client = R.http_request -> int * (string * string) list * string =
struct
  module Io = Mock_io

  type client = R.http_request -> int * (string * string) list * string

  let run handler op =
    let req = R.to_http ~auth:(R.Token "MOCK") op in
    let status, headers, body = handler req in
    R.of_http ~headers op ~status body

  let with_ ?timeout:_ ?retry:_ ?headers:_ ?follow_redirects:_ ?base_url:_
      ?on_response:_ h =
    h

  let now () = 0.
  let sleep _ _ = Io.return ()
end

module Kv = Cloudflare_services_rest.Kv.Make (Mock_runner)
module R2 = Cloudflare_services_rest.R2.Make (Mock_runner)
module D1 = Cloudflare_services_rest.D1.Make (Mock_runner)
module Queues = Cloudflare_services_rest.Queues.Make (Mock_runner)
module Ai = Cloudflare_services_rest.Ai.Make (Mock_runner)

let test_kv_service () =
  (* 404 missing key -> None; 404 with code 10013 (missing namespace) -> Error (Api _). *)
  let missing_key =
    Kv.v ~account_id:"acc" ~namespace_id:"ns" (fun _ ->
        ( 404,
          [],
          {|{"success":false,"errors":[{"code":10009,"message":"key not found"}],"messages":[]}|}
        ))
  in
  check (Kv.get missing_key "k" = None) "KV 404 missing key -> None";
  let missing_ns =
    Kv.v ~account_id:"acc" ~namespace_id:"badns" (fun _ ->
        ( 404,
          [],
          {|{"success":false,"errors":[{"code":10013,"message":"namespace not found"}],"messages":[]}|}
        ))
  in
  check_raises
    (fun () -> Kv.get missing_ns "k")
    (function
      | R.Error (R.Api { errors = [ { code = 10013; _ } ]; _ }) -> true
      | _ -> false)
    "KV 404 code 10013 propagates Api error";
  (* Kv.put floors expiration; Kv.put_json supports ?metadata and get_json fails with Runtime on bad JSON. *)
  let last_url = ref "" in
  let kv =
    Kv.v ~account_id:"acc" ~namespace_id:"ns" (fun req ->
        last_url := req.url;
        if req.meth = "PUT" then
          (200, [], {|{"success":true,"errors":[],"messages":[],"result":null}|})
        else (200, [], "not-json"))
  in
  Kv.put ~expiration:1700000000.9 kv "k" "v";
  check
    (String.ends_with ~suffix:"expiration=1700000000" !last_url)
    "KV expiration floored";
  Kv.put_json ~metadata:(Jsont.Json.bool true) kv Jsont.int "k" 42;
  check_raises
    (fun () -> Kv.get_json kv Jsont.int "k")
    (function R.Error (R.Runtime _) -> true | _ -> false)
    "Kv.get_json invalid JSON raises Runtime error"

let test_r2_service () =
  check (Cloudflare_r2.unquote {|W/"abc"|} = "abc") "R2 unquote weak etag";
  check (Cloudflare_r2.unquote {|"xyz"|} = "xyz") "R2 unquote strong etag";
  (* 404 missing object -> None; 404 code 10006 (missing bucket) -> Api error. *)
  let missing_obj =
    R2.v ~account_id:"acc" ~bucket:"b" (fun _ ->
        ( 404,
          [],
          {|{"success":false,"errors":[{"code":10007,"message":"not found"}],"messages":[]}|}
        ))
  in
  check (R2.get missing_obj "k" = None) "R2 404 missing object -> None";
  let missing_bucket =
    R2.v ~account_id:"acc" ~bucket:"bad" (fun _ ->
        ( 404,
          [],
          {|{"success":false,"errors":[{"code":10006,"message":"bucket not found"}],"messages":[]}|}
        ))
  in
  check_raises
    (fun () -> R2.get missing_bucket "k")
    (function
      | R.Error (R.Api { errors = [ { code = 10006; _ } ]; _ }) -> true
      | _ -> false)
    "R2 404 code 10006 propagates Api error";
  (* Null fields + empty cursor "" filtered to None. *)
  let r2_list =
    R2.v ~account_id:"acc" ~bucket:"b" (fun _ ->
        ( 200,
          [],
          {|{"success":true,"errors":[],"messages":[],"result":[{"key":"a","size":12,"etag":"\"e\"","http_metadata":{"contentType":null},"custom_metadata":null}],"result_info":{"is_truncated":false,"cursor":"","delimited":null}}|}
        ))
  in
  let listing = R2.list r2_list in
  check
    (List.length listing.objects = 1
    && listing.cursor = None && listing.prefixes = [])
    "R2 list nulls & empty cursor"

let test_d1_service () =
  (* batch [] short-circuits without making any HTTP request. *)
  let calls = ref 0 in
  let d1_empty =
    D1.v ~account_id:"acc" ~database_id:"db" (fun _ ->
        incr calls;
        failwith "should not be called")
  in
  check (D1.batch d1_empty [] = []) "D1.batch [] short-circuits";
  check (!calls = 0) "D1.batch [] makes 0 calls";
  (* D1.first skips decoding rows 1..N (row 2 has invalid type for Jsont.int). *)
  let d1_rows =
    D1.v ~account_id:"acc" ~database_id:"db" (fun _ ->
        ( 200,
          [],
          {|{"success":true,"errors":[],"messages":[],"result":[{"success":true,"results":[1,"bad-row-2"],"meta":null}]}|}
        ))
  in
  check
    (D1.first d1_rows Jsont.int "SELECT 1" = Some 1)
    "D1.first skips decoding row 2";
  (* Unexpected statement count in D1 response fails with Runtime. *)
  let d1_two =
    D1.v ~account_id:"acc" ~database_id:"db" (fun _ ->
        ( 200,
          [],
          {|{"success":true,"errors":[],"messages":[],"result":[{"success":true,"results":[],"meta":{}},{"success":true,"results":[],"meta":{}}]}|}
        ))
  in
  check_raises
    (fun () -> D1.all d1_two Jsont.int "SELECT 1")
    (function R.Error (R.Unexpected _) -> true | _ -> false)
    "D1.all on 2 statement results raises Unexpected";
  (* Inner statement success: false fails with Runtime. *)
  let d1_fail =
    D1.v ~account_id:"acc" ~database_id:"db" (fun _ ->
        ( 200,
          [],
          {|{"success":true,"errors":[],"messages":[],"result":[{"success":false,"results":[],"meta":{}}]}|}
        ))
  in
  check_raises
    (fun () -> D1.run d1_fail "BAD SQL")
    (function R.Error (R.Unexpected { status = 200; _ }) -> true | _ -> false)
    "D1 inner success:false raises Unexpected"

let test_queues_and_ai_services () =
  (* send_batch [] short-circuits *)
  let calls = ref 0 in
  let q_empty =
    Queues.v ~account_id:"acc" ~queue_id:"q" (fun _ ->
        incr calls;
        failwith "should not be called")
  in
  Queues.send_batch q_empty [];
  check (!calls = 0) "Queues.send_batch [] short-circuits";
  (* pull: case-insensitive CF-Content-Type and `Bytes on "bytes", decoded
     from base64 ("cmF3" is "raw") *)
  let q_pull =
    Queues.v ~account_id:"acc" ~queue_id:"q" (fun _ ->
        ( 200,
          [],
          {|{"success":true,"errors":[],"messages":[],"result":{"messages":[{"id":"m1","body":"cmF3","lease_id":"l1","attempts":1,"timestamp_ms":1000,"metadata":{"CF-Content-Type":"bytes"}}]}}|}
        ))
  in
  let lease =
    match Queues.pull q_pull with
    | [ ({ body = `Bytes "raw"; _ }, l) ] -> l
    | _ -> failwith "expected `Bytes with case-insensitive CF-Content-Type"
  in
  (* pull: json bodies plain (as seen live) or in base64 (as documented);
     a bytes body that is not base64 is kept as it is *)
  let pulled items =
    let q =
      Queues.v ~account_id:"acc" ~queue_id:"q" (fun _ ->
          ( 200,
            [],
            Printf.sprintf
              {|{"success":true,"errors":[],"messages":[],"result":{"messages":[%s]}}|}
              (String.concat ","
                 (List.map
                    (fun (body, ct) ->
                      Printf.sprintf
                        {|{"id":"m","body":%S,"lease_id":"l","attempts":0,"timestamp_ms":0,"metadata":{"CF-Content-Type":%S}}|}
                        body ct)
                    items)) ))
    in
    List.map
      (fun ((m : Cloudflare_queues.message), _) -> m.body)
      (Queues.pull q)
  in
  let json_str j = Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j) in
  (match
     pulled
       [
         ({|{"a":1}|}, "json");
         ("eyJhIjoxfQ==", "json");
         ("not base64!", "bytes");
         ("aGk=", "text");
       ]
   with
  | [ `Json a; `Json b; `Bytes "not base64!"; `Text "aGk=" ] ->
      check
        (json_str a = {|{"a":1}|} && json_str b = {|{"a":1}|})
        "Queues.pull: json bodies, plain or base64"
  | _ ->
      failwith
        "Queues.pull: json bodies plain or base64, bytes not base64 kept, text \
         untouched");
  (* ack warnings raise Runtime error *)
  let q_warn =
    Queues.v ~account_id:"acc" ~queue_id:"q" (fun _ ->
        ( 200,
          [],
          {|{"success":true,"errors":[],"messages":[],"result":{"ackCount":0,"retryCount":0,"warnings":{"l1":"lease expired"}}}|}
        ))
  in
  check_raises
    (fun () -> Queues.ack q_warn [ lease ])
    (function R.Error (R.Runtime _) -> true | _ -> false)
    "Queues.ack warnings raise Runtime";
  (* send_json / send_batch_json encode with the codec; Cloudflare_queues.json decodes bodies *)
  let sent = ref [] in
  let q_json =
    Queues.v ~account_id:"acc" ~queue_id:"q" (fun req ->
        sent := Option.value ~default:"" req.body :: !sent;
        (200, [], {|{"success":true,"errors":[],"messages":[],"result":{}}|}))
  in
  Queues.send_json q_json Jsont.(list int) [ 1; 2 ];
  Queues.send_batch_json q_json Jsont.int [ 3; 4 ];
  check
    (List.rev !sent
    = [
        {|{"content_type":"json","body":[1,2]}|};
        {|{"messages":[{"content_type":"json","body":3},{"content_type":"json","body":4}]}|};
      ])
    "Queues.send_json / send_batch_json bodies";
  let msg body =
    { Cloudflare_queues.id = "m"; timestamp_ms = 0.; attempts = 1; body }
  in
  check
    (Cloudflare_queues.json
       Jsont.(list int)
       (msg (`Json (Jsont.Json.list [ Jsont.Json.int 1; Jsont.Json.int 2 ])))
    = [ 1; 2 ])
    "Cloudflare_queues.json decodes a JSON body";
  check
    (Cloudflare_queues.json Jsont.string (msg (`Text "s")) = "s")
    "Cloudflare_queues.json: a text body is a JSON string";
  check
    (Cloudflare_queues.json Jsont.(list int) (msg (`Text "[1,2]")) = [ 1; 2 ])
    "Cloudflare_queues.json: a text body that is JSON (pulled without its \
     content type)";
  check_raises
    (fun () -> Cloudflare_queues.json Jsont.int (msg (`Text "s")))
    (function R.Error (R.Runtime _) -> true | _ -> false)
    "Cloudflare_queues.json: wrong type raises Runtime";
  check_raises
    (fun () -> Cloudflare_queues.json Jsont.int (msg (`Bytes "b")))
    (function R.Error (R.Runtime _) -> true | _ -> false)
    "Cloudflare_queues.json: bytes raise Runtime";
  (* Ai rejects path traversal segments *)
  let ai = Ai.v ~account_id:"acc" (fun _ -> failwith "should not be called") in
  List.iter
    (fun bad_model ->
      check_raises
        (fun () -> Ai.run_json ai bad_model (Jsont.Json.object' []))
        (function Invalid_argument _ -> true | _ -> false)
        ("Ai rejects model " ^ bad_model))
    [ ""; "../zones"; "@cf/../evil"; "@cf/./foo" ]

let () =
  test_pagination ();
  test_of_http_and_headers ();
  test_retry_and_log ();
  test_tagged_and_untagged ();
  test_ai_stream_and_embeddings ();
  test_kv_service ();
  test_r2_service ();
  test_d1_service ();
  test_queues_and_ai_services ()
