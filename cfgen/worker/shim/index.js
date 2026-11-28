// Worker entry point. Import order matters: modules are evaluated in order,
// and the prelude must set things up before the loader (ocaml.js) starts.
import { ready } from "./prelude.js";
import "./ocaml.js";
import "./postlude.js";

// Initialisation runs at global scope, where no I/O is possible, so it is
// over by the time requests arrive. If the OCaml program raised during init,
// the runtime prints "Fatal error: ..." and the loader returns normally
// without the handler ever being registered: fail fast instead of hanging.
const INIT_GRACE_MS = 1000;
function initialised() {
  let timer;
  const timeout = new Promise((_, reject) => {
    timer = setTimeout(
      () => reject(new Error("OCaml initialisation did not complete (see logs)")),
      INIT_GRACE_MS,
    );
  });
  return Promise.race([ready, timeout]).finally(() => clearTimeout(timer));
}

export default {
  async fetch(request, env, ctx) {
    const handlers = await initialised();
    if (!handlers.fetch) throw new Error("no fetch handler registered by the OCaml program");
    return handlers.fetch(request, env, ctx);
  },
  async queue(batch, env, ctx) {
    const handlers = await initialised();
    if (!handlers.queue) throw new Error("no queue handler registered by the OCaml program");
    return handlers.queue(batch, env, ctx);
  },
  async scheduled(controller, env, ctx) {
    const handlers = await initialised();
    if (!handlers.scheduled) throw new Error("no scheduled handler registered by the OCaml program");
    return handlers.scheduled(controller, env, ctx);
  },
};
