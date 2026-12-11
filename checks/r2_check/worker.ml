(* /      the R2 scenario through the binding (Env.bucket), plus custom metadata
   /rest?account=ID&bucket=NAME (with "Authorization: Bearer ...")
          the same scenario through the REST API *)
open Cloudflare_worker
module Binding_check = Check.Make (Cloudflare_worker.R2)
module Rest_check = Check.Make (Cloudflare_r2_lwt)

let fetch req env _ctx =
  match Request.path req with
  | "/rest" -> (
      match
        ( Request.query req "account",
          Request.query req "bucket",
          Request.header req "authorization" )
      with
      | Some account_id, Some bucket, Some a
        when String.starts_with ~prefix:"Bearer " a ->
          let auth =
            Cloudflare_runtime.Token (String.sub a 7 (String.length a - 7))
          in
          Lwt.map Response.text
            (Rest_check.run
               (Cloudflare_r2_lwt.v ~account_id ~bucket
                  (Cloudflare_lwt.Client.make auth)))
      | _ ->
          Lwt.return
            (Response.text ~status:400
               "need ?account=&bucket= and a Bearer token\n"))
  | _ ->
      let b = Env.bucket env in
      let ( let* ) = Lwt.bind in
      let* report = Binding_check.run b in
      let* () =
        Cloudflare_worker.R2.put_with_metadata
          ~custom_metadata:[ ("owner", "ocaml") ]
          b "ocaml-cloudflare-test/meta" "x"
      in
      let* m =
        Cloudflare_worker.R2.custom_metadata b "ocaml-cloudflare-test/meta"
      in
      let* () = Cloudflare_worker.R2.delete b "ocaml-cloudflare-test/meta" in
      Lwt.return
        (Response.text
           (report
           ^ Printf.sprintf "binding only, custom metadata: %s\n"
               (match m with
               | Some l ->
                   String.concat "," (List.map (fun (k, v) -> k ^ "=" ^ v) l)
               | None -> "None")))

let () = run ~fetch ()
