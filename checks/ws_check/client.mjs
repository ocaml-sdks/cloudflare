// node client.mjs BASE_URL: drive ws_check's WebSockets from outside.
const base = process.argv[2] ?? "http://127.0.0.1:8801";
const wsBase = base.replace(/^http/, "ws");

function open(path) {
  const ws = new WebSocket(wsBase + path);
  ws.binaryType = "arraybuffer";
  const queue = [], waiters = [];
  ws.addEventListener("message", (e) => {
    const m = typeof e.data === "string" ? e.data : `binary [${[...new Uint8Array(e.data)]}]`;
    waiters.length ? waiters.shift()(m) : queue.push(m);
  });
  const closed = new Promise((r) => ws.addEventListener("close", (e) => r(`closed ${e.code} ${JSON.stringify(e.reason)}`)));
  const next = () => queue.length ? Promise.resolve(queue.shift())
    : Promise.race([new Promise((r) => waiters.push(r)), new Promise((r) => setTimeout(() => r("timeout"), 5000))]);
  return new Promise((resolve, reject) => {
    ws.addEventListener("open", () => resolve({ ws, next, closed }));
    ws.addEventListener("error", () => reject(new Error("cannot connect to " + path)));
  });
}

const echo = await open("/echo");
echo.ws.send("hello");
console.log("echo text:", await echo.next());
echo.ws.send(new Uint8Array([1, 2, 3]));
console.log("echo binary:", await echo.next());
echo.ws.send("close-me");
console.log("echo close:", await echo.closed);

const room = "r" + Date.now();
const alice = await open(`/room/${room}?user=alice`);
const bob = await open(`/room/${room}?user=bob`);
alice.ws.send("hi");
console.log("broadcast:", await alice.next(), "|", await bob.next());
bob.ws.send("ping");
console.log("auto-response:", await bob.next());
console.log("who:", (await (await fetch(`${base}/who?room=${room}`)).text()).trim());
alice.ws.close(1000, "done");
console.log("alice:", await alice.closed);
await new Promise((r) => setTimeout(r, 500));
console.log("who after alice left:", (await (await fetch(`${base}/who?room=${room}`)).text()).trim());
// Hibernation: after a pause, a new instance answers, and the socket's
// attachment (the user name) survived.
bob.ws.send("instance");
console.log("before the pause:", await bob.next());
await new Promise((r) => setTimeout(r, 15000));
bob.ws.send("instance");
console.log("after 15 s idle:", await bob.next());
bob.ws.close();
console.log("OCaml client:", (await (await fetch(`${base}/client`)).text()).trim());
