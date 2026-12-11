(* Shared by live_eio and live_async (no I/O library). *)
module R = Cloudflare_runtime
module Dns = Cloudflare_api_dns.Records

let token var file =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") (".config/cloudflare/" ^ file))
      (Sys.getenv_opt var)
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let describe (r : Dns.Dns_record_response.t) =
  let kind =
    match r.type_ with
    | A _ -> "A"
    | AAAA _ -> "AAAA"
    | CNAME _ -> "CNAME"
    | MX _ -> "MX"
    | TXT _ -> "TXT"
    | _ -> "other"
  in
  Printf.sprintf "%-6s %s" kind r.name

let bad_hosts =
  [ "expired.badssl.com"; "wrong.host.badssl.com"; "self-signed.badssl.com" ]

let tls_outcome_of = function
  | Error (R.Transport msg) -> "rejected: " ^ msg
  | Error e -> Format.asprintf "NOT REJECTED (got %a)" R.pp_error e
  | Ok _ -> "NOT REJECTED"

let tls_outcome f = tls_outcome_of (try Ok (f ()) with R.Error e -> Error e)

(* The n bytes of a fixed pattern, in 64 KiB chunks. *)
let chunk = 65536

let generator n =
  let pos = ref 0 in
  fun () ->
    if !pos >= n then None
    else
      let len = min chunk (n - !pos) in
      let start = !pos in
      pos := !pos + len;
      Some (String.init len (fun i -> Char.chr ((start + i) mod 251)))

(* Bytes, chunks and Adler-32 of what was received. *)
let start = (0, 0, (1, 0))

let add (bytes, chunks, (a, b)) s =
  let a = ref a and b = ref b in
  String.iter
    (fun c ->
      a := (!a + Char.code c) mod 65521;
      b := (!b + !a) mod 65521)
    s;
  (bytes + String.length s, chunks + 1, (!a, !b))

let gen_sum n =
  let g = generator n in
  let rec loop acc =
    match g () with Some s -> loop (add acc s) | None -> acc
  in
  let _, _, sum = loop start in
  sum

let verdict ~n ~expected (bytes, chunks, sum) =
  Printf.sprintf "%d bytes in %d chunks, %s" bytes chunks
    (if bytes = n && sum = expected then "OK" else "MISMATCH")

let peak_kib () =
  try
    In_channel.with_open_text "/proc/self/status" (fun ic ->
        let rec loop () =
          match In_channel.input_line ic with
          | Some l when String.starts_with ~prefix:"VmHWM:" l ->
              Scanf.sscanf l "VmHWM: %d kB" Fun.id
          | Some _ -> loop ()
          | None -> 0
        in
        loop ())
  with _ -> 0
