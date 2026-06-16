#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// Generic closed-loop load tester. Ramps through a list of concurrency levels;
// for each level it keeps N requests in flight for a fixed time, then reports
// throughput (req/s) and latency percentiles (p50/p90/p95/p99) + status codes.
//
// This is a CLIENT-SIDE measurement tool: against a remote target it shows the
// real round-trip behavior AND where your device/network saturate (whichever
// comes first). It does NOT, and cannot, prove server capacity on its own — for
// that you need distributed load generation (see the k6 suite + the doc).
//
// Config via env:
//   LT_TARGET   URL to hit (required)
//   LT_METHOD   HTTP method (default GET)
//   LT_HEADERS  JSON object of headers (default {})
//   LT_BODY     request body string (optional)
//   LT_LEVELS   comma list of concurrency levels (default "10,25,50,100,200")
//   LT_SECONDS  seconds to hold each level (default 5)
//   LT_LABEL    label for the run header
//
// Example:
//   LT_TARGET=https://x.supabase.co/auth/v1/health LT_LEVELS=10,50,100,200 \
//   node scripts/loadtest/loadtest.mjs
// ─────────────────────────────────────────────────────────────────────────────

const TARGET  = req('LT_TARGET');
const METHOD  = process.env.LT_METHOD || 'GET';
const HEADERS = JSON.parse(process.env.LT_HEADERS || '{}');
const BODY    = process.env.LT_BODY || undefined;
const LEVELS  = (process.env.LT_LEVELS || '10,25,50,100,200').split(',').map((n) => parseInt(n, 10));
const SECONDS = parseInt(process.env.LT_SECONDS || '5', 10);
const LABEL   = process.env.LT_LABEL || TARGET;

console.log('==============================================================');
console.log(` Load test: ${LABEL}`);
console.log(`   ${METHOD}  ${TARGET}`);
console.log(`   levels=${LEVELS.join(',')}  hold=${SECONDS}s each`);
console.log('==============================================================');
console.log('  conc |   req/s |   p50 |   p90 |   p95 |   p99 |   max | ok% | codes');
console.log('  -----+---------+-------+-------+-------+-------+-------+-----+------');

const rows = [];
for (const conc of LEVELS) {
  rows.push(await runLevel(conc));
}

// Summary: the level with the highest sustained throughput before errors climb.
const clean = rows.filter((r) => r.okPct >= 99);
const best  = (clean.length ? clean : rows).reduce((a, b) => (b.rps > a.rps ? b : a));
console.log('  -----+---------+-------+-------+-------+-------+-------+-----+------');
console.log(`\n Peak clean throughput: ~${best.rps} req/s at concurrency ${best.conc} ` +
  `(p95 ${best.p95}ms, ${best.okPct}% success).`);
console.log(' Interpretation: that is the ceiling of THIS client + network path,');
console.log(' not necessarily the server limit. See the doc for distributed testing.');

async function runLevel(conc) {
  const lat = [];
  const codes = {};
  let ok = 0, total = 0;
  let stop = false;
  const deadline = Date.now() + SECONDS * 1000;

  async function worker() {
    while (!stop && Date.now() < deadline) {
      const t = Date.now();
      try {
        const res = await fetch(TARGET, { method: METHOD, headers: HEADERS, body: BODY });
        lat.push(Date.now() - t);
        codes[res.status] = (codes[res.status] || 0) + 1;
        if (res.ok) ok++;
        await res.arrayBuffer();           // drain body so the socket frees
      } catch (e) {
        codes[code(e)] = (codes[code(e)] || 0) + 1;
      }
      total++;
    }
  }

  const t0 = Date.now();
  await Promise.all(Array.from({ length: conc }, worker));
  stop = true;
  const secs = (Date.now() - t0) / 1000;

  lat.sort((a, b) => a - b);
  const rps = Math.round(total / secs);
  const okPct = total ? Math.round((ok / total) * 1000) / 10 : 0;
  const row = {
    conc, rps, total, okPct,
    p50: q(lat, 50), p90: q(lat, 90), p95: q(lat, 95), p99: q(lat, 99), max: lat[lat.length - 1] || 0,
  };
  console.log(
    `  ${String(conc).padStart(4)} | ${String(rps).padStart(7)} | ` +
    `${ms(row.p50)} | ${ms(row.p90)} | ${ms(row.p95)} | ${ms(row.p99)} | ${ms(row.max)} | ` +
    `${String(okPct).padStart(3)} | ${JSON.stringify(codes)}`,
  );
  return row;
}

function q(sorted, p) { if (!sorted.length) return 0; return sorted[Math.min(sorted.length - 1, Math.floor((p / 100) * sorted.length))]; }
function ms(v) { return String(v + 'ms').padStart(5); }
function code(e) { return (e && e.cause && e.cause.code) || (e && e.code) || 'ERR'; }
function req(k) { const v = process.env[k]; if (!v) { console.error(`Missing env ${k}`); process.exit(2); } return v; }
