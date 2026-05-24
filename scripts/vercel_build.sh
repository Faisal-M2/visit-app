#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.35.5}"
FLUTTER_HOME="${FLUTTER_HOME:-$PWD/.vercel_flutter}"

if [[ ! -x "$FLUTTER_HOME/bin/flutter" ]]; then
  rm -rf "$FLUTTER_HOME"
  git clone https://github.com/flutter/flutter.git \
    --branch "$FLUTTER_VERSION" \
    --depth 1 \
    "$FLUTTER_HOME"
fi

export PATH="$FLUTTER_HOME/bin:$FLUTTER_HOME/bin/cache/dart-sdk/bin:$PATH"

flutter config --enable-web
flutter --version

if [[ -z "${SUPABASE_URL:-}" || -z "${SUPABASE_ANON_KEY:-}" ]]; then
  echo "Missing required Vercel environment variables: SUPABASE_URL and SUPABASE_ANON_KEY" >&2
  exit 1
fi

cat > .env <<ENV
SUPABASE_URL=${SUPABASE_URL}
SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}
MOYASAR_PUBLISHABLE_KEY=${MOYASAR_PUBLISHABLE_KEY:-}
MOYASAR_APPLE_PAY_MERCHANT_ID=${MOYASAR_APPLE_PAY_MERCHANT_ID:-}
MOYASAR_APPLE_PAY_LABEL=${MOYASAR_APPLE_PAY_LABEL:-Visit Sharqia}
ENV

flutter pub get

build_args=(--release --base-href=/ --pwa-strategy=none)

if [[ -n "${MOYASAR_PUBLISHABLE_KEY:-}" ]]; then
  build_args+=("--dart-define=MOYASAR_PUBLISHABLE_KEY=${MOYASAR_PUBLISHABLE_KEY}")
fi

if [[ -n "${MOYASAR_APPLE_PAY_MERCHANT_ID:-}" ]]; then
  build_args+=("--dart-define=MOYASAR_APPLE_PAY_MERCHANT_ID=${MOYASAR_APPLE_PAY_MERCHANT_ID}")
fi

build_args+=("--dart-define=MOYASAR_APPLE_PAY_LABEL=${MOYASAR_APPLE_PAY_LABEL:-Visit Sharqia}")

flutter build web "${build_args[@]}"
