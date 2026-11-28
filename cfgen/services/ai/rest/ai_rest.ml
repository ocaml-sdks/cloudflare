module R = Cloudflare_runtime

type t = { base_url : string option; auth : R.auth; account_id : string }

let v ?base_url ~auth ~account_id () = { base_url; auth; account_id }

(* Model names have slashes ("@cf/meta/llama-3.1-8b-instruct"), kept as
   path separators, and "@", legal in a path, kept as is. *)
let model_path model =
  String.concat "/"
    (List.map
       (fun seg -> String.concat "@" (List.map R.path_segment (String.split_on_char '@' seg)))
       (String.split_on_char '/' model))

let path t model = "/accounts/" ^ R.path_segment t.account_id ^ "/ai/run/" ^ model_path model
let op t model body response = R.make ~meth:`POST ~path:(path t model) ~body ~response ()

let run_op t op = Cloudflare_lwt.run ?base_url:t.base_url ~auth:t.auth op

let model_op t (m : _ Cloudflare_ai.Model.t) x =
  op t (Cloudflare_ai.Model.name m)
    (Json_body (Cloudflare_ai.Model.input m, x))
    (Json (R.result_jsont (Cloudflare_ai.Model.output m)))

let run t m x = run_op t (model_op t m x)

let run_json t model input = run_op t (op t model (Json_body (Jsont.json, input)) (Json (R.result_jsont Jsont.json)))
let run_bytes t model input = run_op t (op t model (Json_body (Jsont.json, input)) Text)
