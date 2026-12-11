(* HTMLRewriter: GET / rewrites a fixed document with every kind of
   handler; /fail has a handler that raises. *)
open Lwt.Syntax
module W = Cloudflare_worker
open Cloudflare_html_rewriter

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
      if Text_chunk.text t <> "" then Text_chunk.replace t (Text "New <title>");
      Lwt.return_unit)
  |> on "script" ~element:(fun e ->
      Element.remove e;
      Lwt.return_unit)
  |> on "a[href^='http:']" ~element:(fun a ->
      Element.set_attribute a "rel" "nofollow";
      Lwt.return_unit)
  |> on "a#first" ~element:(fun a ->
      first_attrs :=
        String.concat " "
          (List.map (fun (k, v) -> k ^ "=" ^ v) (Element.attributes a));
      Lwt.return_unit)
  |> on "a" ~element:(fun a ->
      Element.on_end_tag a (fun e ->
          End_tag.after e (Html "<sup>&#8599;</sup>");
          Lwt.return_unit);
      Lwt.return_unit)
  |> on "img:not([alt])" ~element:(fun i ->
      Element.set_attribute i "alt"
        ("image " ^ Option.value (Element.attribute i "src") ~default:"?");
      Lwt.return_unit)
  |> on "p.intro" ~element:(fun p ->
      Element.set_tag_name p "section";
      Lwt.return_unit)
  |> on "b" ~element:(fun b ->
      Element.remove_and_keep_content b;
      Lwt.return_unit)
  |> on "h1" ~element:(fun h ->
      Element.before h (Text "<escaped> & ");
      Element.prepend h (Html "<span>");
      Element.append h (Html "</span>");
      Lwt.return_unit)
  |> on "#slot" ~element:(fun d ->
      (* waits: the rewriter suspends the stream meanwhile *)
      let* () = Js_of_ocaml_lwt.Lwt_js.sleep 0.05 in
      Element.set_inner_content d (Html "<em>after a wait</em>");
      Element.append d
        (Stream
           {
             stream = Cloudflare_stream.of_string " <i>streamed</i>";
             html = true;
           });
      Lwt.return_unit)
  |> on_document
       ~doctype:(fun d ->
         doctype := Option.value (Doctype.name d) ~default:"?";
         Lwt.return_unit)
       ~comments:(fun c ->
         if
           String.length (Comment.text c) >= 7
           && String.sub (Comment.text c) 0 7 = " secret"
         then Comment.remove c;
         Lwt.return_unit)
       ~text:(fun _ ->
         incr chunks;
         Lwt.return_unit)
       ~end_:(fun e ->
         Document_end.append e
           (Html
              (Printf.sprintf
                 "<!-- doctype %s, %d text chunks, first link: %s -->\n"
                 !doctype !chunks !first_attrs));
         Lwt.return_unit)

let fetch req _env _ctx =
  let source =
    W.Response.make
      ~headers:[ ("Content-Type", "text/html; charset=utf-8") ]
      page
  in
  match W.Request.path req with
  | "/" -> Lwt.return (transform (rewrite ()) source)
  | "/fail" ->
      Lwt.return
        (transform
           (on "h1" ~element:(fun _ -> failwith "handler failed") (create ()))
           source)
  | "/bad-selector" -> (
      match on "a[" ~element:(fun _ -> Lwt.return_unit) (create ()) with
      | _ -> Lwt.return (W.Response.text "accepted\n")
      | exception Cloudflare_lwt.Error (Runtime m) ->
          Lwt.return (W.Response.text ("rejected: " ^ m ^ "\n")))
  | _ -> Lwt.return (W.Response.text ~status:404 "not found\n")

let () = W.run ~fetch ()
