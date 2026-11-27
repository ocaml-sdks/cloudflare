(* Under wasm_of_ocaml and js_of_ocaml: Brr's int conversions. *)
let try_ name f = Printf.printf "%-44s %s\n%!" name (try f () with e -> "EXCEPTION " ^ Printexc.to_string e)
let () =
  Printf.printf "max_int = %d\n" max_int;
  try_ "Jv.to_int (Jv.of_float 5.)" (fun () -> string_of_int (Jv.to_int (Jv.of_float 5.)));
  try_ "Jv.to_int (Jv.of_float 1.8e9)" (fun () -> string_of_int (Jv.to_int (Jv.of_float 1.8e9)));
  try_ "Jv.to_int (JSON.parse \"7\")" (fun () -> string_of_int (Jv.to_int (Jv.call (Jv.get Jv.global "JSON") "parse" [| Jv.of_string "7" |])));
  try_ "Jv.to_float (Jv.of_int 5)" (fun () -> string_of_float (Jv.to_float (Jv.of_int 5)));
  try_ "typeof (Jv.of_int 5)" (fun () -> Jv.to_string (Jv.call (Jv.get Jv.global "String") "call" [| Jv.null; Jv.of_int 5 |]))
