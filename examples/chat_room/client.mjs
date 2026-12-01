// node examples/chat_room/client.mjs http://127.0.0.1:8787 (with wrangler dev running):
// Two clients in room "lobby": each sends one message; both should receive both.
const base = process.argv[2];
const open = (user) => new Promise((resolve, reject) => {
  const ws = new WebSocket(`${base.replace('http', 'ws')}/rooms/lobby/ws?user=${user}`);
  ws.received = [];
  ws.onmessage = (e) => ws.received.push(JSON.parse(e.data));
  ws.onopen = () => resolve(ws);
  ws.onerror = (e) => reject(new Error('ws error ' + user));
});
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const alice = await open('alice'), bob = await open('bob');
// Wait (up to 10 s) until every client has received n messages.
const received = async (n) => {
  for (let i = 0; i < 100 && [alice, bob].some((ws) => ws.received.length < n); i++) await sleep(100);
};
alice.send('hello from alice'); await received(1);
bob.send('hi alice'); await received(2);
for (const ws of [alice, bob]) console.log(ws.url.split('user=')[1], 'received', ws.received.map((m) => `${m.user}: ${m.text}`));
const h = await (await fetch(`${base}/rooms/lobby/history`)).json();
console.log('history', h.map((m) => `${m.user}: ${m.text}`), 'timestamps ok:', h.every((m) => m.at > 1.7e12));
alice.close(); bob.close();
const other = await (await fetch(`${base}/rooms/other/history`)).json();
console.log('other room history', other);
