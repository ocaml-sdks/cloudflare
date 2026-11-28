# Integers from JavaScript under wasm_of_ocaml (2026-11-27)

Under wasm_of_ocaml, OCaml integers are 31 bits (`max_int` = 2^30 − 1).
Brr's `Jv.to_int` is `%identity`: on a JS number above `max_int` (a
timestamp in milliseconds, a size, an ID), it yields an invalid value that
traps later, far from the cause (`illegal cast` in `caml_format_int`).
js_of_ocaml (32-bit integers) truncates instead.

Hence timestamps, sizes and other JSON numbers are `float` in the generated
API and the bindings (as in all of Cloudflare's official SDKs), and JS
numbers are converted with `Js.float_of_number`.

The check that showed it (a hand-written KV binding prototype, since
replaced by `Cloudflare_worker.Kv`) is in the git history:
`workers/kv_test/int_check.ml`, before the repository was reorganized.
