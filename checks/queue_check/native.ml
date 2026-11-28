(* native ACCOUNT_ID QUEUE_ID: the Queues check (check.ml) with Lwt.
   Token from $CLOUDFLARE_API_TOKEN_FILE (needs "Queues: Edit"). *)

module C = Check.Make (Cloudflare_services_lwt.Queues) (struct let sleep = Lwt_unix.sleep end)

let () =
  let q = Cloudflare_services_lwt.Queues.v ~account_id:Sys.argv.(1) ~queue_id:Sys.argv.(2) (Cloudflare_lwt.Client.make (Cloudflare_runtime.Token (Check.token ()))) in
  try Lwt_main.run (C.run q) with Cloudflare_runtime.Error e -> Format.printf "ERROR: %a@." Cloudflare_runtime.pp_error e
