#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

xcodegen generate

xcodebuild \
  -project plain.xcodeproj \
  -scheme plain \
  -configuration Release \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath build \
  build

APP="$PWD/build/Build/Products/Release/plain.app"
DEST="$HOME/Applications/plain.app"

codesign --verify --deep --strict "$APP"

osascript -e 'tell application id "com.furkaneldem.plain" to quit' 2>/dev/null || true

mkdir -p "$HOME/Applications"

rm -rf "$DEST"
ditto "$APP" "$DEST"

open "$DEST"
