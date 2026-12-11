(* native_async ACCOUNT_ID QUEUE_ID: the Queues check (check.ml) with Async. *)

module C =
  Check.Make
    (Cloudflare_queues_async)
    (struct
      let sleep d = Async_kernel.Clock_ns.after (Core.Time_ns.Span.of_sec d)
    end)

let () =
  let q =
    Cloudflare_queues_async.v ~account_id:Sys.argv.(1) ~queue_id:Sys.argv.(2)
      (Cloudflare_async.Client.make (Cloudflare_runtime.Token (Check.token ())))
  in
  match Async_unix.Thread_safe.block_on_async (fun () -> C.run q) with
  | Ok () -> ()
  | Error e -> (
      match Async_kernel.Monitor.extract_exn e with
      | Cloudflare_runtime.Error e ->
          Format.printf "ERROR: %a@." Cloudflare_runtime.pp_error e
      | e -> raise e)
