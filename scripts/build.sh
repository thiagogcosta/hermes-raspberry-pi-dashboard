#!/bin/bash
# Builds "Hermes Dashboard.app" from src/ and assets/.
# Usage: scripts/build.sh [output_dir]   (default: ./build)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/build}"
APP="$OUT/Hermes Dashboard.app"
VERSION="$(cat "$ROOT/VERSION")"

mkdir -p "$OUT"
rm -rf "$APP"
osacompile -o "$APP" "$ROOT/src/launcher.applescript"

cp "$ROOT/src/get-link.sh" "$APP/Contents/Resources/get-link.sh"
chmod +x "$APP/Contents/Resources/get-link.sh"
cp "$ROOT/assets/Hermes.icns" "$APP/Contents/Resources/applet.icns"
rm -f "$APP/Contents/Resources/Assets.car"   # would override applet.icns

PLIST="$APP/Contents/Info.plist"
pb() { /usr/libexec/PlistBuddy -c "$1" "$PLIST" 2>/dev/null; }
pb "Delete :CFBundleIconName" || true
for kv in "CFBundleIdentifier com.thiagogcosta.hermes-dashboard" \
          "CFBundleName Hermes Dashboard" \
          "CFBundleShortVersionString $VERSION" \
          "CFBundleVersion $VERSION"; do
  key="${kv%% *}"; val="${kv#* }"
  pb "Set :$key $val" || pb "Add :$key string $val"
done

codesign --force --deep -s - "$APP"
echo "Built: $APP ($VERSION)"
