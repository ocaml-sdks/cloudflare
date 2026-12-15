include Cloudflare_graphql_schema

let path = "/graphql"

let op ?operation_name ?variables ~query data =
  Graphql_select_openapi.Document.op ~path ?operation_name ?variables ~query
    data

let query ?operation_name q =
  Graphql_select_openapi.Query.op ~path ?operation_name q

(* Cloudflare's scalars: uint64 as a JSON number, Date as YYYY-MM-DD,
   Time as RFC 3339. *)
let uint64 = Graphql_select.Scalar.big_int
let date = Graphql_select.Scalar.date
let time = Graphql_select.Scalar.date_time
