(* The rest of the Workers API in direct style, with Eio
   (cloudflare-worker.eio.bindings: Foo_eio is Foo in direct style).
   /html                   HTMLRewriter (Cloudflare_worker_eio_bindings.Html_rewriter), the document of
                           checks/html_check, with an Eio sleep in a handler
   /wf/start, /wf/approve?id=, /wf/status?id=
                           a Workflow written in Eio (Cloudflare_worker_eio_bindings.Workflow_entrypoint),
                           driven through Cloudflare_worker_eio_bindings.Workflow
   /email-last, /send      an email handler in Eio (Cloudflare_worker_eio_bindings.Email;
                           deliver with POST /cdn-cgi/local/email), and sending
   /gen                    generated bindings: Hyperdrive, Hello World
   /ratelimit?key=         5 calls against a limit of 3 *)

module W = Cloudflare_worker_eio
module Wf = Cloudflare_worker_eio_bindings.Workflow
module Step = Cloudflare_worker_eio_bindings.Workflow_entrypoint.Step
open Cloudflare_worker_eio_bindings.Html_rewriter

let page =
  {|<!DOCTYPE html>
<html><head><title>Old title</title><script>alert("removed")</script></head>
<body><!-- secret: removed --><!-- kept comment -->
<h1>Hello</h1>
<p class="intro">Text with <b>bold</b> and more text.</p>
<a href="http://example.com/a" id="first">A</a> <a href="https://example.com/b">B</a> <a href="/local">C</a>
<img src="x.png"><img src="y.png" alt="y">
<div id="slot"></div>
</body></html>
|}

let rewrite () =
  let doctype = ref "none" and chunks = ref 0 and first_attrs = ref "" in
  create ()
  |> on "title" ~text:(fun t ->
      if Text_chunk.text t <> "" then Text_chunk.replace t (Text "New <title>"))
  |> on "script" ~element:(fun e -> Element.remove e)
  |> on "a[href^='http:']" ~element:(fun a ->
      Element.set_attribute a "rel" "nofollow")
  |> on "a#first" ~element:(fun a ->
      first_attrs :=
        String.concat " "
          (List.map (fun (k, v) -> k ^ "=" ^ v) (Element.attributes a)))
  |> on "a" ~element:(fun a ->
      Element.on_end_tag a (fun e ->
          End_tag.after e (Html "<sup>&#8599;</sup>")))
  |> on "img:not([alt])" ~element:(fun i ->
      Element.set_attribute i "alt"
        ("image " ^ Option.value (Element.attribute i "src") ~default:"?"))
  |> on "p.intro" ~element:(fun p -> Element.set_tag_name p "section")
  |> on "b" ~element:(fun b -> Element.remove_and_keep_content b)
  |> on "h1" ~element:(fun h ->
      Element.before h (Text "<escaped> & ");
      Element.prepend h (Html "<span>");
      Element.append h (Html "</span>"))
  |> on "#slot" ~element:(fun d ->
      (* waits: the rewriter suspends the stream meanwhile *)
      Js_of_ocaml_eio.Eio_js.sleep 0.05;
      Element.set_inner_content d (Html "<em>after a wait</em>");
      Element.append d
        (Stream
           {
             stream = Cloudflare_stream.of_string " <i>streamed</i>";
             html = true;
           }))
  |> on_document
       ~doctype:(fun d -> doctype := Option.value (Doctype.name d) ~default:"?")
       ~comments:(fun c ->
         if
           String.length (Comment.text c) >= 7
           && String.sub (Comment.text c) 0 7 = " secret"
         then Comment.remove c)
       ~text:(fun _ -> incr chunks)
       ~end_:(fun e ->
         Document_end.append e
           (Html
              (Printf.sprintf
                 "<!-- doctype %s, %d text chunks, first link: %s -->\n"
                 !doctype !chunks !first_attrs)))

(* A Workflow, in direct style. *)
let approval_jsont =
  Jsont.Object.map Fun.id
  |> Jsont.Object.mem "by" Jsont.string ~enc:Fun.id
  |> Jsont.Object.finish

let () =
  Cloudflare_worker_eio_bindings.Workflow_entrypoint.define "Order"
    ~params:Jsont.string ~output:Jsont.string (fun _env event step ->
      let item = event.payload in
      let reserved =
        Step.do_ step "reserve" Jsont.string (fun _ ->
            Js_of_ocaml_eio.Eio_js.sleep 0.01;
            "reserved " ^ item)
      in
      let flaky =
        Step.do_ step "flaky" Jsont.string
          ~retries:{ limit = 3; delay = "1 second"; backoff = Some Constant }
          (fun ctx ->
            if ctx.attempt = 1 then failwith "transient failure"
            else Printf.sprintf "succeeded on attempt %d" ctx.attempt)
      in
      Step.sleep step "cool down" "1 second";
      let approval =
        Step.wait_for_event step "approval" ~type_:"approved"
          ~timeout:"1 minute" approval_jsont
      in
      Step.do_ step "ship" Jsont.string (fun _ ->
          Printf.sprintf "%s; flaky step %s; shipped, approved by %s" reserved
            flaky approval.payload))

