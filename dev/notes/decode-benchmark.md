# Decode benchmark results (2026-11-27)

The benchmark (`bench/bench.sh`, in the git history before the repository was reorganized) decoded a synthetic 677 KB "list DNS records" response
(2,000 records). Times are the minimum per decode, in ms, over batches of
10 decodes, as a range over two runs on a quiet machine (load 1–2.4, 8
cores). JS and Wasm were run under Node 26, not workerd: Workers freeze
the clock while code runs.

| | native | js_of_ocaml | wasm jspi | wasm cps | wasm double-translation |
|---|---|---|---|---|---|
| hand-written jsont, flat record type, from string | 7.6–8.6 | 33–35 | 17.8–17.9 | 32–33 | 13.6–19 |
| hand-written jsont_brr, flat type (incl. `JSON.parse`) | n/a | 21.5–24 | 17.8 | 16.3–19.8 | 15–17.8 |
| hand-written yojson, flat type (tree walk) | 9.0–9.9 | 47–55 | 12.4–14.5 | 20–27 | 11.7–14 |
| **generated** jsont (21-case union), from string | 10.7–11.8 | 47–52 | 20.5–24.6 | 32–34 | 19–23 |
| **generated** jsont_brr (incl. `JSON.parse`) | n/a | 37–43 | 34.5 | 26–30 | 23–28 |
| `JSON.parse` alone | n/a | 1.3–1.4 | 1.3–1.4 | 1.3–1.4 | 1.3–1.7 |

Notes:
- The yojson decoder is hand-written for a simpler flat record. There is
  no yojson version of the generated union type, so the "generated" rows
  compare with it only roughly.
- The generated codec is 21 case objects plus the unknown-tag fallback,
  with `type` not the first member. It costs about 30–40% more than the
  flat hand-written codec natively.
- Under wasm_of_ocaml, walking a parsed JS value with `Jsont_brr` is not
  faster than decoding the string in OCaml. For the generated codec it is
  slower, except with cps.
- jspi and double-translation are within noise of each other. cps is
  about 1.5–2× slower for OCaml-side parsing.
