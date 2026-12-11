#!/bin/bash
set -euo pipefail

: "${CERTIFICATE_P12:?Configure MACOS_CERTIFICATE_P12 in repository secrets}"
: "${CERTIFICATE_PASSWORD:?Configure MACOS_CERTIFICATE_PASSWORD in repository secrets}"
certificate="$RUNNER_TEMP/fc-signing.p12"
keychain="$RUNNER_TEMP/fc-signing.keychain-db"
keychain_password="$(openssl rand -hex 32)"
echo "::add-mask::$keychain_password"
printf '%s' "$CERTIFICATE_P12" | base64 --decode > "$certificate"
security create-keychain -p "$keychain_password" "$keychain"
security set-keychain-settings -lut 21600 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"
security list-keychains -d user -s "$keychain" "$HOME/Library/Keychains/login.keychain-db"
security import "$certificate" -P "$CERTIFICATE_PASSWORD" -k "$keychain" -T /usr/bin/codesign
security find-identity -v -p codesigning "$keychain"
identity="$(security find-identity -v -p codesigning "$keychain" | sed -nE '/Developer ID Application:/s/.*[[:space:]]([A-F0-9]{40})[[:space:]].*/\1/p' | head -n 1)"
if [ -z "$identity" ]; then
  echo "Certificate must contain a valid Developer ID Application identity and private key." >&2
  exit 1
fi
security set-key-partition-list -S apple-tool:,apple:,codesign: -k "$keychain_password" "$keychain" >/dev/null
app="build/macos/Build/Products/Release/fastcat_ssh.app"
# Sign nested executable code before sealing the application bundle.
find "$app/Contents" -type f -print0 | while IFS= read -r -d '' file_path; do
  if file -b "$file_path" | grep -q 'Mach-O'; then
    codesign --force --timestamp --options runtime --keychain "$keychain" --sign "$identity" "$file_path"
  fi
done
find "$app/Contents/Frameworks" -depth -type d -name '*.framework' -print0 | while IFS= read -r -d '' framework; do
  codesign --force --timestamp --options runtime --keychain "$keychain" --sign "$identity" "$framework"
done
codesign --force --timestamp --options runtime --keychain "$keychain" --sign "$identity" --entitlements macos/Runner/Release.entitlements "$app"
codesign --verify --deep --strict --verbose=2 "$app"