(* An email handler, in direct style. *)
let () =
  Cloudflare_worker_eio_bindings.Email.handle (fun msg env _ctx ->
      let raw = Cloudflare_worker_eio_bindings.Email.raw_string msg in
      let subject =
        Option.value (Cloudflare_email.header msg "subject") ~default:""
      in
      W.Kv.put (W.Kv.of_env env "KV") "last"
        (Printf.sprintf "from %s, subject %S, %d bytes read"
           (Cloudflare_worker_bindings.Incoming_email.from msg)
           subject (String.length raw)))

let fetch req env _ctx =
  let q k = Option.value ~default:"" (W.Request.query req k) in
  let wf () = Wf.of_env env "ORDER" in
  match W.Request.path req with
  | "/html" ->
      let source =
        W.Response.make
          ~headers:[ ("Content-Type", "text/html; charset=utf-8") ]
          page
      in
      transform (rewrite ()) source
  | "/wf/start" ->
      let i =
        Wf.create (wf ())
          ~options:
            {
              id = None;
              params =
                Some
                  (Cloudflare_js.to_json
                     (Cloudflare_js.encode Jsont.string "book"));
              retention = None;
              location_hint = None;
            }
      in
      W.Response.text (Wf.Instance.id i ^ "\n")
  | "/wf/approve" ->
      let i = Wf.get (wf ()) (q "id") in
      Wf.Instance.send_event i
        {
          type_ = "approved";
          payload =
            Cloudflare_js.to_json (Cloudflare_js.encode approval_jsont "bob");
        };
      W.Response.text "sent\n"
  | "/wf/status" ->
      let s = Wf.Instance.status (Wf.get (wf ()) (q "id")) in
      W.Response.text
        (Printf.sprintf "%s%s%s\n"
           (Cloudflare_worker_bindings.Workflow.Instance_status_status.to_string
              s.status)
           (match s.output with
           | Some o ->
               " " ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json o)
           | None -> "")
           (match s.error with
           | Some e -> Printf.sprintf " %s: %s" e.name e.message
           | None -> ""))
  | "/email-last" ->
      W.Response.text
        (Option.value
           (W.Kv.get (W.Kv.of_env env "KV") "last")
           ~default:"nothing yet"
        ^ "\n")
  | "/send" ->
      let raw =
        String.concat "\r\n"
          [
            "From: sender@example.com";
            "To: someone@example.com";
            "Subject: built in OCaml";
            "Message-ID: <ocaml-cloudflare-eio-bindings-check@example.com>";
            "Content-Type: text/plain";
            "";
            "Hello from Eio.";
          ]
      in
      let r =
        Cloudflare_worker_eio_bindings.Send_email.send_message
          (Cloudflare_worker_bindings.Send_email.of_env env "SEND")
          (Cloudflare_email_message.make ~from:"sender@example.com"
             ~to_:"someone@example.com" raw)
      in
      W.Response.text
        (Printf.sprintf "send_message: message id %s\n"
           (if r.message_id = "" then "empty" else "present"))
  | "/gen" ->
      let h = Cloudflare_worker_bindings.Hyperdrive.of_env env "HYPERDRIVE" in
      let hello = Cloudflare_worker_bindings.Hello_world.of_env env "HELLO" in
      Cloudflare_worker_eio_bindings.Hello_world.set hello "hi from Eio";
      let r = Cloudflare_worker_eio_bindings.Hello_world.get hello in
      W.Response.text
        (Printf.sprintf "hyperdrive: %s@%s/%s; hello world: get after set: %S\n"
           (Cloudflare_worker_bindings.Hyperdrive.user h)
           (Cloudflare_worker_bindings.Hyperdrive.host h)
           (Cloudflare_worker_bindings.Hyperdrive.database h)
           r.value)
  | "/ratelimit" ->
      let rl = Cloudflare_worker.Rate_limit.of_env env "LIMITER" in
      let results =
        List.map
          (fun _ ->
            Cloudflare_worker_eio_bindings.Rate_limit.limit rl (q "key"))
          [ 1; 2; 3; 4; 5 ]
      in
      W.Response.text
        (Printf.sprintf "rate limit: %s\n"
           (String.concat " " (List.map string_of_bool results)))
  | _ -> W.Response.text ~status:404 "not found\n"

let () = W.run ~fetch ()
