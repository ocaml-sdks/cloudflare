(* Streamed text and binary output (Lwt only: outside Cloudflare_ai.S). *)
open Lwt.Syntax

let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt

let run ~stream_text ~run_bytes ai =
  let buf = Buffer.create 256 in
  let* s, _close =
    stream_text ai "@cf/ibm-granite/granite-4.0-h-micro"
      (Cloudflare_ai.Text_generation.input ~max_tokens:32 ~seed:42
         [
           {
             role = "user";
             content = "Count from one to five, in words, separated by spaces.";
           };
         ])
  in
  let* chunks = Lwt_stream.to_list s in
  line buf "stream_text: %d chunks: %S" (List.length chunks)
    (String.trim (String.concat "" chunks));
  let* audio =
    run_bytes ai "@cf/deepgram/aura-1"
      (Result.get_ok
         (Jsont_bytesrw.decode_string Jsont.json
            {|{"text":"Hello from OCaml."}|}))
  in
  let mp3 =
    String.length audio > 3
    && (String.sub audio 0 3 = "ID3"
       || (Char.code audio.[0] = 0xff && Char.code audio.[1] land 0xe0 = 0xe0))
  in
  line buf "run_bytes (speech): %d bytes, MP3: %b" (String.length audio) mp3;
  Lwt.return (Buffer.contents buf)
