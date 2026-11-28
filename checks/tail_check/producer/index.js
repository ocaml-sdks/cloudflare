// The Worker being tailed (by ../worker.ml, its tail consumer).
//   /hello  logs, and answers
//   /boom   logs, then throws
//   /last   what the tail Worker recorded last (through a service binding)
export default {
  async fetch(request, env) {
    const path = new URL(request.url).pathname;
    if (path === "/last") return env.CONSUMER.fetch(request);
    console.log("hello from the producer", { path });
    console.warn("a warning");
    if (path === "/boom") throw new Error("producer failed");
    return new Response("ok\n");
  },
};
