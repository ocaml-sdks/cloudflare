module Rt = Cloudflare_runtime
module Api = Cloudflare_api_d1

let json_of_param : Cloudflare_d1.param -> Jsont.json = function
  | Null -> Jsont.Json.null ()
  | Int i -> Jsont.Json.number (float i)
  | Float f -> Jsont.Json.number f
  | Text s -> Jsont.Json.string s
  | Bool b -> Jsont.Json.number (if b then 1. else 0.)

let single (sql, params) = { Api.Single_query.sql; params = Some (List.map json_of_param params) }

(* One statement result: rows decoded with [row]. *)
let statement_jsont row =
  Jsont.Object.map ~kind:"D1 result" (fun results meta -> (results, meta))
  |> Jsont.Object.mem "results" (Jsont.list row) ~dec_absent:[] ~enc:fst
  |> Jsont.Object.mem "meta" Cloudflare_d1.meta_jsont ~enc:snd
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

module type S = D1_intf.S

module Make (R : Rt.RUNNER) = struct
  module Io = R.Io
  include Common.Make (R)

  type client = R.client
  type t = { account_id : string; database_id : string; client : R.client }

  let v ~account_id ~database_id client = { account_id; database_id; client }
  let client t = t.client
  let account_id t = t.account_id
  let database_id t = t.database_id
  let exec t op = run t.client op

  let body_op t body row =
    let op = Api.query ~account_id:t.account_id ~database_id:t.database_id ~body () in
    { op with response = Rt.Json (Rt.result_jsont (Jsont.list (statement_jsont row))) }

  let query_op ?(params = []) t row sql = body_op t (Api.Batch_query.Single_query (single (sql, params))) row

  let batch_op t stmts =
    body_op t (Api.Batch_query.Batch_query_multiple_queries { batch = List.map single stmts }) Jsont.ignore

  let one ?params t row sql =
    let* results = exec t (query_op ?params t row sql) in
    match results with
    | [ r ] -> Io.return r
    | l -> Io.fail (Failure (Printf.sprintf "D1: %d results for one statement" (List.length l)))

  let all ?params t row sql = Io.map fst (one ?params t row sql)
  let first ?params t row sql = Io.map (fun (rows, _) -> match rows with r :: _ -> Some r | [] -> None) (one ?params t row sql)
  let run ?params t sql = Io.map snd (one ?params t Jsont.ignore sql)

  let batch t stmts = Io.map (List.map snd) (exec t (batch_op t stmts))
end
