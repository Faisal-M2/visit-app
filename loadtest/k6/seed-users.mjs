// ============================================================
// Seed N test users into a STAGING Supabase project, and write a
// users.json credential pool for journey.js to sign in with.
//
//   node loadtest/k6/seed-users.mjs
//
// Env (STAGING ONLY — never run with a production service-role key):
//   SUPABASE_URL          https://YOUR-STAGING.supabase.co
//   SUPABASE_SERVICE_ROLE service-role key (admin; keep out of git)
//   COUNT                 number of users to create (default 500)
//   PASSWORD              shared password (default loadtest-Passw0rd!)
//
// Uses the GoTrue admin endpoint with email_confirm=true so the
// accounts can sign in immediately. Output: loadtest/k6/users.json
// ============================================================

import { writeFileSync } from 'node:fs';

const URL = process.env.SUPABASE_URL;
const SERVICE_ROLE = process.env.SUPABASE_SERVICE_ROLE;
const COUNT = parseInt(process.env.COUNT || '500', 10);
const PASSWORD = process.env.PASSWORD || 'loadtest-Passw0rd!';

if (!URL || !SERVICE_ROLE) {
  console.error('Set SUPABASE_URL and SUPABASE_SERVICE_ROLE (staging).');
  process.exit(1);
}
if (!/staging|stage|test|dev/i.test(URL)) {
  console.warn(`\n⚠  URL "${URL}" does not look like staging. Continuing in 5s — Ctrl+C to abort.\n`);
  await new Promise((r) => setTimeout(r, 5000));
}

const admin = `${URL}/auth/v1/admin/users`;
const users = [];
const CONCURRENCY = 20;

async function createUser(i) {
  const email = `loadtest+${i}@example.com`;
  const res = await fetch(admin, {
    method: 'POST',
    headers: {
      apikey: SERVICE_ROLE,
      Authorization: `Bearer ${SERVICE_ROLE}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email, password: PASSWORD, email_confirm: true }),
  });
  if (res.ok || res.status === 422 /* already exists */) {
    users.push({ email, password: PASSWORD });
  } else {
    console.error(`user ${i} failed: ${res.status} ${await res.text()}`);
  }
}

console.log(`Creating ${COUNT} users at ${URL} ...`);
for (let start = 0; start < COUNT; start += CONCURRENCY) {
  const batch = [];
  for (let i = start; i < Math.min(start + CONCURRENCY, COUNT); i++) {
    batch.push(createUser(i));
  }
  await Promise.all(batch);
  process.stdout.write(`\r${users.length}/${COUNT}`);
}

writeFileSync('loadtest/k6/users.json', JSON.stringify(users, null, 0));
console.log(`\nWrote loadtest/k6/users.json (${users.length} users).`);
