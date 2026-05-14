#!/usr/bin/env bash
# Distributes a release build of QuotePro provider mobile to Firebase
# App Distribution.
#
# Usage:
#   scripts/distribute-firebase.sh                # uses existing AAB, group=providers
#   scripts/distribute-firebase.sh --build        # builds release APK first
#   scripts/distribute-firebase.sh --apk          # use APK instead of AAB
#   scripts/distribute-firebase.sh --build --apk  # build then distribute APK
#   scripts/distribute-firebase.sh --groups internal,providers
#   scripts/distribute-firebase.sh --testers ada@example.com,kola@example.com
#   scripts/distribute-firebase.sh --notes "Hot-fix for Google sign-in"
#   scripts/distribute-firebase.sh --notes-file release-notes.md
#
# Defaults:
#   * Distributes to the Firebase App Distribution group named "providers".
#     Create this group at: Firebase Console -> App Distribution -> Testers
#     and groups -> Add group. Pass --groups or --testers to override.
#   * Reads release notes from RELEASE_NOTES.md at repo root if it exists.
#   * Uses the AAB at build/app/outputs/bundle/release/app-release.aab.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${APP_ROOT}"

GOOGLE_SERVICES_JSON="android/app/google-services.json"
if [[ ! -f "${GOOGLE_SERVICES_JSON}" ]]; then
  echo "ERROR: ${GOOGLE_SERVICES_JSON} not found." >&2
  exit 1
fi

if ! command -v firebase >/dev/null 2>&1; then
  echo "ERROR: 'firebase' CLI not found. Install with:" >&2
  echo "  npm install -g firebase-tools" >&2
  exit 1
fi

if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: 'node' is required to read google-services.json." >&2
  exit 1
fi

APP_ID="$(node -e "
const j = require('./${GOOGLE_SERVICES_JSON}');
const a = j.client.find(c =>
  c.client_info.android_client_info.package_name === 'com.quotepro.provider_mobile');
if (!a) { console.error('App not found in google-services.json'); process.exit(1); }
console.log(a.client_info.mobilesdk_app_id);
")"

DO_BUILD=false
USE_APK=false
# NOTE: avoid the variable name `GROUPS` — bash reserves it as a read-only
# array of the current user's group IDs.
TESTER_GROUPS="providers"
TESTER_EMAILS=""
NOTES=""
NOTES_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build) DO_BUILD=true; shift ;;
    --apk) USE_APK=true; shift ;;
    --groups) TESTER_GROUPS="$2"; shift 2 ;;
    --testers) TESTER_EMAILS="$2"; shift 2 ;;
    --notes) NOTES="$2"; shift 2 ;;
    --notes-file) NOTES_FILE="$2"; shift 2 ;;
    -h|--help) sed -n '2,21p' "${BASH_SOURCE[0]}"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

if "${DO_BUILD}"; then
  if "${USE_APK}"; then
    echo "Building release APK..."
    flutter build apk --release
  else
    echo "Building release AAB..."
    flutter build appbundle --release
  fi
fi

if "${USE_APK}"; then
  ARTIFACT="build/app/outputs/flutter-apk/app-release.apk"
else
  ARTIFACT="build/app/outputs/bundle/release/app-release.aab"
fi

if [[ ! -f "${ARTIFACT}" ]]; then
  echo "ERROR: artifact not found at ${ARTIFACT}" >&2
  echo "Re-run with --build to produce it first." >&2
  exit 1
fi

ARTIFACT_BYTES=$(stat -f%z "${ARTIFACT}" 2>/dev/null || stat -c%s "${ARTIFACT}")
ARTIFACT_MB=$(awk "BEGIN { printf \"%.1f\", ${ARTIFACT_BYTES} / 1048576 }")

if [[ -z "${NOTES}" && -z "${NOTES_FILE}" && -f "RELEASE_NOTES.md" ]]; then
  NOTES_FILE="RELEASE_NOTES.md"
fi

CMD=(firebase appdistribution:distribute "${ARTIFACT}" --app "${APP_ID}")

if [[ -n "${TESTER_GROUPS}" ]]; then
  CMD+=(--groups "${TESTER_GROUPS}")
fi
if [[ -n "${TESTER_EMAILS}" ]]; then
  CMD+=(--testers "${TESTER_EMAILS}")
fi
if [[ -n "${NOTES}" ]]; then
  CMD+=(--release-notes "${NOTES}")
elif [[ -n "${NOTES_FILE}" ]]; then
  CMD+=(--release-notes-file "${NOTES_FILE}")
fi

cat <<EOF

Firebase App Distribution
-------------------------
  App ID:    ${APP_ID}
  Artifact:  ${ARTIFACT} (${ARTIFACT_MB} MB)
  Groups:    ${TESTER_GROUPS:-<none>}
  Testers:   ${TESTER_EMAILS:-<none>}
  Notes:     ${NOTES:-${NOTES_FILE:-<none>}}
EOF
echo
echo "Running: ${CMD[*]}"
echo

"${CMD[@]}"
