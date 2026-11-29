(* The same demo in a Worker (fetch backend): GET /?zone=NAME. The API
   token is the Worker's secret CLOUDFLARE_API_TOKEN (wrangler secret put
   CLOUDFLARE_API_TOKEN, or a .dev.vars file for wrangler dev), read like
   an environment variable. *)

open Cloudflare_worker

let fetch req env _ctx =
  match Request.query req "zone" with
  | Some zone_name ->
      let client =
        Cloudflare_lwt.Client.from_env ~getenv:(var env)
          ~user_agent:"dns-records-example/1.0" ()
      in
      Lwt.map Response.text (Demo.report ~client ~zone_name ~per_page:2.)
  | None -> Lwt.return (Response.text ~status:400 "need ?zone=\n")

let () = run ~fetch ()
