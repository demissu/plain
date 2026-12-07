#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
xcodegen generate
xcodebuild -project plain.xcodeproj -scheme plain -configuration Release -destination 'platform=macOS,arch=arm64' -derivedDataPath build build
APP="$PWD/build/Build/Products/Release/plain.app"
test -f "$APP/Contents/Resources/AppIcon.icns"
codesign --verify --deep --strict "$APP"
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
ditto "$APP" "$STAGE/plain.app"
ln -s /Applications "$STAGE/Applications"
mkdir -p "$PWD/dist"
hdiutil create -ov -volname 'plain.' -srcfolder "$STAGE" -format UDZO "$PWD/dist/plain-1.0-arm64.dmg"
open "$PWD/dist"
