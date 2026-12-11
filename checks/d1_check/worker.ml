(* /     the D1 scenario through the binding (Env.db)
   /rest?account=ID&database=ID (with "Authorization: Bearer ...")
         the same scenario through the REST API *)
open Cloudflare_worker
module Binding_check = Check.Make (Cloudflare_worker.D1)
module Rest_check = Check.Make (Cloudflare_d1_lwt)

let fetch req env _ctx =
  match Request.path req with
  | "/rest" -> (
      match
        ( Request.query req "account",
          Request.query req "database",
          Request.header req "authorization" )
      with
      | Some account_id, Some database_id, Some a
        when String.starts_with ~prefix:"Bearer " a ->
          let auth =
            Cloudflare_runtime.Token (String.sub a 7 (String.length a - 7))
          in
          Lwt.map Response.text
            (Rest_check.run
               (Cloudflare_d1_lwt.v ~account_id ~database_id
                  (Cloudflare_lwt.Client.make auth)))
      | _ ->
          Lwt.return
            (Response.text ~status:400
               "need ?account=&database= and a Bearer token\n"))
  | _ -> Lwt.map Response.text (Binding_check.run (Env.db env))

let () = run ~fetch ()
