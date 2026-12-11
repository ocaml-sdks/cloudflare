(** Shared by the functors, and by the services with Eio, such as
    [Cloudflare_r2_eio]: not for use elsewhere. *)

module Rt = Cloudflare_runtime

(* A 404 is [None], unless Cloudflare reports a missing container resource
   (KV namespace 10013, R2 bucket 10006) or a request it cannot route
   (10404 "No route for that URI", seen live on 2026-11-29; 7000 and 7003,
   the older codes for it and for "Could not route to ..., perhaps your
   object identifier is invalid?"): those are errors, not absent keys. *)
let is_missing_container errors =
  List.exists
    (fun (m : Rt.message) ->
      List.mem m.code [ 10013; 10006; 10404; 7000; 7003 ])
    errors

module Make (R : Rt.RUNNER) = struct
  let ( let* ) = R.Io.bind

  let run client op =
    R.Io.bind (R.run client op) (function
      | Ok v -> R.Io.return v
      | Error e -> R.Io.fail (Rt.Error e))

  let run_opt client op =
    R.Io.bind (R.run client op) (function
      | Ok v -> R.Io.return (Some v)
      | Error (Rt.Api { status = 404; errors; _ })
        when not (is_missing_container errors) ->
          R.Io.return None
      | Error e -> R.Io.fail (Rt.Error e))

  (* [f ()], with its exceptions as failures. *)
  let guard f =
    match f () with v -> R.Io.return v | exception e -> R.Io.fail e
end
