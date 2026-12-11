include Cloudflare_services_rest.Ai.Make (Cloudflare_lwt.Runner)

let stream_text t model input =
  Lwt.bind
    (Lwt.wrap (fun () ->
         text_op t model (Cloudflare_ai.Text_stream.input input)))
    (fun op ->
      Lwt.map
        (fun (d : Cloudflare_lwt.download) ->
          let p = Cloudflare_ai.Text_stream.parser () in
          let pending = ref [] in
          let finished = ref false in
          let rec next () =
            match !pending with
            | x :: xs ->
                pending := xs;
                Lwt.return (Some x)
            | [] when !finished -> Lwt.return None
            | [] ->
                Lwt.bind (Lwt_stream.get d.body) (function
                  | Some chunk ->
                      pending := Cloudflare_ai.Text_stream.feed p chunk;
                      next ()
                  | None ->
                      finished := true;
                      pending := Cloudflare_ai.Text_stream.finish p;
                      next ())
          in
          (Lwt_stream.from next, d.close))
        (Cloudflare_lwt.download (client t) op))
