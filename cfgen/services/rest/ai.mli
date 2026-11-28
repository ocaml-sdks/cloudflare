(** Workers AI over the REST API ([POST /accounts/{account_id}/ai/run/{model}];
    API token with "Workers AI Read"), for any runner. *)

module type S = Ai_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
