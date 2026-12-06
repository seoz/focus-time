#!/usr/bin/env bash
# Builds "Focus Time.app" into ./build
#   ./build.sh            build only
#   ./build.sh --open     build and launch
#   ./build.sh --install  build, copy to /Applications and launch
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Focus Time"
EXEC_NAME="FocusTime"
BUILD_DIR="build"
APP="$BUILD_DIR/$APP_NAME.app"

echo "==> Compiling (release)…"
swift build -c release
BIN_DIR="$(swift build -c release --show-bin-path)"

echo "==> Assembling $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/$EXEC_NAME" "$APP/Contents/MacOS/$EXEC_NAME"
cp Resources/Info.plist "$APP/Contents/Info.plist"

echo "==> Generating app icon…"
ICONSET="$BUILD_DIR/AppIcon.iconset"
rm -rf "$ICONSET"
if swift scripts/make-icon.swift "$ICONSET" >/dev/null \
   && iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"; then
  echo "    icon ok"
else
  echo "    (icon generation skipped)"
fi

echo "==> Signing (ad-hoc)…"
codesign --force --deep --sign - "$APP"

case "${1:-}" in
  --install)
    pkill -x "$EXEC_NAME" 2>/dev/null || true
    rm -rf "/Applications/$APP_NAME.app"
    cp -R "$APP" /Applications/
    APP="/Applications/$APP_NAME.app"
    open "$APP"
    ;;
  --open)
    pkill -x "$EXEC_NAME" 2>/dev/null || true
    open "$APP"
    ;;
esac

echo "Done: $APP"
