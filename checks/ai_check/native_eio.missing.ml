(* Built when Eio (cloudflare-api-eio, cloudflare-services-eio, eio_main) is not available. *)
let () =
  prerr_endline
    "native_eio: built without Eio (cloudflare-api-eio, \
     cloudflare-services-eio, eio_main)";
  exit 2
