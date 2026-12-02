#!/usr/bin/env bash
# Builds "TZ Buddy.app" into ./build using only the Swift toolchain (no Xcode needed).
#   scripts/build.sh            build the app
#   scripts/build.sh --install  also copy it to /Applications
set -euo pipefail
cd "$(dirname "$0")/.."

# Build, hiding a harmless linker warning that the Command Line Tools print.
set +e
swift build -c release 2>&1 | grep -v "ld: warning: search path"
status=${PIPESTATUS[0]}
set -e
if [[ $status -ne 0 ]]; then
  echo "Build failed." >&2
  exit 1
fi
BIN="$(swift build -c release --show-bin-path)/TZBuddy"

APP="build/TZ Buddy.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/TZBuddy"
cp Resources/Info.plist "$APP/Contents/Info.plist"
if [[ -f Resources/AppIcon.icns ]]; then
  cp Resources/AppIcon.icns "$APP/Contents/Resources/"
fi
codesign --force --sign - "$APP" >/dev/null 2>&1

echo "Built $APP"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x TZBuddy 2>/dev/null || true
  rm -rf "/Applications/TZ Buddy.app"
  cp -R "$APP" /Applications/
  echo "Installed to /Applications/TZ Buddy.app"
fi
