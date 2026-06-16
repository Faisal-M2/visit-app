#!/usr/bin/env node
// Quick health / SLO check — hits each critical endpoint once and verifies it is
// up and within a latency budget. Exit 0 = all healthy, 1 = something breached.
// Suitable for CI or an uptime cron. Reads creds from scripts/stress/staging.env
// style env (SUPABASE_URL / SUPABASE_ANON_KEY / SUPABASE_SERVICE_ROLE_KEY).
const BASE = (process.env.SUPABASE_URL || '').trim().replace(/\/+$/, '');
const ANON = (process.env.SUPABASE_ANON_KEY || '').trim();
const SRV  = (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim();
if (!BASE) { console.error('Missing SUPABASE_URL'); process.exit(2); }

const SLO_MS = parseInt(process.env.SLO_MS || '1500', 10);

const checks = [
  { name: 'Auth (GoTrue) health', url: `${BASE}/auth/v1/health`, headers: { apikey: ANON || SRV }, want: 200 },
  { name: 'REST (PostgREST) up',  url: `${BASE}/rest/v1/`,       headers: { apikey: SRV, Authorization: `Bearer ${SRV}` }, want: 200 },
];

let failed = 0;
console.log(`Health check → ${BASE}  (SLO ${SLO_MS}ms)\n`);
for (const c of checks) {
  const t = Date.now();
  let status = 'ERR', ms = 0;
  try { const r = await fetch(c.url, { headers: c.headers }); status = r.status; ms = Date.now() - t; await r.text(); }
  catch (e) { status = (e.cause && e.cause.code) || 'ERR'; ms = Date.now() - t; }
  const up = status === c.want;
  const fast = ms <= SLO_MS;
  const ok = up && fast;
  if (!ok) failed++;
  console.log(`  ${ok ? 'PASS' : 'FAIL'}  ${c.name.padEnd(24)} status=${status} (${ms}ms)` +
    `${up ? '' : ` expected ${c.want}`}${fast ? '' : ' SLOW'}`);
}
console.log(`\n${failed === 0 ? 'ALL HEALTHY ✅' : `${failed} CHECK(S) FAILED ❌`}`);
process.exit(failed === 0 ? 0 : 1);
