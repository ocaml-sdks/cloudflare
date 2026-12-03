(* Evaluated before the guides' examples: a dummy token, so that
   [Sys.getenv "CLOUDFLARE_API_TOKEN"] works. No request is sent. *)
let () = Unix.putenv "CLOUDFLARE_API_TOKEN" "unused"
