(* Links cstruct, whose primitives only have JS implementations. With
   wasm_of_ocaml's separate compilation (dev builds), instantiating
   cstruct's module fails with a LinkError, which must be reported (the
   Worker fails to start with that error), not leave the Worker hanging. *)
let () =
  Cloudflare_worker.run
    ~fetch:(fun _ _ _ ->
      Lwt.return
        (Cloudflare_worker.Response.text
           (string_of_int (Cstruct.length (Cstruct.create 8)))))
    ()
