#!/usr/bin/env bash
set -euo pipefail

# Generates private Android release keys for signing builds (required for Play Integrity).
# Uses direct OpenSSL commands (avoiding named-pipe races in AOSP's interactive make_key).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
KEYS_DIR="$ROM_ROOT/keys/release-keys"

mkdir -p "$KEYS_DIR"
SUBJECT="/C=IN/ST=India/L=NewDelhi/O=SweetCustom/OU=Android/CN=SweetCustom/emailAddress=sweetcustom@localhost"

KEYS=(
    releasekey
    platform
    shared
    media
    networkstack
    sdk_sandbox
    bluetooth
    nfc
    testkey
    cts_uicc_2021
    cyngn-app
)

for key in "${KEYS[@]}"; do
    PK8="$KEYS_DIR/${key}.pk8"
    PEM="$KEYS_DIR/${key}.x509.pem"
    if [ ! -s "$PK8" ] || [ ! -s "$PEM" ]; then
        echo "Generating $key..."
        TMP_RSA="$(mktemp)"
        openssl genrsa -f4 2048 > "$TMP_RSA" 2>/dev/null
        openssl req -new -x509 -sha256 -key "$TMP_RSA" -out "$PEM" -days 10000 -subj "$SUBJECT"
        openssl pkcs8 -in "$TMP_RSA" -topk8 -outform DER -out "$PK8" -nocrypt
        rm -f "$TMP_RSA"
    fi
    if [ ! -s "$PK8" ] || [ ! -s "$PEM" ]; then
        echo "ERROR: Failed to generate non-empty key pair for $key"
        exit 1
    fi
done

echo "Release keys verified in $KEYS_DIR"
