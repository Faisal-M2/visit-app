#!/usr/bin/env node
// Minimal local HTTP server used to measure THIS DEVICE's raw request-handling
// and load-generation ceiling over loopback (no network, no external impact).
// Run it in one terminal, point loadtest.mjs at http://127.0.0.1:8787/ .
import { createServer } from 'node:http';

const PORT = parseInt(process.env.PORT || '8787', 10);
let served = 0;

createServer((_req, res) => {
  served++;
  res.writeHead(200, { 'content-type': 'application/json' });
  res.end('{"ok":true}');
}).listen(PORT, '127.0.0.1', () => {
  console.log(`local_server listening on http://127.0.0.1:${PORT}/  (pid ${process.pid})`);
});

setInterval(() => { /* keep alive */ }, 1 << 30);
