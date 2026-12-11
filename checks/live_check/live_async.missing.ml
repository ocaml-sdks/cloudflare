(* Built when Async (cloudflare-api-async, cloudflare-services-async) is not available. *)
let () =
  prerr_endline
    "live_async: built without Async (cloudflare-api-async, \
     cloudflare-services-async)";
  exit 2
