(* Shared by the functors. *)
module Rt = Cloudflare_runtime

module Make (R : Rt.RUNNER) = struct
  let ( let* ) = R.Io.bind

  let run client op =
    R.Io.bind (R.run client op) (function Ok v -> R.Io.return v | Error e -> R.Io.fail (Rt.Error e))

  (* A 404 is [None], unless Cloudflare reports a missing container resource
     (e.g. KV namespace 10013 or R2 bucket 10006). *)
  let is_missing_container errors =
    List.exists (fun (m : Rt.message) -> m.code = 10013 || m.code = 10006) errors

  let run_opt client op =
    R.Io.bind (R.run client op) (function
      | Ok v -> R.Io.return (Some v)
      | Error (Rt.Api { status = 404; errors; _ }) when not (is_missing_container errors) -> R.Io.return None
      | Error e -> R.Io.fail (Rt.Error e))

  (* [f ()], with its exceptions as failures. *)
  let guard f = match f () with v -> R.Io.return v | exception e -> R.Io.fail e
end
