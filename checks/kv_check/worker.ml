(* The KV check Worker, on Cloudflare_worker.
   /             the KV scenario through the binding (Env.kv)
   /rest?account=ID&namespace=ID (with "Authorization: Bearer ...")
                 the same scenario through the REST API
   /hello        a variable (Env.greeting)
   /json         a JSON response
   /boom         an uncaught exception (500)
   /later        work finished after the response (waitUntil)
   /scheduled-result  what the last scheduled run (cron) wrote *)

open Cloudflare_worker
module Binding_check = Check.Make (Cloudflare_worker.Kv)
module Rest_check = Check.Make (Cloudflare_kv_lwt)

type info = { greeting : string; path : string }

let info_jsont =
  Jsont.Object.map (fun greeting path -> { greeting; path })
  |> Jsont.Object.mem "greeting" Jsont.string ~enc:(fun i -> i.greeting)
  |> Jsont.Object.mem "path" Jsont.string ~enc:(fun i -> i.path)
  |> Jsont.Object.finish

let fetch req env ctx =
  let kv = Env.kv env in
  match Request.path req with
  | "/rest" -> (
      match
        ( Request.query req "account",
          Request.query req "namespace",
          Request.header req "authorization" )
      with
      | Some account_id, Some namespace_id, Some a
        when String.starts_with ~prefix:"Bearer " a ->
          let auth =
            Cloudflare_runtime.Token (String.sub a 7 (String.length a - 7))
          in
          Lwt.map Response.text
            (Rest_check.run
               (Cloudflare_kv_lwt.v ~account_id ~namespace_id
                  (Cloudflare_lwt.Client.make auth)))
      | _ ->
          Lwt.return
            (Response.text ~status:400
               "need ?account=&namespace= and a Bearer token\n"))
  | "/hello" -> Lwt.return (Response.text (Env.greeting env ^ "\n"))
  | "/json" ->
      Lwt.return
        (Response.json info_jsont
           { greeting = Env.greeting env; path = Request.path req })
  | "/boom" -> failwith "boom"
  | "/later" ->
      wait_until ctx
        (Cloudflare_worker.Kv.put kv "ocaml-cloudflare-test/later"
           "written after the response");
      Lwt.return
        (Response.text "response sent; the write continues in waitUntil\n")
  | "/later-result" | "/scheduled-result" ->
      let key =
        if Request.path req = "/later-result" then "ocaml-cloudflare-test/later"
        else "ocaml-cloudflare-test/scheduled"
      in
      Lwt.map
        (fun v -> Response.text (Option.value ~default:"(nothing)" v ^ "\n"))
        (Cloudflare_worker.Kv.get kv key)
  | _ -> Lwt.map Response.text (Binding_check.run kv)

let scheduled (ev : scheduled_event) env _ctx =
  Cloudflare_worker.Kv.put (Env.kv env) "ocaml-cloudflare-test/scheduled"
    (Printf.sprintf "cron %S at %.0f" ev.cron ev.scheduled_time)

let () = run ~fetch ~scheduled ()
