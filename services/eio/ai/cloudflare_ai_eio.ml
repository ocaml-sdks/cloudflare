include Cloudflare_services_rest.Ai.Make (Cloudflare_eio.Runner)

let stream_text t model input f =
  let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
  Cloudflare_eio.download (client t) op (fun d ->
      let p = Cloudflare_ai.Text_stream.parser () in
      let buf = Cstruct.create 65536 in
      let rec loop () =
        match Eio.Flow.single_read d.body buf with
        | n ->
            List.iter f
              (Cloudflare_ai.Text_stream.feed p (Cstruct.to_string ~len:n buf));
            loop ()
        | exception End_of_file ->
            List.iter f (Cloudflare_ai.Text_stream.finish p)
      in
      loop ())
