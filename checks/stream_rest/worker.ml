(* GET /?account=ID&bucket=NAME&mb=N with "Authorization: Bearer ...": the
   streaming check with the fetch backend. *)
open Cloudflare_worker

let fetch req _env _ctx =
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
      let mb =
        Option.fold ~none:8 ~some:int_of_string (Request.query req "mb")
      in
      let b =
        Cloudflare_r2_lwt.v ~account_id ~bucket
          (Cloudflare_lwt.Client.make auth)
      in
      let ( let* ) = Lwt.bind in
      let* r1 = Check.run ~mb ~with_length:true b in
      let* r2 = Check.run ~mb ~with_length:false b in
      Lwt.return (Response.text (r1 ^ r2))
  | _ ->
      Lwt.return
        (Response.text ~status:400 "need ?account=&bucket= and a Bearer token\n")

let () = run ~fetch ()
