(* What cloudflare-gen-env would generate for the bindings that the guides'
   examples use. *)
type t = Cloudflare_worker.env

let kv env = Cloudflare_worker.Kv.of_env env "KV"
let files env = Cloudflare_worker.R2.of_env env "FILES"
let db env = Cloudflare_worker.D1.of_env env "DB"
let events env = Cloudflare_worker.Queues.of_env env "EVENTS"
let ai env = Cloudflare_worker.Ai.of_env env "AI"
let mail env = Cloudflare_worker_bindings.Send_email.of_env env "MAIL"
let limiter env = Cloudflare_worker.Rate_limit.of_env env "LIMITER"
let analytics env = Cloudflare_worker.Analytics_engine.of_env env "ANALYTICS"
let counter env = Cloudflare_durable_object.Namespace.of_env env "COUNTER"
let order env = Cloudflare_worker_bindings.Workflow.of_env env "ORDER"

(* The typed RPC module of a TypeScript Worker bound as CALC. *)
module Calc = struct
  type t = Cloudflare_worker.Service.t

  let service t = t

  let add (_ : t) (_ : float) (_ : float) : float Lwt.t =
    Lwt.fail_with "a stub, for type-checking"
end

let calc env = Cloudflare_worker.Service.of_env env "CALC"
let vectors env = Cloudflare_worker_bindings.Vectorize.of_env env "VECTORS"
let api_key env = Cloudflare_worker_bindings.Secrets_store.of_env env "API_KEY"

let hyperdrive env =
  Cloudflare_worker_bindings.Hyperdrive.of_env env "HYPERDRIVE"
