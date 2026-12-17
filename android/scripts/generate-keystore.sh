#!/usr/bin/env bash
# ==============================================================================
# Generate Google Play Upload Keystore for "Pew Pew Space Shoot Shoot"
# Atomic Philosophy LLC — com.atomicphilosophy.pewpew
#
# Safety:
#   - Writes the keystore OUTSIDE this git repository by default:
#       $HOME/atomic-philosophy-secrets/pewpew-upload-keystore.jks
#   - Sets restrictive permissions (chmod 600).
#   - Prints the single-line base64 string for GitHub Secret:
#       ANDROID_KEYSTORE_BASE64
#   - NEVER commit the .jks file or passwords to GitHub!
# ==============================================================================
set -euo pipefail

KEYSTORE_DIR="${1:-$HOME/atomic-philosophy-secrets}"
KEYSTORE_FILE="${KEYSTORE_DIR}/pewpew-upload-keystore.jks"
KEY_ALIAS="${ANDROID_KEY_ALIAS:-pewpew-upload}"
DNAME="${KEYSTORE_DNAME:-CN=Atomic Philosophy LLC, OU=Games, O=Atomic Philosophy LLC, L=Austin, ST=TX, C=US}"

if ! command -v keytool >/dev/null 2>&1; then
  echo "ERROR: 'keytool' not found."
  echo "Install a JDK (Java 17+) first:"
  echo "  macOS (Homebrew): brew install --cask temurin@17"
  exit 1
fi

mkdir -p "$KEYSTORE_DIR"
chmod 700 "$KEYSTORE_DIR"

if [[ -f "$KEYSTORE_FILE" ]]; then
  echo "ERROR: Keystore already exists at:"
  echo "  $KEYSTORE_FILE"
  echo "Refusing to overwrite an existing upload keystore."
  echo "If you genuinely want a new one, move or delete the existing file first."
  exit 1
fi

echo "=================================================================="
echo " Creating Google Play Upload Keystore (PKCS12 / RSA 4096)"
echo " Output : $KEYSTORE_FILE"
echo " Alias  : $KEY_ALIAS"
echo "=================================================================="
echo ""
echo "Choose a strong password (save it in 1Password / Apple Passwords!)."
read -r -s -p "Keystore password (min 8 chars): " STORE_PASS
echo ""
read -r -s -p "Confirm keystore password:       " STORE_PASS_CONFIRM
echo ""

if [[ ${#STORE_PASS} -lt 8 ]]; then
  echo "ERROR: Password must be at least 8 characters."
  exit 1
fi

if [[ "$STORE_PASS" != "$STORE_PASS_CONFIRM" ]]; then
  echo "ERROR: Passwords do not match."
  exit 1
fi

# Note: PKCS12 recommends identical storepass and keypass for Java/Android tooling.
KEY_PASS="$STORE_PASS"

keytool -genkeypair \
  -v \
  -storetype PKCS12 \
  -keystore "$KEYSTORE_FILE" \
  -alias "$KEY_ALIAS" \
  -keyalg RSA \
  -keysize 4096 \
  -validity 10000 \
  -storepass "$STORE_PASS" \
  -keypass "$KEY_PASS" \
  -dname "$DNAME"

chmod 600 "$KEYSTORE_FILE"

echo ""
echo "=================================================================="
echo " Upload Keystore Created Successfully!"
echo "=================================================================="
echo "File location: $KEYSTORE_FILE"
echo ""
echo "--- Upload Key SHA-256 Fingerprint (for reference) ---"
keytool -list -v \
  -keystore "$KEYSTORE_FILE" \
  -alias "$KEY_ALIAS" \
  -storepass "$STORE_PASS" | grep -E "SHA256:" || true

echo ""
echo "NOTE: For docs/.well-known/assetlinks.json, use the Google Play"
echo "      APP SIGNING SHA-256 from Play Console (Setup -> App signing)"
echo "      after your first .aab upload — NOT this upload key!"
echo ""
echo "--- GitHub Actions Secrets to Add ---"
echo "  1. ANDROID_KEY_ALIAS         = $KEY_ALIAS"
echo "  2. ANDROID_KEYSTORE_PASSWORD = (the password you just entered)"
echo "  3. ANDROID_KEY_PASSWORD      = (same password)"
echo "  4. ANDROID_KEYSTORE_BASE64   = (copy single line below, or run pbcopy command)"
echo ""

if [[ "$(uname -s)" == "Darwin" ]]; then
  BASE64_OUT="$(base64 -i "$KEYSTORE_FILE" | tr -d '\n')"
  echo "macOS shortcut — run this to copy ANDROID_KEYSTORE_BASE64 straight to clipboard:"
  echo "  base64 -i \"$KEYSTORE_FILE\" | tr -d '\n' | pbcopy"
else
  BASE64_OUT="$(base64 -w 0 "$KEYSTORE_FILE")"
  echo "Linux shortcut — print ANDROID_KEYSTORE_BASE64:"
  echo "  base64 -w 0 \"$KEYSTORE_FILE\""
fi

echo ""
echo "Base64 length: ${#BASE64_OUT} characters (keep your terminal history clean)."
echo "Back up $KEYSTORE_FILE to an encrypted password manager or iCloud Vault!"
