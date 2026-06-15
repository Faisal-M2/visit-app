#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Docker-free oversell stress test. Spins up a THROWAWAY native Postgres cluster,
# loads a byte-for-byte port of the production create_ticket_for_event RPC, fires
# concurrent bookings, and proves the event issues EXACTLY capacity tickets.
#
# Use this when Docker / Supabase-local is unavailable. It does NOT touch your
# existing databases — it creates and destroys its own temporary cluster.
#
# Usage:   bash scripts/stress/run_oversell_native.sh
# Tunables: CAP=100 CLIENTS=50 ATTEMPTS=2000 bash scripts/stress/run_oversell_native.sh
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

CAP="${CAP:-100}"
CLIENTS="${CLIENTS:-50}"
ATTEMPTS="${ATTEMPTS:-2000}"
THREADS="${THREADS:-8}"
PORT="${PORT:-55432}"

PG_BIN="${PG_BIN:-/c/Program Files/PostgreSQL/18/bin}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$(mktemp -d)/pgdata"
LOG="$DATA_DIR.log"
EVENT_ID='aaaaaaaa-0000-0000-0000-000000000001'

INITDB="$PG_BIN/initdb.exe"; PGCTL="$PG_BIN/pg_ctl.exe"
PSQL="$PG_BIN/psql.exe";     PGBENCH="$PG_BIN/pgbench.exe"

cleanup() {
  "$PGCTL" -D "$DATA_DIR" -m immediate stop >/dev/null 2>&1 || true
  rm -rf "$(dirname "$DATA_DIR")" >/dev/null 2>&1 || true
}
trap cleanup EXIT

psql_q() { "$PSQL" -h 127.0.0.1 -p "$PORT" -U postgres -d postgres -tA -c "$1"; }

echo "=============================================================="
echo " Ticketing oversell stress test  (native Postgres, no Docker)"
echo "   capacity         : $CAP"
echo "   concurrent users : $CLIENTS"
echo "   total attempts   : $ATTEMPTS"
echo "=============================================================="

echo "[1/4] Creating throwaway Postgres cluster ..."
mkdir -p "$DATA_DIR"
"$INITDB" -D "$DATA_DIR" -U postgres -A trust --encoding=UTF8 >/dev/null
"$PGCTL" -D "$DATA_DIR" -o "-p $PORT -c listen_addresses=127.0.0.1 -c max_connections=400" -l "$LOG" -w start >/dev/null

echo "[2/4] Loading production booking logic + seeding capacity-$CAP event ..."
"$PSQL" -h 127.0.0.1 -p "$PORT" -U postgres -d postgres -v cap="$CAP" -q -f "$HERE/harness_native.sql"

echo "[3/4] Firing $ATTEMPTS attempts across $CLIENTS concurrent clients ..."
"$PGBENCH" -h 127.0.0.1 -p "$PORT" -U postgres -d postgres \
  -n -f "$HERE/oversell.pgbench" -c "$CLIENTS" -j "$THREADS" -t "$((ATTEMPTS / CLIENTS))" \
  | sed 's/^/      /'

echo "[4/4] Verifying invariant ..."
ISSUED="$(psql_q "select count(*) from public.tickets where event_id = '$EVENT_ID'")"
DISTINCT_TOKENS="$(psql_q "select count(distinct qr_token) from public.tickets where event_id = '$EVENT_ID'")"
REJECTED=$(( ATTEMPTS - ISSUED ))

echo "--------------------------------------------------------------"
echo " RESULT"
echo "   tickets issued     : $ISSUED   (capacity = $CAP)"
echo "   rejected (sold out) : $REJECTED"
echo "   distinct qr tokens  : $DISTINCT_TOKENS   (must equal issued)"
echo "--------------------------------------------------------------"
if [ "$ISSUED" -eq "$CAP" ] && [ "$DISTINCT_TOKENS" -eq "$ISSUED" ]; then
  echo " PASS - issued exactly capacity, all tokens unique. No oversell."
  exit 0
else
  echo " FAIL - issued $ISSUED for capacity $CAP (tokens $DISTINCT_TOKENS)."
  exit 1
fi
