(* The README's quick start (Worker), type-checked by dune build. *)
module Env = struct let kv env = Kv_binding.of_env env "KV" end
let () =
  Cloudflare_worker.run
    ~fetch:(fun req env _ctx ->
      let open Lwt.Syntax in
      let+ v = Kv_binding.get (Env.kv env) (Cloudflare_worker.Request.path req) in
      Cloudflare_worker.Response.text (Option.value v ~default:"not found"))
    ()
