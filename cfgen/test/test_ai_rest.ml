(* The REST request of a Workers AI call (no network). *)
let () =
  let ai = Ai_rest.v ~auth:(Cloudflare_runtime.Token "TOKEN") ~account_id:"0123abcd" () in
  let m = Cloudflare_ai.Text_generation.model "@cf/meta/llama-3.1-8b-instruct" in
  let r =
    Cloudflare_runtime.to_http ~auth:(Cloudflare_runtime.Token "TOKEN")
      (Ai_rest.model_op ai m
         (Cloudflare_ai.Text_generation.input ~max_tokens:16 [ { role = "user"; content = "Hi" } ]))
  in
  Printf.printf "%s %s\n%s\n" r.meth r.url (Option.value r.body ~default:"(no body)");
  let e = Cloudflare_ai.Embeddings.model "@cf/baai/bge-small-en-v1.5" in
  let r = Cloudflare_runtime.to_http ~auth:(Cloudflare_runtime.Token "TOKEN") (Ai_rest.model_op ai e [ "a"; "b" ]) in
  Printf.printf "%s %s\n%s\n" r.meth r.url (Option.value r.body ~default:"(no body)");
  (* A response as documented for the model. *)
  match
    Cloudflare_runtime.of_http
      (Ai_rest.model_op ai m (Cloudflare_ai.Text_generation.input []))
      ~status:200
      {|{"result":{"response":"Paris","usage":{"prompt_tokens":20,"completion_tokens":2,"total_tokens":22}},"success":true,"errors":[],"messages":[]}|}
  with
  | Ok o -> Printf.printf "decoded: %S, %s\n" o.response (match o.usage with Some u -> Printf.sprintf "%.0f tokens" u.total_tokens | None -> "no usage")
  | Error e -> Format.printf "error: %a\n" Cloudflare_runtime.pp_error e
