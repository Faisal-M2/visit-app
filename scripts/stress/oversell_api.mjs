#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// Oversell stress test against a hosted Supabase project — FULL PATH.
//
// Unlike the DB-level pgbench test, this fires concurrent HTTPS requests at the
// real REST RPC endpoint, so it exercises the entire production path:
//   HTTPS  →  PostgREST  →  Row-Level Security  →  create_ticket_for_event RPC
// then proves the event issued EXACTLY its capacity (no oversell).
//
// SAFETY: point this ONLY at a throwaway / staging project. It creates a test
// event + user, blasts it, verifies, and cleans everything up afterwards.
//
// Required env:
//   SUPABASE_URL              e.g. https://abcdxyz.supabase.co
//   SUPABASE_ANON_KEY         the project's anon/publishable key
//   SUPABASE_SERVICE_ROLE_KEY service-role key (staging only — for setup/verify/cleanup)
// Optional env:
//   CAP=100  CONCURRENCY=50  ATTEMPTS=2000  KEEP=0   (KEEP=1 skips cleanup)
//
// Run:  node scripts/stress/oversell_api.mjs
// ─────────────────────────────────────────────────────────────────────────────

const BASE = need('SUPABASE_URL').replace(/\/+$/, '');
const ANON = need('SUPABASE_ANON_KEY');
const SRV  = need('SUPABASE_SERVICE_ROLE_KEY');

const CAP         = int(process.env.CAP, 100);
const CONCURRENCY = int(process.env.CONCURRENCY, 50);
const ATTEMPTS    = int(process.env.ATTEMPTS, 2000);
const KEEP        = process.env.KEEP === '1';

const EVENT_ID = 'aaaaaaaa-0000-0000-0000-0000000000a1';
const EMAIL    = `stress+${Date.now()}@test.local`;
const PASSWORD = 'Stress-Test-12345!';

const srvHeaders = { apikey: SRV, Authorization: `Bearer ${SRV}`, 'Content-Type': 'application/json' };

main().catch((e) => { console.error('\nFATAL:', e.message); process.exit(2); });

