#!/usr/bin/env bash
# Generates an Android upload keystore for the QuotePro provider mobile app
# and wires `android/key.properties` so Gradle can sign release builds.
#
# Run from anywhere; the script always operates relative to itself.
# Passwords are read with `read -rs` so they never end up in shell history
# or chat logs.
#
# Outputs (all gitignored):
#   provider_mobile/android/app/quotepro-upload-key.jks
#   provider_mobile/android/key.properties
#
# Then prints the SHA-1 / SHA-256 fingerprints — register the SHA-1 with the
# Google Cloud Console Android OAuth client so Google Sign-in keeps working
# in release builds.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_DIR="$(cd "${SCRIPT_DIR}/../android" && pwd)"
KEYSTORE_PATH="${ANDROID_DIR}/app/quotepro-upload-key.jks"
KEY_PROPERTIES_PATH="${ANDROID_DIR}/key.properties"

if [[ -f "${KEYSTORE_PATH}" ]]; then
  echo "ERROR: a keystore already exists at:"
  echo "  ${KEYSTORE_PATH}"
  echo
  echo "Refusing to overwrite. If you intentionally want a new key:"
  echo "  1. Back up the existing one (Play Store updates require it FOREVER)."
  echo "  2. Delete or move it, then re-run this script."
  exit 1
fi

if ! command -v keytool >/dev/null 2>&1; then
  echo "ERROR: 'keytool' not found on PATH."
  echo "Install a JDK (the Android SDK includes one) and try again."
  exit 1
fi

echo "QuotePro upload keystore setup"
echo "------------------------------"
echo
echo "You'll be prompted for two passwords (keystore + key). Use the SAME"
echo "password for both unless you have a reason not to. Save these in a"
echo "password manager — losing them means you can never update the app"
echo "on Play Store."
echo

read -rp "Key alias [quotepro-upload]: " KEY_ALIAS
KEY_ALIAS="${KEY_ALIAS:-quotepro-upload}"

read -rp "Your name (CN, e.g. 'Adefemi Oseni'): " DN_CN
[[ -z "${DN_CN}" ]] && { echo "Name is required."; exit 1; }

read -rp "Organization (O) [QuotePro]: " DN_O
DN_O="${DN_O:-QuotePro}"

read -rp "City (L) [Lagos]: " DN_L
DN_L="${DN_L:-Lagos}"

read -rp "State / region (ST) [Lagos]: " DN_ST
DN_ST="${DN_ST:-Lagos}"

read -rp "Country code (C, 2 letters) [NG]: " DN_C
DN_C="${DN_C:-NG}"

echo
read -rsp "Keystore password (chars hidden): " STORE_PASSWORD
echo
[[ ${#STORE_PASSWORD} -lt 6 ]] && { echo "Password must be at least 6 characters."; exit 1; }

read -rsp "Confirm keystore password: " STORE_PASSWORD_CONFIRM
echo
[[ "${STORE_PASSWORD}" != "${STORE_PASSWORD_CONFIRM}" ]] && { echo "Passwords don't match."; exit 1; }

read -rsp "Key password (press Enter to reuse keystore password): " KEY_PASSWORD
echo
KEY_PASSWORD="${KEY_PASSWORD:-${STORE_PASSWORD}}"

DN="CN=${DN_CN}, O=${DN_O}, L=${DN_L}, ST=${DN_ST}, C=${DN_C}"
echo
echo "Generating 4096-bit RSA key, valid for ~27 years (10000 days)..."
keytool -genkeypair \
  -v \
  -keystore "${KEYSTORE_PATH}" \
  -alias "${KEY_ALIAS}" \
  -keyalg RSA \
  -keysize 4096 \
  -validity 10000 \
  -storetype PKCS12 \
  -storepass "${STORE_PASSWORD}" \
  -keypass "${KEY_PASSWORD}" \
  -dname "${DN}"

cat > "${KEY_PROPERTIES_PATH}" <<EOF
storePassword=${STORE_PASSWORD}
keyPassword=${KEY_PASSWORD}
keyAlias=${KEY_ALIAS}
storeFile=app/quotepro-upload-key.jks
EOF
chmod 600 "${KEY_PROPERTIES_PATH}"

echo
echo "Keystore:        ${KEYSTORE_PATH}"
echo "key.properties:  ${KEY_PROPERTIES_PATH}"
echo
echo "Both files are gitignored. Back up the keystore to a SECURE location"
echo "(password manager / encrypted disk). Without it you cannot ship app"
echo "updates to Play Store."
echo
echo "Fingerprints to register with the Google Cloud Console Android"
echo "OAuth client (so Google Sign-in works in release builds):"
echo "----------------------------------------------------------"
keytool -list -v \
  -keystore "${KEYSTORE_PATH}" \
  -alias "${KEY_ALIAS}" \
  -storepass "${STORE_PASSWORD}" \
  | grep -E 'SHA1:|SHA-1:|SHA256:|SHA-256:'
echo "----------------------------------------------------------"
echo
echo "Done. Next:"
echo "  1. Copy the SHA1 line above and add it to your Google Cloud Console"
echo "     OAuth 2.0 Android client (package: com.quotepro.provider_mobile)."
echo "  2. Run: flutter build appbundle --release"
