(* native ACCOUNT_ID BUCKET MIB: the streaming check, natively; reports the
   process's peak memory. Token from $CLOUDFLARE_API_TOKEN_FILE (R2 edit). *)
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

let () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  let token =
    String.trim (In_channel.with_open_bin file In_channel.input_all)
  in
  let bucket =
    Cloudflare_r2_lwt.v ~account_id:Sys.argv.(1) ~bucket:Sys.argv.(2)
      (Cloudflare_lwt.Client.make (Cloudflare_runtime.Token token))
  in
  let mb = int_of_string Sys.argv.(3) in
  List.iter
    (fun with_length ->
      print_string (Lwt_main.run (Check.run ~mb ~with_length bucket)))
    [ true; false ];
  Printf.printf "peak memory: %d MiB\n" (peak_kib () / 1024)