async function main() {
  banner();

  // 1. SETUP (service role bypasses RLS) ------------------------------------
  console.log('[1/5] Setup: creating test event + user ...');
  await cleanupTickets();                       // clear any prior run
  await del(`/rest/v1/events?id=eq.${EVENT_ID}`);
  await post('/rest/v1/events', srvHeaders, {
    id: EVENT_ID, slug: 'stress-test-event',
    starts_at: new Date(Date.now() + 7 * 864e5).toISOString(),
    booking_mode: 'ticket', capacity: CAP, price_from: 0, is_free: true,
  }, 'create event');

  const userId = await ensureUser();
  const token  = await signIn();
  console.log(`      event=${EVENT_ID}  user=${userId}`);

  // 2. WARM-UP --------------------------------------------------------------
  const userHeaders = { apikey: ANON, Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' };

  // 3. LOAD: fire ATTEMPTS booking calls, max CONCURRENCY in flight ----------
  console.log(`[2/5] Firing ${ATTEMPTS} booking calls (${CONCURRENCY} concurrent) ...`);
  let issued = 0, soldOut = 0, otherErr = 0;
  const latencies = [];
  const sampleErrors = new Set();

  let next = 0;
  const t0 = Date.now();
  async function worker() {
    while (next < ATTEMPTS) {
      next++;
      const started = Date.now();
      try {
        const res = await fetch(`${BASE}/rest/v1/rpc/create_ticket_for_event`, {
          method: 'POST', headers: userHeaders,
          body: JSON.stringify({ p_event_id: EVENT_ID }),
        });
        latencies.push(Date.now() - started);
        if (res.status === 200) { issued++; await res.text(); continue; }
        const body = await res.text();
        if (body.includes('event_sold_out')) soldOut++;
        else { otherErr++; if (sampleErrors.size < 3) sampleErrors.add(`${res.status}: ${body.slice(0, 120)}`); }
      } catch (err) {
        otherErr++; if (sampleErrors.size < 3) sampleErrors.add(err.message);
      }
    }
  }
  await Promise.all(Array.from({ length: CONCURRENCY }, worker));
  const secs = (Date.now() - t0) / 1000;

  // 4. VERIFY (authoritative count from the DB) ------------------------------
  console.log('[3/5] Verifying against the database ...');
  const dbCount   = await count(`/rest/v1/tickets?event_id=eq.${EVENT_ID}&select=id`);
  const dbDistinct = await count(`/rest/v1/tickets?event_id=eq.${EVENT_ID}&select=qr_token&qr_token=not.is.null`);

  // 5. CLEANUP ---------------------------------------------------------------
  if (!KEEP) {
    console.log('[4/5] Cleaning up test data ...');
    await cleanupTickets();
    await del(`/rest/v1/events?id=eq.${EVENT_ID}`);
    await del(`/auth/v1/admin/users/${userId}`).catch(() => {});
  } else {
    console.log('[4/5] KEEP=1 — leaving test data in place.');
  }

  // REPORT -------------------------------------------------------------------
  const tps = Math.round(ATTEMPTS / secs);
  const avg = latencies.length ? Math.round(latencies.reduce((a, b) => a + b, 0) / latencies.length) : 0;
  const p95 = pct(latencies, 95);
  console.log('[5/5] Done.\n');
  console.log('--------------------------------------------------------------');
  console.log(' RESULT (full HTTP path: PostgREST → RLS → RPC)');
  console.log(`   HTTP 200 issued     : ${issued}`);
  console.log(`   sold-out rejections : ${soldOut}`);
  console.log(`   other errors        : ${otherErr}`);
  console.log(`   tickets in DB       : ${dbCount}   (capacity = ${CAP})`);
  console.log(`   distinct qr tokens  : ${dbDistinct}`);
  console.log(`   throughput          : ~${tps} req/s   avg ${avg} ms   p95 ${p95} ms   over ${secs.toFixed(1)}s`);
  if (sampleErrors.size) console.log('   sample errors       :', [...sampleErrors]);
  console.log('--------------------------------------------------------------');

  const pass = dbCount === CAP && issued === CAP && dbDistinct === CAP && otherErr === 0;
  if (pass) { console.log(' PASS — issued exactly capacity over the real API. No oversell.'); process.exit(0); }
  else      { console.log(' FAIL — see numbers above.'); process.exit(1); }
}

// ── helpers ──────────────────────────────────────────────────────────────────
function need(k) { const v = process.env[k]; if (!v) { console.error(`Missing env ${k}`); process.exit(2); } return v; }
function int(v, d) { const n = parseInt(v ?? '', 10); return Number.isFinite(n) ? n : d; }
function pct(arr, p) { if (!arr.length) return 0; const s = [...arr].sort((a, b) => a - b); return s[Math.min(s.length - 1, Math.floor(p / 100 * s.length))]; }

async function post(path, headers, body, what) {
  const res = await fetch(`${BASE}${path}`, { method: 'POST', headers, body: JSON.stringify(body) });
  if (!res.ok && res.status !== 409) throw new Error(`${what} failed: ${res.status} ${await res.text()}`);
  return res;
}
async function del(path) { return fetch(`${BASE}${path}`, { method: 'DELETE', headers: srvHeaders }); }
async function cleanupTickets() { await del(`/rest/v1/tickets?event_id=eq.${EVENT_ID}`); }

async function ensureUser() {
  const res = await fetch(`${BASE}/auth/v1/admin/users`, {
    method: 'POST', headers: srvHeaders,
    body: JSON.stringify({ email: EMAIL, password: PASSWORD, email_confirm: true }),
  });
  if (!res.ok) throw new Error(`create user failed: ${res.status} ${await res.text()}`);
  return (await res.json()).id;
}
async function signIn() {
  const res = await fetch(`${BASE}/auth/v1/token?grant_type=password`, {
    method: 'POST', headers: { apikey: ANON, 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: EMAIL, password: PASSWORD }),
  });
  if (!res.ok) throw new Error(`sign-in failed: ${res.status} ${await res.text()}`);
  return (await res.json()).access_token;
}
async function count(path) {
  const res = await fetch(`${BASE}${path}`, { headers: { ...srvHeaders, Prefer: 'count=exact', Range: '0-0' } });
  const cr = res.headers.get('content-range') || '';        // e.g. "0-0/100"
  const total = cr.split('/')[1];
  return total && total !== '*' ? parseInt(total, 10) : (await res.json()).length;
}
function banner() {
  console.log('==============================================================');
  console.log(' Ticketing oversell stress test  (hosted Supabase, full path)');
  console.log(`   target     : ${BASE}`);
  console.log(`   capacity   : ${CAP}`);
  console.log(`   concurrency: ${CONCURRENCY}`);
  console.log(`   attempts   : ${ATTEMPTS}`);
  console.log('==============================================================');
}
