(** The enum [ZoneHttpRequests1dGroupsOrderBy].

    - [`Avg_bytes_ASC]: avg(bytes) ascending
    - [`Avg_bytes_DESC]: avg(bytes) descending
    - [`Avg_edgeRequestBytes_ASC]: avg(edgeRequestBytes) ascending
    - [`Avg_edgeRequestBytes_DESC]: avg(edgeRequestBytes) descending
    - [`Avg_sampleInterval_ASC]: avg(sampleInterval) ascending
    - [`Avg_sampleInterval_DESC]: avg(sampleInterval) descending
    - [`Date_ASC]: date ascending
    - [`Date_DESC]: date descending
    - [`Sum_bytes_ASC]: sum(bytes) ascending
    - [`Sum_bytes_DESC]: sum(bytes) descending
    - [`Sum_cachedBytes_ASC]: sum(cachedBytes) ascending
    - [`Sum_cachedBytes_DESC]: sum(cachedBytes) descending
    - [`Sum_cachedRequests_ASC]: sum(cachedRequests) ascending
    - [`Sum_cachedRequests_DESC]: sum(cachedRequests) descending
    - [`Sum_edgeRequestBytes_ASC]: sum(edgeRequestBytes) ascending
    - [`Sum_edgeRequestBytes_DESC]: sum(edgeRequestBytes) descending
    - [`Sum_encryptedBytes_ASC]: sum(encryptedBytes) ascending
    - [`Sum_encryptedBytes_DESC]: sum(encryptedBytes) descending
    - [`Sum_encryptedRequests_ASC]: sum(encryptedRequests) ascending
    - [`Sum_encryptedRequests_DESC]: sum(encryptedRequests) descending
    - [`Sum_pageViews_ASC]: sum(pageViews) ascending
    - [`Sum_pageViews_DESC]: sum(pageViews) descending
    - [`Sum_requests_ASC]: sum(requests) ascending
    - [`Sum_requests_DESC]: sum(requests) descending
    - [`Sum_threats_ASC]: sum(threats) ascending
    - [`Sum_threats_DESC]: sum(threats) descending
    - [`Uniq_uniques_ASC]: uniq(uniques) ascending
    - [`Uniq_uniques_DESC]: uniq(uniques) descending *)

type t = Types.zone_http_requests1d_groups_order_by

let to_string : t -> string = function
  | `Avg_bytes_ASC -> "avg_bytes_ASC"
  | `Avg_bytes_DESC -> "avg_bytes_DESC"
  | `Avg_edgeRequestBytes_ASC -> "avg_edgeRequestBytes_ASC"
  | `Avg_edgeRequestBytes_DESC -> "avg_edgeRequestBytes_DESC"
  | `Avg_sampleInterval_ASC -> "avg_sampleInterval_ASC"
  | `Avg_sampleInterval_DESC -> "avg_sampleInterval_DESC"
  | `Date_ASC -> "date_ASC"
  | `Date_DESC -> "date_DESC"
  | `Sum_bytes_ASC -> "sum_bytes_ASC"
  | `Sum_bytes_DESC -> "sum_bytes_DESC"
  | `Sum_cachedBytes_ASC -> "sum_cachedBytes_ASC"
  | `Sum_cachedBytes_DESC -> "sum_cachedBytes_DESC"
  | `Sum_cachedRequests_ASC -> "sum_cachedRequests_ASC"
  | `Sum_cachedRequests_DESC -> "sum_cachedRequests_DESC"
  | `Sum_edgeRequestBytes_ASC -> "sum_edgeRequestBytes_ASC"
  | `Sum_edgeRequestBytes_DESC -> "sum_edgeRequestBytes_DESC"
  | `Sum_encryptedBytes_ASC -> "sum_encryptedBytes_ASC"
  | `Sum_encryptedBytes_DESC -> "sum_encryptedBytes_DESC"
  | `Sum_encryptedRequests_ASC -> "sum_encryptedRequests_ASC"
  | `Sum_encryptedRequests_DESC -> "sum_encryptedRequests_DESC"
  | `Sum_pageViews_ASC -> "sum_pageViews_ASC"
  | `Sum_pageViews_DESC -> "sum_pageViews_DESC"
  | `Sum_requests_ASC -> "sum_requests_ASC"
  | `Sum_requests_DESC -> "sum_requests_DESC"
  | `Sum_threats_ASC -> "sum_threats_ASC"
  | `Sum_threats_DESC -> "sum_threats_DESC"
  | `Uniq_uniques_ASC -> "uniq_uniques_ASC"
  | `Uniq_uniques_DESC -> "uniq_uniques_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
  | "avg_bytes_ASC" -> `Avg_bytes_ASC
  | "avg_bytes_DESC" -> `Avg_bytes_DESC
  | "avg_edgeRequestBytes_ASC" -> `Avg_edgeRequestBytes_ASC
  | "avg_edgeRequestBytes_DESC" -> `Avg_edgeRequestBytes_DESC
  | "avg_sampleInterval_ASC" -> `Avg_sampleInterval_ASC
  | "avg_sampleInterval_DESC" -> `Avg_sampleInterval_DESC
  | "date_ASC" -> `Date_ASC
  | "date_DESC" -> `Date_DESC
  | "sum_bytes_ASC" -> `Sum_bytes_ASC
  | "sum_bytes_DESC" -> `Sum_bytes_DESC
  | "sum_cachedBytes_ASC" -> `Sum_cachedBytes_ASC
  | "sum_cachedBytes_DESC" -> `Sum_cachedBytes_DESC
  | "sum_cachedRequests_ASC" -> `Sum_cachedRequests_ASC
  | "sum_cachedRequests_DESC" -> `Sum_cachedRequests_DESC
  | "sum_edgeRequestBytes_ASC" -> `Sum_edgeRequestBytes_ASC
  | "sum_edgeRequestBytes_DESC" -> `Sum_edgeRequestBytes_DESC
  | "sum_encryptedBytes_ASC" -> `Sum_encryptedBytes_ASC
  | "sum_encryptedBytes_DESC" -> `Sum_encryptedBytes_DESC
  | "sum_encryptedRequests_ASC" -> `Sum_encryptedRequests_ASC
  | "sum_encryptedRequests_DESC" -> `Sum_encryptedRequests_DESC
  | "sum_pageViews_ASC" -> `Sum_pageViews_ASC
  | "sum_pageViews_DESC" -> `Sum_pageViews_DESC
  | "sum_requests_ASC" -> `Sum_requests_ASC
  | "sum_requests_DESC" -> `Sum_requests_DESC
  | "sum_threats_ASC" -> `Sum_threats_ASC
  | "sum_threats_DESC" -> `Sum_threats_DESC
  | "uniq_uniques_ASC" -> `Uniq_uniques_ASC
  | "uniq_uniques_DESC" -> `Uniq_uniques_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"ZoneHttpRequests1dGroupsOrderBy" ~dec:of_string
         ~enc:to_string Jsont.string))
