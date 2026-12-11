module Rt = Cloudflare_runtime
module Api = Cloudflare_api_d1

let json_of_param : Cloudflare_d1.param -> Jsont.json = function
  | Null -> Jsont.Json.null ()
  | Int i -> Jsont.Json.number (float i)
  | Float f -> Jsont.Json.number f
  | Text s -> Jsont.Json.string s
  | Bool b -> Jsont.Json.number (if b then 1. else 0.)

let single (sql, params) =
  { Api.Single_query.sql; params = Some (List.map json_of_param params) }

let empty_meta : Cloudflare_d1.meta =
  {
    changes = 0.;
    last_row_id = 0.;
    rows_read = 0.;
    rows_written = 0.;
    duration = 0.;
  }

(* One statement result: rows decoded with [rows_jsont]. *)
let statement_jsont_gen rows_jsont =
  let raw =
    Jsont.Object.map ~kind:"D1 result" (fun success results meta ->
        (success, results, meta))
    |> Jsont.Object.mem "success" (Jsont.option Jsont.bool) ~dec_absent:None
         ~enc_omit:Option.is_none ~enc:(fun (s, _, _) -> s)
    |> Jsont.Object.mem "results" rows_jsont ~dec_absent:[]
         ~enc:(fun (_, r, _) -> r)
    |> Jsont.Object.mem "meta" (Rt.lenient empty_meta Cloudflare_d1.meta_jsont)
         ~dec_absent:empty_meta ~enc:(fun (_, _, m) -> m)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish
  in
  Jsont.map ~kind:"D1 result"
    ~dec:(fun (success, results, meta) ->
      if success = Some false then
        Jsont.Error.msg Jsont.Meta.none "D1 statement failed (success: false)"
      else (results, meta))
    ~enc:(fun (results, meta) -> (Some true, results, meta))
    raw

(* Decode only the first element of a JSON array, skipping the rest. *)
let first_element_list row =
  Jsont.Array.array
    (Jsont.Array.map ~kind:"D1 first row"
       ~dec_empty:(fun () -> [])
       ~dec_skip:(fun i _ -> i > 0)
       ~dec_add:(fun _ v acc -> [ v ] @ acc)
       ~dec_finish:(fun _ _ acc -> acc)
       ~enc:
         {
           enc =
             (fun f acc l ->
               List.fold_left (fun (i, a) v -> (i + 1, f a i v)) (0, acc) l
               |> snd);
         }
       row)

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

  let body_op_gen t body rows_jsont =
    let op =
      Api.query ~account_id:t.account_id ~database_id:t.database_id ~body ()
    in
    {
      op with
      response =
        Rt.Json (Rt.result_jsont (Jsont.list (statement_jsont_gen rows_jsont)));
    }

  let body_op t body row = body_op_gen t body (Rt.lenient [] (Jsont.list row))

  let query_op ?(params = []) t row sql =
    body_op t (Api.Batch_query.Single_query (single (sql, params))) row

  let batch_op t stmts =
    body_op t
      (Api.Batch_query.Multiple_queries { batch = List.map single stmts })
      Jsont.ignore

  let expect_one results =
    match results with
    | [ r ] -> Io.return r
    | l ->
        Io.fail
          (Rt.Error
             (Rt.Unexpected
                {
                  status = 200;
                  reason =
                    Printf.sprintf "D1: %d results for one statement"
                      (List.length l);
                  body = "";
                }))

  let one ?params t row sql =
    let* results = exec t (query_op ?params t row sql) in
    expect_one results

  let all ?params t row sql = Io.map fst (one ?params t row sql)

  let first ?(params = []) t row sql =
    let op =
      body_op_gen t
        (Api.Batch_query.Single_query (single (sql, params)))
        (Rt.lenient [] (first_element_list row))
    in
    let* results = exec t op in
    Io.map
      (fun (rows, _) -> match rows with r :: _ -> Some r | [] -> None)
      (expect_one results)

  let run ?params t sql = Io.map snd (one ?params t Jsont.ignore sql)

  let batch t = function
    | [] -> Io.return []
    | stmts -> Io.map (List.map snd) (exec t (batch_op t stmts))
end
