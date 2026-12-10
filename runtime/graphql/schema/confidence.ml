(** The object type [Confidence]. *)

open Graphql_select

type t = Types.confidence

(** Estimated value of this metric *)
let estimate : (float, t) Selection.t =
  Field.scalar "estimate" "float64" Field.(non_null named) Jsont.number

(** True if the confidence interval is valid, i.e. there is enough samples at
    low enough sample interval *)
let is_valid : (bool, t) Selection.t =
  Field.scalar "isValid" "bool" Field.(non_null named) Jsont.bool

(** Lower bound of confidence interval *)
let lower : (float, t) Selection.t =
  Field.scalar "lower" "float64" Field.(non_null named) Jsont.number

(** Number of samples that contributed to the estimate *)
let sample_size : (int64, t) Selection.t =
  Field.scalar "sampleSize" "int64" Field.(non_null named) Scalar.int

(** Upper bound of confidence interval *)
let upper : (float, t) Selection.t =
  Field.scalar "upper" "float64" Field.(non_null named) Jsont.number
