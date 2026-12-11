module Rt = Cloudflare_runtime
open Async_kernel
include Cloudflare_services_rest.Ai.Make (Cloudflare_async.Runner)

let stream_text t model input =
  let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
  Deferred.map
    (Cloudflare_async.download (client t) op)
    ~f:(fun d ->
      let p = Cloudflare_ai.Text_stream.parser () in
      Pipe.create_reader ~close_on_exception:true (fun writer ->
          Deferred.upon (Pipe.closed writer) (fun () -> Pipe.close_read d.body);
          let rec write_all = function
            | [] -> Deferred.return ()
            | s :: rest ->
                Deferred.bind (Pipe.write_if_open writer s) ~f:(fun () ->
                    write_all rest)
          in
          Deferred.bind
            (Pipe.iter d.body ~f:(fun chunk ->
                 write_all (Cloudflare_ai.Text_stream.feed p chunk)))
            ~f:(fun () ->
              Deferred.bind
                (write_all (Cloudflare_ai.Text_stream.finish p))
                ~f:(fun () ->
                  Deferred.map d.transfer ~f:(function
                    | Ok () -> ()
                    | Error _ when Pipe.is_closed writer -> ()
                    | Error e -> raise (Rt.Error e))))))
