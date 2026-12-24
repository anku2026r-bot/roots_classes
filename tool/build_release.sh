#!/usr/bin/env bash
# Build a signed Android App Bundle for the Google Play Console.
#
#   ./tool/build_release.sh https://api.rootsclasses.com
#
# The backend address is required. Shipping a build that still points at
# localhost would give every tester an app that cannot reach a server, so this
# script refuses to do it.
set -euo pipefail

cd "$(dirname "$0")/.."

API_BASE_URL="${1:-}"

if [[ -z "$API_BASE_URL" ]]; then
  echo "error: pass the live backend address, e.g." >&2
  echo "  ./tool/build_release.sh https://api.rootsclasses.com" >&2
  exit 1
fi

if [[ "$API_BASE_URL" == *localhost* || "$API_BASE_URL" == *127.0.0.1* ]]; then
  echo "error: '$API_BASE_URL' is a local address. No phone can reach it." >&2
  exit 1
fi

if [[ "$API_BASE_URL" != https://* ]]; then
  echo "error: '$API_BASE_URL' is not https. Android blocks plain http by" >&2
  echo "       default, and Play flags it. Use an https address." >&2
  exit 1
fi

if [[ ! -f android/key.properties ]]; then
  echo "error: android/key.properties is missing, so the build cannot be" >&2
  echo "       signed with the upload key." >&2
  exit 1
fi

VERSION="$(grep '^version:' pubspec.yaml | awk '{print $2}')"

echo "==> App      : Roots Classes (com.rootsclasses.learning)"
echo "==> Version  : $VERSION"
echo "==> Backend  : $API_BASE_URL"
echo

flutter clean
flutter pub get
flutter build appbundle --release --dart-define=API_BASE_URL="$API_BASE_URL"

AAB="build/app/outputs/bundle/release/app-release.aab"

echo
echo "==> Built: $(pwd)/$AAB"
ls -lh "$AAB"
