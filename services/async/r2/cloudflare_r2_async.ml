module Rt = Cloudflare_runtime
open Async_kernel
include Cloudflare_services_rest.R2.Make (Cloudflare_async.Runner)

let get_stream t key =
  Deferred.map
    (Monitor.try_with ~extract_exn:true (fun () ->
         Cloudflare_async.download (client t) (get_op t key)))
    ~f:(function
      | Ok (d : Cloudflare_async.download) ->
          Some (info_of_headers key d.headers, d)
      | Error (Rt.Error (Rt.Api { status = 404; errors; _ }))
        when not (Cloudflare_services_rest.Common.is_missing_container errors)
        ->
          None
      | Error e -> raise e)

let put_stream ?content_type ?length t key chunks =
  Deferred.map ~f:ignore
    (Cloudflare_async.upload ?content_type ?length (client t) chunks
       (put_op t key))
