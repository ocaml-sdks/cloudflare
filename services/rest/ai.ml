module Rt = Cloudflare_runtime

(* Model names have slashes ("@cf/meta/llama-3.1-8b-instruct"), kept as
   path separators, and "@", legal in a path, kept as is. Reject empty,
   "." and ".." segments to prevent path traversal. *)
let model_path model =
  let segs = String.split_on_char '/' model in
  List.iter
    (fun seg ->
      if seg = "" || seg = "." || seg = ".." then
        invalid_arg
          (Printf.sprintf "Cloudflare_ai: invalid model name %S" model))
    segs;
  String.concat "/"
    (List.map
       (fun seg ->
         String.concat "@"
           (List.map Rt.path_segment (String.split_on_char '@' seg)))
       segs)

module type S = Ai_intf.S

module Make (R : Rt.RUNNER) = struct
  module Io = R.Io
  include Common.Make (R)

  type client = R.client
  type t = { account_id : string; client : R.client }

  let v ~account_id client = { account_id; client }

  let path t model =
    "/accounts/" ^ Rt.path_segment t.account_id ^ "/ai/run/" ^ model_path model

  let op t model body response =
    Rt.make ~meth:`POST ~path:(path t model) ~body ~response ()

  let run_op t op = run t.client op

  let model_op t (m : _ Cloudflare_ai.Model.t) x =
    op t
      (Cloudflare_ai.Model.name m)
      (Json_body (Cloudflare_ai.Model.input m, x))
      (Json (Rt.result_jsont (Cloudflare_ai.Model.output m)))

  let text_op t model input = op t model (Json_body (Jsont.json, input)) Text

  let json_op t model input =
    op t model
      (Json_body (Jsont.json, input))
      (Json (Rt.result_jsont Jsont.json))

  let client t = t.client
  let account_id t = t.account_id

  let run t m x =
    let* op = guard (fun () -> model_op t m x) in
    run_op t op

  let run_json t model input =
    let* op = guard (fun () -> json_op t model input) in
    run_op t op

  let run_bytes t model input =
    let* op = guard (fun () -> text_op t model input) in
    run_op t op
end
