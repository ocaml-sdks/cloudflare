(* The REST request of a Workers AI call (no network). *)
let () =
  let ai =
    Cloudflare_ai_lwt.v ~account_id:"0123abcd"
      (Cloudflare_lwt.Client.make (Cloudflare_runtime.Token "TOKEN"))
  in
  let m =
    Cloudflare_ai.Text_generation.model "@cf/meta/llama-3.1-8b-instruct"
  in
  let r =
    Cloudflare_runtime.to_http ~auth:(Cloudflare_runtime.Token "TOKEN")
      (Cloudflare_ai_lwt.model_op ai m
         (Cloudflare_ai.Text_generation.input ~max_tokens:16
            [ { role = "user"; content = "Hi" } ]))
  in
  Printf.printf "%s %s\n%s\n" r.meth r.url
    (Option.value r.body ~default:"(no body)");
  let e = Cloudflare_ai.Embeddings.model "@cf/baai/bge-small-en-v1.5" in
  let r =
    Cloudflare_runtime.to_http ~auth:(Cloudflare_runtime.Token "TOKEN")
      (Cloudflare_ai_lwt.model_op ai e [ "a"; "b" ])
  in
  Printf.printf "%s %s\n%s\n" r.meth r.url
    (Option.value r.body ~default:"(no body)");
  (* A response as documented for the model. *)
  let decode body =
    match
      Cloudflare_runtime.of_http
        (Cloudflare_ai_lwt.model_op ai m
           (Cloudflare_ai.Text_generation.input []))
        ~status:200 body
    with
    | Ok (o : Cloudflare_ai.Text_generation.output) ->
        Printf.printf "decoded: %S, %s\n" o.response
          (match o.usage with
          | Some u -> Printf.sprintf "%.0f tokens" u.total_tokens
          | None -> "no usage")
    | Error e -> Format.printf "error: %a\n" Cloudflare_runtime.pp_error e
  in
  (* OpenAI's chat completion format, as returned by newer models. *)
  decode
    {|{"result":{"object":"chat.completion","choices":[{"index":0,"message":{"role":"assistant","content":"Paris","refusal":null}}],"usage":{"prompt_tokens":25,"completion_tokens":2,"total_tokens":27}},"success":true,"errors":[],"messages":[]}|};
  match
    Cloudflare_runtime.of_http
      (Cloudflare_ai_lwt.model_op ai m (Cloudflare_ai.Text_generation.input []))
      ~status:200
      {|{"result":{"response":"Paris","usage":{"prompt_tokens":20,"completion_tokens":2,"total_tokens":22}},"success":true,"errors":[],"messages":[]}|}
  with
  | Ok o ->
      Printf.printf "decoded: %S, %s\n" o.response
        (match o.usage with
        | Some u -> Printf.sprintf "%.0f tokens" u.total_tokens
        | None -> "no usage")
  | Error e -> Format.printf "error: %a\n" Cloudflare_runtime.pp_error e

(* Streamed text: server-sent events split anywhere, in both formats. *)
let () =
  let p = Cloudflare_ai.Text_stream.parser () in
  let chunks =
    [
      "data: {\"response\":\"Hel\"}\n\nda";
      "ta: {\"response\":\"lo\"}\r\n\r\n";
      "data: {\"choices\":[{\"delta\":{\"content\":\", world\"}}]}\n";
      "\n: a comment\n\ndata: [DONE]\n\n";
    ]
  in
  let texts = List.concat_map (Cloudflare_ai.Text_stream.feed p) chunks in
  Printf.printf "stream: %s\n"
    (String.concat " | " (List.map (Printf.sprintf "%S") texts));
  Printf.printf "stream input: %s\n"
    (Result.get_ok
       (Jsont_bytesrw.encode_string Jsont.json
          (Cloudflare_ai.Text_stream.input
             (Cloudflare_ai.Text_generation.input
                [ { role = "user"; content = "Hi" } ]))))
