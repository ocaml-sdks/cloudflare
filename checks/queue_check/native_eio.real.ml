(* native_eio ACCOUNT_ID QUEUE_ID: the Queues check (check.ml) with Eio. *)

let () =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let module C =
    Check.Make
      (Cloudflare_queues_eio)
      (struct
        let sleep d = Eio.Time.sleep (Eio.Stdenv.clock env) d
      end) in
  let client =
    Cloudflare_eio.make ~sw ~net:(Eio.Stdenv.net env)
      ~clock:(Eio.Stdenv.clock env) ()
  in
  let q =
    Cloudflare_queues_eio.v ~account_id:Sys.argv.(1) ~queue_id:Sys.argv.(2)
      (Cloudflare_eio.Client.make
         (Cloudflare_runtime.Token (Check.token ()))
         client)
  in
  try C.run q
  with Cloudflare_runtime.Error e ->
    Format.printf "ERROR: %a@." Cloudflare_runtime.pp_error e
