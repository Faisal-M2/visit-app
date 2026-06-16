// k6 load-test suite — the industry-standard tool for performance testing.
// One script, six canonical profiles selected by the PROFILE env var. k6 can run
// this from a laptop for modest loads, or from k6 Cloud / a distributed fleet for
// the very large (100k–1M virtual-user) runs that a single machine cannot produce.
//
// Install k6:   https://grafana.com/docs/k6/latest/set-up/install-k6/
// Run (smoke):  k6 run -e PROFILE=smoke -e BASE_URL=https://x.supabase.co \
//                      -e APIKEY=sb_publishable_... scripts/loadtest/k6/loadtest.js
//
// Profiles (market-standard taxonomy):
//   smoke      – 1 VU, short. "Does it work at all?" Run this first / in CI.
//   load       – ramp to expected peak, hold. "Healthy under normal traffic?"
//   stress     – push beyond expected peak. "Where does it degrade?"
//   spike      – sudden surge then drop. "Survives a flash crowd (tickets on sale)?"
//   soak       – moderate load for a long time. "Leaks / drift over hours?"
//   breakpoint – ramp until thresholds break. "What is the actual ceiling?"
import http from 'k6/http';
import { check, sleep } from 'k6';

const BASE_URL = __ENV.BASE_URL || 'http://127.0.0.1:8787/';
const APIKEY   = __ENV.APIKEY   || '';
const TOKEN    = __ENV.TOKEN    || '';            // optional user JWT for authed calls
const EVENT_ID = __ENV.EVENT_ID || '';            // set => exercises the booking RPC
const PROFILE  = __ENV.PROFILE  || 'smoke';

const PROFILES = {
  smoke:      { vus: 1,  duration: '30s' },
  load:       { stages: [['1m', 50], ['3m', 50], ['1m', 0]] },
  stress:     { stages: [['1m', 100], ['2m', 200], ['2m', 400], ['1m', 0]] },
  spike:      { stages: [['10s', 10], ['10s', 500], ['1m', 500], ['10s', 10], ['30s', 10]] },
  soak:       { stages: [['2m', 50], ['1h', 50], ['2m', 0]] },
  breakpoint: { executor: 'ramping-arrival-rate', startRate: 10, timeUnit: '1s',
                preAllocatedVUs: 500, stages: [['10m', 2000]] },
};

export const options = buildOptions(PROFILE);

export default function () {
  let res;
  if (EVENT_ID) {
    // Full booking path: POST the create_ticket RPC (needs APIKEY + user TOKEN).
    res = http.post(
      `${BASE_URL.replace(/\/$/, '')}/rest/v1/rpc/create_ticket_for_event`,
      JSON.stringify({ p_event_id: EVENT_ID }),
      { headers: { apikey: APIKEY, Authorization: `Bearer ${TOKEN}`, 'Content-Type': 'application/json' } },
    );
    check(res, { 'booked or sold-out (not a server error)': (r) => r.status === 200 || (r.status === 400 && String(r.body).includes('event_sold_out')) });
  } else {
    // No-schema health smoke: hit the auth health endpoint.
    res = http.get(`${BASE_URL.replace(/\/$/, '')}/auth/v1/health`, { headers: { apikey: APIKEY } });
    check(res, { 'status is 200': (r) => r.status === 200 });
  }
  sleep(0.5);
}

function buildOptions(profile) {
  const p = PROFILES[profile] || PROFILES.smoke;
  // SLO thresholds — a run FAILS (non-zero exit) if these are breached.
  const base = { thresholds: { http_req_failed: ['rate<0.01'], http_req_duration: ['p(95)<800'] } };
  if (p.executor) {
    return { ...base, scenarios: { [profile]: { executor: p.executor, startRate: p.startRate, timeUnit: p.timeUnit,
      preAllocatedVUs: p.preAllocatedVUs, stages: p.stages.map(([d, t]) => ({ duration: d, target: t })) } } };
  }
  if (p.stages) return { ...base, stages: p.stages.map(([d, t]) => ({ duration: d, target: t })) };
  return { ...base, vus: p.vus, duration: p.duration };
}
