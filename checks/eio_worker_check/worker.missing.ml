(* Built when js_of_ocaml-eio (eio_js) is not available. *)
let () =
  prerr_endline "worker: built without js_of_ocaml-eio (eio_js)";
  exit 2
