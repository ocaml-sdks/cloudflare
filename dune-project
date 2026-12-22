(lang dune 3.18)
(using directory-targets 0.1)
(using mdx 0.4)
(name cloudflare-api)
(generate_opam_files true)
(license ISC)
(authors "Jérôme Vouillon")
(maintainers "Jérôme Vouillon <jerome.vouillon@gmail.com>")
(source (github ocaml-sdks/cloudflare))
(documentation https://ocaml-sdks.github.io/cloudflare/)
(maintenance_intent "(latest)")

(package
 (name cloudflare-api)
 (synopsis "Bindings for the whole Cloudflare REST API, generated from its OpenAPI specification")
 (description "One library per area of the API (cloudflare-api.dns, cloudflare-api.zones, ...). Operations describe requests and decode responses with jsont codecs, without performing any I/O: run them with cloudflare-api-lwt, cloudflare-api-eio or cloudflare-api-async. cloudflare-api.graphql does the same for the GraphQL Analytics API.")
 (depends (ocaml (>= 5.1)) dune (openapi-runtime (>= 0.1.0)) (graphql-select (>= 0.1.0)) (graphql-select-openapi (>= 0.1.0)) (jsont (>= 0.4.0)) (bytesrw (>= 0.1.0)) (ptime (>= 1.2.0))))

(package
 (name cloudflare-api-lwt)
 (synopsis "Run Cloudflare API operations with Lwt, natively and in Cloudflare Workers")
 (description "openapi-lwt with Cloudflare's base URL, credentials and settings. openapi-lwt is a dune virtual library: link one of openapi-lwt-curl, openapi-lwt-cohttp (native) or openapi-lwt-js (js_of_ocaml / wasm_of_ocaml).")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (openapi-runtime (>= 0.1.0)) (openapi-lwt (>= 0.1.0)) (lwt (>= 5.7.0))))

(package
 (name cloudflare-api-eio)
 (synopsis "Run Cloudflare API operations with Eio (natively)")
 (description "openapi-eio (cohttp-eio, with TLS from tls-eio and the system's CA certificates) with Cloudflare's base URL, credentials and settings.")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (openapi-runtime (>= 0.1.0)) (openapi-eio (>= 0.1.0))))

(package
 (name cloudflare-api-async)
 (synopsis "Run Cloudflare API operations with Async")
 (description "openapi-async with Cloudflare's base URL, credentials and settings. A program links openapi-async's backend too: openapi-async-curl, with libcurl.")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (openapi-runtime (>= 0.1.0)) (openapi-async (>= 0.1.0))))

(package
 (name cloudflare-services)
 (synopsis "Workers KV, R2, D1, Queues and Workers AI, with one interface for Worker bindings and the REST API")
 (description "Cloudflare_kv.S, Cloudflare_r2.S, Cloudflare_d1.S, Cloudflare_queues and Cloudflare_ai.S, and their implementations over the REST API for any I/O library (functors over a runner). Instances: cloudflare-services-lwt, cloudflare-services-eio, cloudflare-services-async; over Worker bindings: cloudflare-worker.")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (jsont (>= 0.4.0)) (bytesrw (>= 0.1.0))))

(package
 (name cloudflare-services-lwt)
 (synopsis "Workers KV, R2, D1, Queues and Workers AI over the REST API, with Lwt")
 (description "The REST implementations of the interfaces of cloudflare-services, run with cloudflare-api-lwt: natively, or in Workers. One library per service: cloudflare-services-lwt.kv (Cloudflare_kv_lwt), .r2, .d1, .queues and .ai.")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (cloudflare-services (= :version)) (cloudflare-api-lwt (= :version)) (lwt (>= 5.7.0)) (jsont (>= 0.4.0)) (bytesrw (>= 0.1.0)) (openapi-lwt-curl :with-test)))

(package
 (name cloudflare-services-eio)
 (synopsis "Workers KV, R2, D1, Queues and Workers AI over the REST API, with Eio")
 (description "The REST implementations of the interfaces of cloudflare-services, run with cloudflare-api-eio. One library per service: cloudflare-services-eio.kv (Cloudflare_kv_eio), .r2, .d1, .queues and .ai.")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (cloudflare-services (= :version)) (cloudflare-api-eio (= :version)) (eio (>= 1.0)) cstruct))

(package
 (name cloudflare-services-async)
 (synopsis "Workers KV, R2, D1, Queues and Workers AI over the REST API, with Async")
 (description "The REST implementations of the interfaces of cloudflare-services, run with cloudflare-api-async. One library per service: cloudflare-services-async.kv (Cloudflare_kv_async), .r2, .d1, .queues and .ai.")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (cloudflare-services (= :version)) (cloudflare-api-async (= :version)) (async_kernel (>= v0.16))))

(package
 (name cloudflare-worker)
 (synopsis "Write Cloudflare Workers in OCaml (js_of_ocaml / wasm_of_ocaml)")
 (description "Handlers (fetch, scheduled, queue, email, tail), requests and responses, streams, the Cache API, WebSockets, Durable Objects (calling them and implementing them in OCaml), Workflows (written in OCaml), Containers, HTMLRewriter, TCP sockets, RPC and service bindings, Worker bindings for KV, R2, D1, Queues, Workers AI, Analytics Engine, rate limiting, and 19 generated runtime bindings (Vectorize, Hyperdrive, Workflows, Secrets Store, Images, Browser Rendering, AI Search, Stream, ...), optional direct-style Eio support (cloudflare-worker.eio*), and worker-bundle, which turns compiled OCaml into a Worker.")
 (depends (ocaml (>= 5.1)) dune (cloudflare-api (= :version)) (cloudflare-api-lwt (= :version)) (cloudflare-services (= :version)) (openapi-lwt-js (>= 0.1.0)) (js_of_ocaml (>= 6.4.0)) (js_of_ocaml-ppx (>= 6.4.0)) (js_of_ocaml-lwt (>= 6.4.0)) (jsont (>= 0.4.0)) (bytesrw (>= 0.1.0)) (lwt (>= 5.7.0)))
 (depopts js_of_ocaml-eio eio eio_js_backend cstruct))

(package
 (name cloudflare-gen)
 (synopsis "Generator of the Cloudflare API bindings (development tool)")
 (description "Generates cloudflare-api from Cloudflare's OpenAPI specification (gen/gen-api.sh), Worker bindings from the Workers runtime's TypeScript declarations (cloudflare-gen-workers), and typed Worker environments from wrangler configurations (cloudflare-gen-env).")
 (depends (ocaml (>= 5.1)) dune (openapi-gen (>= 0.1.0)) (cmarkit (>= 0.3.0)) (yojson (>= 2.0.0)) (cloudflare-api (and (= :version) :with-test)) (jsont (and (>= 0.4.0) :with-test))))
