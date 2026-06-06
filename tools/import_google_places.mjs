// One-off importer: pulls Eastern Province places from Google Places API (New)
// Text Search and upserts them into the Supabase `mobile_map_places` table.
//
// Reads GOOGLE_MAPS_API_KEY, SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY from .env.
// Run: node tools/import_google_places.mjs
import fs from 'node:fs';

const env = {};
for (const line of fs.readFileSync('.env', 'utf8').split(/\r?\n/)) {
  const m = line.match(/^([A-Z0-9_]+)=(.*)$/);
  if (m) env[m[1]] = m[2].trim();
}
const KEY = env.GOOGLE_MAPS_API_KEY;
const SB_URL = env.SUPABASE_URL;
const SB_KEY = env.SUPABASE_SERVICE_ROLE_KEY;
if (!KEY || !SB_URL || !SB_KEY) {
  console.error('Missing env vars'); process.exit(1);
}

const cities = [
  { q: 'Al Khobar', region: 'khobar' },
  { q: 'Dammam', region: 'dammam' },
  { q: 'Dhahran', region: 'dhahran' },
  { q: 'Qatif', region: 'qatif' },
  { q: 'Jubail', region: 'jubail' },
];

// Maps the PDF's four lists onto our three marker categories.
const categories = [
  { key: 'cafe', tag: 'coffee', q: 'specialty coffee shops and cafes', visit: 45 },
  { key: 'cafe', tag: 'bakery', q: 'bakeries', visit: 40 },
  { key: 'cafe', tag: 'tea', q: 'tea houses', visit: 45 },
  { key: 'restaurant', tag: null, q: 'restaurants', visit: 75 },
  { key: 'attraction', tag: 'mall', q: 'malls and shopping centers', visit: 120 },
  { key: 'hotel', tag: 'hotel', q: 'hotels', visit: 0 },
];

const FIELD_MASK = [
  'places.id', 'places.displayName', 'places.location', 'places.rating',
  'places.userRatingCount', 'places.priceLevel', 'places.formattedAddress',
  'places.types', 'places.photos',
].join(',');

function regionFromAddress(addr, fallback) {
  if (!addr) return fallback;
  if (/khobar/i.test(addr)) return 'khobar';
  if (/dhahran/i.test(addr)) return 'dhahran';
  if (/dammam/i.test(addr)) return 'dammam';
  if (/qatif|tarout/i.test(addr)) return 'qatif';
  if (/jubail/i.test(addr)) return 'jubail';
  return fallback;
}

function priceFrom(level, catKey) {
  switch (level) {
    case 'PRICE_LEVEL_FREE': return 0;
    case 'PRICE_LEVEL_INEXPENSIVE': return 25;
    case 'PRICE_LEVEL_MODERATE': return 60;
    case 'PRICE_LEVEL_EXPENSIVE': return 130;
    case 'PRICE_LEVEL_VERY_EXPENSIVE': return 220;
    default: return catKey === 'restaurant' ? 55 : catKey === 'cafe' ? 30 : 0;
  }
}

const collected = new Map();

for (const cat of categories) {
  for (const city of cities) {
    const body = {
      textQuery: `${cat.q} in ${city.q} Saudi Arabia`,
      languageCode: 'en',
      regionCode: 'SA',
      maxResultCount: 20,
    };
    let data;
    try {
      const res = await fetch('https://places.googleapis.com/v1/places:searchText', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': KEY,
          'X-Goog-FieldMask': FIELD_MASK,
        },
        body: JSON.stringify(body),
      });
      data = await res.json();
      if (!res.ok) {
        console.error(`ERR ${cat.q}@${city.q}: ${res.status} ${JSON.stringify(data).slice(0, 200)}`);
        continue;
      }
    } catch (e) {
      console.error(`FETCH ERR ${cat.q}@${city.q}: ${e}`); continue;
    }

    const places = data.places || [];
    for (const p of places) {
      if (!p.id || !p.location || !p.displayName?.text) continue;
      if (collected.has(p.id)) continue;
      const photoName = p.photos?.[0]?.name;
      const tags = [];
      if (cat.tag) tags.push(cat.tag);
      for (const t of (p.types || []).slice(0, 3)) if (!tags.includes(t)) tags.push(t);
      collected.set(p.id, {
        slug: `g_${p.id}`,
        name: p.displayName.text,
        category: cat.key,
        region: regionFromAddress(p.formattedAddress, city.region),
        latitude: p.location.latitude,
        longitude: p.location.longitude,
        price_from: priceFrom(p.priceLevel, cat.key),
        currency_code: 'SAR',
        avg_visit_minutes: cat.visit,
        rating: p.rating || 0,
        user_rating_count: p.userRatingCount || 0,
        image_url: photoName
          ? `https://places.googleapis.com/v1/${photoName}/media?maxWidthPx=640&key=${KEY}`
          : null,
        address: p.formattedAddress || null,
        description: '',
        starts_at: null,
        tags,
      });
    }
    console.log(`${cat.q} @ ${city.q}: +${places.length} (unique so far: ${collected.size})`);
  }
}

const rows = [...collected.values()];
console.log(`\nTOTAL unique places: ${rows.length}`);

// Emit Management-API-ready upsert chunks (the data REST endpoint is flaky
// from this environment, but api.supabase.com is reliable). Node handles JSON
// escaping; SQL string values are single-quote-escaped.
const sq = (s) => s == null ? 'NULL' : `'${String(s).replaceAll("'", "''")}'`;
const sarr = (a) => `ARRAY[${(a || []).map(sq).join(',')}]::text[]`;
const COLS =
  'slug,name,category,region,latitude,longitude,price_from,currency_code,' +
  'avg_visit_minutes,rating,user_rating_count,image_url,address,description,tags';
const SET = [
  'name', 'category', 'region', 'latitude', 'longitude', 'price_from',
  'avg_visit_minutes', 'rating', 'user_rating_count', 'image_url', 'address', 'tags',
].map((c) => `${c}=EXCLUDED.${c}`).join(',');

function buildInsert(chunk) {
  const values = chunk.map((r) =>
    `(${sq(r.slug)},${sq(r.name)},${sq(r.category)},${sq(r.region)},` +
    `${r.latitude},${r.longitude},${r.price_from},${sq(r.currency_code)},` +
    `${r.avg_visit_minutes},${r.rating},${r.user_rating_count},` +
    `${sq(r.image_url)},${sq(r.address)},${sq(r.description)},${sarr(r.tags)})`
  ).join(',');
  return `INSERT INTO mobile_map_places (${COLS}) VALUES ${values} ` +
    `ON CONFLICT (slug) DO UPDATE SET ${SET};`;
}

let idx = 0;
for (let i = 0; i < rows.length; i += 60) {
  const sql = buildInsert(rows.slice(i, i + 60));
  fs.writeFileSync(
    `tools/_mq${String(idx).padStart(3, '0')}.json`,
    JSON.stringify({ query: sql }),
  );
  idx++;
}
console.log(`Wrote ${idx} Management-API upsert chunks`);
