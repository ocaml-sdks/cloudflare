(* /ai                    the Workers AI scenario through the binding (billed)
   /ai-rest?account=ID    the same through REST, with the request's
                          Authorization header (billed)
   /analytics             Analytics Engine: write data points
   /ratelimit?key=K       rate limiting: 5 calls against a limit of 3 *)
open Lwt.Syntax
module W = Cloudflare_worker
module Binding_check = Check.Make (Cloudflare_worker.Ai)
module Rest_check = Check.Make (Cloudflare_ai_lwt)

let fetch req env _ctx =
  match W.Request.path req with
  | "/ai" ->
      let* a = Binding_check.run (Env.ai env) in
      let+ b =
        Extras.run ~stream_text:Cloudflare_worker.Ai.stream_text
          ~run_bytes:Cloudflare_worker.Ai.run_bytes (Env.ai env)
      in
      W.Response.text (a ^ b)
  | "/ai-rest" -> (
      match
        (W.Request.header req "Authorization", W.Request.query req "account")
      with
      | Some h, Some account_id when String.starts_with ~prefix:"Bearer " h ->
          let token = String.sub h 7 (String.length h - 7) in
          let ai =
            Cloudflare_ai_lwt.v ~account_id
              (Cloudflare_lwt.Client.make (Cloudflare_runtime.Token token))
          in
          let* a = Rest_check.run ai in
          let+ b =
            Extras.run ~stream_text:Cloudflare_ai_lwt.stream_text
              ~run_bytes:Cloudflare_ai_lwt.run_bytes ai
          in
          W.Response.text (a ^ b)
      | _ ->
          Lwt.return
            (W.Response.text ~status:400
               "Authorization: Bearer TOKEN and ?account=ID required\n"))
  | "/analytics" ->
      let ds = Env.events env in
      Cloudflare_worker.Analytics_engine.write_data_point ds
        ~indexes:[ "ocaml" ] ~blobs:[ "/analytics"; "GET" ] ~doubles:[ 1.; 2.5 ];
      Cloudflare_worker.Analytics_engine.write_data_point ds;
      let invalid =
        match
          Cloudflare_worker.Analytics_engine.write_data_point ds
            ~indexes:[ "a"; "b" ]
        with
        | () -> "accepted"
        | exception Cloudflare_lwt.Error (Runtime msg) -> "rejected: " ^ msg
      in
      Lwt.return
        (W.Response.text
           (Printf.sprintf "wrote 2 data points; two indexes: %s\n" invalid))
  | "/ratelimit" ->
      let rl = Env.limiter env in
      let key = Option.value (W.Request.query req "key") ~default:"k" in
      let+ results =
        Lwt_list.map_s
          (fun _ -> Cloudflare_worker.Rate_limit.limit rl key)
          [ 1; 2; 3; 4; 5 ]
      in
      W.Response.text
        (Printf.sprintf "limit 3: [%s]\n"
           (String.concat "; " (List.map string_of_bool results)))
  | _ -> Lwt.return (W.Response.text ~status:404 "not found\n")

let () = W.run ~fetch ()
