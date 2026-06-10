// ============================================================
// Visit Sharqia — end-to-end load test (k6)
// ------------------------------------------------------------
// Replays a realistic user journey against the Supabase backend:
//   browse home  ->  open a destination  ->  (some users) sign in + book
//
// SAFETY: point this at a STAGING Supabase project, never production.
//   The booking step writes real rows (tickets). The paid Moyasar path
//   is intentionally NOT load tested here — it requires real card
//   charges; we exercise the free/test-ticket RPC instead.
//
// Run:
//   k6 run \
//     -e BASE_URL=https://YOUR-STAGING.supabase.co \
//     -e ANON_KEY=eyJ... \
//     -e AUTH_RATIO=0.15 \
//     loadtest/k6/journey.js
//
// With a credential pool for the auth/book path:
//   -e USERS_FILE=loadtest/k6/users.json
// (users.json = [{"email":"...","password":"..."}, ...] — see seed-users.mjs)
// ============================================================

import http from 'k6/http';
import { check, sleep, group } from 'k6';
import { SharedArray } from 'k6/data';
import { Trend, Rate, Counter } from 'k6/metrics';

// ---- Config (override via -e KEY=value) --------------------
const BASE_URL = __ENV.BASE_URL;
const ANON_KEY = __ENV.ANON_KEY;
const LOCALE = __ENV.LOCALE || 'en';
const AUTH_RATIO = parseFloat(__ENV.AUTH_RATIO || '0.15'); // fraction of users that sign in + book
const BOOK_DEST_SLUG = __ENV.BOOK_DEST_SLUG || 'test-event-half-sar';
const USERS_FILE = __ENV.USERS_FILE || '';

if (!BASE_URL || !ANON_KEY) {
  throw new Error('Set -e BASE_URL=... and -e ANON_KEY=...');
}

const REST = `${BASE_URL}/rest/v1`;
const AUTH = `${BASE_URL}/auth/v1`;

// Credential pool (optional). Loaded once, shared across all VUs.
const USERS = new SharedArray('users', () => {
  if (!USERS_FILE) return [];
  return JSON.parse(open(USERS_FILE));
});

// ---- Custom metrics ----------------------------------------
const homeLoad = new Trend('journey_home_load_ms', true);
const detailLoad = new Trend('journey_detail_load_ms', true);
const signInLoad = new Trend('journey_signin_ms', true);
const bookLoad = new Trend('journey_book_ms', true);
const bookSuccess = new Rate('journey_book_success');
const bookings = new Counter('journey_bookings_total');

// ---- Load profile ------------------------------------------
// Open model (arrival rate): models real users arriving regardless of
// how slow the server gets — the honest way to find a breaking point.
// Tune the target rates / duration for your run.
export const options = {
  scenarios: {
    e2e: {
      executor: 'ramping-arrival-rate',
      startRate: 20, // iterations (journeys) per second at t=0
      timeUnit: '1s',
      preAllocatedVUs: 500,
      maxVUs: 5000, // ceiling — raise for true 1000s-concurrent
      stages: [
        { target: 100, duration: '1m' }, // warm up
        { target: 500, duration: '3m' }, // ramp
        { target: 1000, duration: '3m' }, // sustained heavy
        { target: 2000, duration: '2m' }, // push for the knee
        { target: 0, duration: '1m' }, // ramp down
      ],
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.02'], // <2% errors overall
    http_req_duration: ['p(95)<1500'], // 95% under 1.5s
    journey_home_load_ms: ['p(95)<2000'],
    journey_book_success: ['rate>0.95'],
  },
};

function anonHeaders() {
  return {
    apikey: ANON_KEY,
    Authorization: `Bearer ${ANON_KEY}`,
    Accept: 'application/json',
  };
}

function userHeaders(token) {
  return {
    apikey: ANON_KEY,
    Authorization: `Bearer ${token}`,
    Accept: 'application/json',
    'Content-Type': 'application/json',
  };
}

// GET a PostgREST table with the standard select+locale filter.
function table(name, query) {
  return `${REST}/${name}?${query}`;
}

export default function () {
  // ---- 1. Browse home (parallel, like the app's first paint) ----
  group('home', () => {
    const h = anonHeaders();
    const responses = http.batch([
      ['GET', table('mobile_copy', `select=key,value&locale=eq.${LOCALE}`), null, { headers: h, tags: { name: 'copy' } }],
      ['GET', table('mobile_navigation', `select=*&locale=eq.${LOCALE}&order=sort_order`), null, { headers: h, tags: { name: 'navigation' } }],
      ['GET', table('mobile_destinations', `select=*&locale=eq.${LOCALE}`), null, { headers: h, tags: { name: 'destinations' } }],
      ['GET', table('mobile_categories', `select=*&locale=eq.${LOCALE}&order=sort_order`), null, { headers: h, tags: { name: 'categories' } }],
      ['GET', table('mobile_promotions', `select=*&locale=eq.${LOCALE}&order=sort_order`), null, { headers: h, tags: { name: 'promotions' } }],
      ['GET', table('mobile_discover', `select=*&locale=eq.${LOCALE}&order=sort_order`), null, { headers: h, tags: { name: 'discover' } }],
    ]);

    let total = 0;
    for (const r of responses) {
      total += r.timings.duration;
      check(r, { 'home 200': (x) => x.status === 200 });
    }
    homeLoad.add(total);
  });

  sleep(jitter(2, 5)); // user reads the home screen

  // ---- 2. Open a destination detail ----
  group('detail', () => {
    const r = http.get(
      table('mobile_destination_info_items', `select=*&destination_slug=eq.${BOOK_DEST_SLUG}&locale=eq.${LOCALE}&order=sort_order`),
      { headers: anonHeaders(), tags: { name: 'detail_info' } },
    );
    detailLoad.add(r.timings.duration);
    check(r, { 'detail 200': (x) => x.status === 200 });
  });

  sleep(jitter(2, 6)); // user reads the detail screen

  // ---- 3. A fraction sign in and book ----
  const doBook = USERS.length > 0 && Math.random() < AUTH_RATIO;
  if (doBook) {
    const cred = USERS[(__VU + __ITER) % USERS.length];
    const token = signIn(cred);
    if (token) {
      group('book', () => {
        const r = http.post(
          `${REST}/rpc/create_ticket_for_destination`,
          JSON.stringify({ p_destination_id: __ENV.BOOK_DEST_ID || '', p_title: 'Load test ticket' }),
          { headers: userHeaders(token), tags: { name: 'book_rpc' } },
        );
        bookLoad.add(r.timings.duration);
        const ok = r.status === 200;
        bookSuccess.add(ok);
        if (ok) bookings.add(1);
        check(r, { 'book ok': () => ok });
      });

      // ---- 4. View my tickets ----
      const t = http.get(table('mobile_tickets', 'select=*&order=created_at.desc'), {
        headers: userHeaders(token),
        tags: { name: 'my_tickets' },
      });
      check(t, { 'tickets 200': (x) => x.status === 200 });
    }
  }

  sleep(jitter(1, 3));
}

function signIn(cred) {
  const r = http.post(
    `${AUTH}/token?grant_type=password`,
    JSON.stringify({ email: cred.email, password: cred.password }),
    { headers: { apikey: ANON_KEY, 'Content-Type': 'application/json' }, tags: { name: 'signin' } },
  );
  signInLoad.add(r.timings.duration);
  if (r.status !== 200) {
    check(r, { 'signin 200': () => false });
    return null;
  }
  return r.json('access_token');
}

// Random think-time between min and max seconds.
function jitter(min, max) {
  return min + Math.random() * (max - min);
}
