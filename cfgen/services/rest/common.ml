(* Shared by the functors. *)
module Rt = Cloudflare_runtime

module Make (R : Rt.RUNNER) = struct
  let ( let* ) = R.Io.bind

  let run ?base_url ~auth client op =
    R.Io.bind (R.run ?base_url ~auth client op) (function Ok v -> R.Io.return v | Error e -> R.Io.fail (Rt.Error e))

  (* A 404 is [None]. *)
  let run_opt ?base_url ~auth client op =
    R.Io.bind (R.run ?base_url ~auth client op) (function
      | Ok v -> R.Io.return (Some v)
      | Error (Rt.Api { status = 404; _ }) -> R.Io.return None
      | Error e -> R.Io.fail (Rt.Error e))

  (* [f ()], with its exceptions as failures. *)
  let guard f = match f () with v -> R.Io.return v | exception e -> R.Io.fail e
end
