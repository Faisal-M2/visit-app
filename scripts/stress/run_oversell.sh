#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Oversell / capacity concurrency stress test for the ticketing system.
#
# Fires CLIENTS concurrent booking attempts (ATTEMPTS total) at one event whose
# capacity is CAP, then proves the database issued EXACTLY CAP tickets — never
# more. This validates the SELECT ... FOR UPDATE row lock in
# create_ticket_for_event (no oversell under concurrency).
#
# SAFETY: runs ONLY against the LOCAL Supabase database. Never point this at
# production or a database holding real data.
#
# Usage:   bash scripts/stress/run_oversell.sh
# Tunables (env): CAP=100 CLIENTS=50 ATTEMPTS=2000 bash scripts/stress/run_oversell.sh
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

CAP="${CAP:-100}"
CLIENTS="${CLIENTS:-50}"
ATTEMPTS="${ATTEMPTS:-2000}"
THREADS="${THREADS:-8}"

# Local Supabase Postgres (defaults match `supabase start`).
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-54322}"
DB_USER="${DB_USER:-postgres}"
DB_NAME="${DB_NAME:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"

# Make the bundled Postgres client tools findable on Windows/Git-Bash.
PG_BIN="/c/Program Files/PostgreSQL/18/bin"
[ -d "$PG_BIN" ] && PATH="$PG_BIN:$PATH"
PSQL="${PSQL:-psql}"
PGBENCH="${PGBENCH:-pgbench}"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EVENT_ID='aaaaaaaa-0000-0000-0000-000000000001'

psql_q() { "$PSQL" -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -tA -c "$1"; }

echo "=============================================================="
echo " Ticketing oversell stress test"
echo "   capacity        : $CAP"
echo "   concurrent users: $CLIENTS"
echo "   total attempts  : $ATTEMPTS"
echo "=============================================================="

# 0. Preflight: is the local DB reachable?
if ! psql_q 'select 1' >/dev/null 2>&1; then
  echo "ERROR: cannot reach local Supabase DB at $DB_HOST:$DB_PORT." >&2
  echo "       Start it first:  npx supabase start   (needs Docker running)" >&2
  exit 2
fi

# 1. Seed the event + user + wrapper.
echo "[1/3] Seeding capacity-$CAP event ..."
"$PSQL" -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
  -v cap="$CAP" -q -f "$HERE/seed_oversell.sql"

# 2. Fire concurrent booking attempts.
echo "[2/3] Firing $ATTEMPTS attempts across $CLIENTS concurrent clients ..."
"$PGBENCH" -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
  -n -f "$HERE/oversell.pgbench" -c "$CLIENTS" -j "$THREADS" -t "$((ATTEMPTS / CLIENTS))" \
  | sed 's/^/      /'

# 3. Verify the invariant.
echo "[3/3] Verifying result ..."
ISSUED="$(psql_q "select count(*) from public.tickets where event_id = '$EVENT_ID'")"
REJECTED=$(( ATTEMPTS - ISSUED ))

echo "--------------------------------------------------------------"
echo " RESULT"
echo "   tickets issued  : $ISSUED   (capacity = $CAP)"
echo "   booked rejected : $REJECTED   (correctly turned away as sold-out)"
echo "--------------------------------------------------------------"
if [ "$ISSUED" -eq "$CAP" ]; then
  echo " ✅ PASS — issued exactly capacity. No oversell under concurrency."
  exit 0
else
  echo " ❌ FAIL — issued $ISSUED for capacity $CAP. Investigate the lock!"
  exit 1
fi
