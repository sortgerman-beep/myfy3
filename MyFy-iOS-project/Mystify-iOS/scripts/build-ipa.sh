#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED="${ROOT}/.build/DerivedData"
APP="${DERIVED}/Build/Products/Release-iphoneos/Mystify.app"
IPA="${ROOT}/Mystify-iOS-unsigned.ipa"

cd "$ROOT"
xcodebuild \
  -project Mystify.xcodeproj \
  -scheme Mystify \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$DERIVED" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

rm -rf "$ROOT/.build/Payload"
mkdir -p "$ROOT/.build/Payload"
cp -R "$APP" "$ROOT/.build/Payload/Mystify.app"
(cd "$ROOT/.build" && /usr/bin/zip -qry "$IPA" Payload)
shasum -a 256 "$IPA"
echo "Created: $IPA"
