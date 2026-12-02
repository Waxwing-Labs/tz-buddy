#!/usr/bin/env bash
# Builds TZ Buddy from source, installs it to /Applications, and opens it.
# Run again after `git pull` to update.
set -euo pipefail
cd "$(dirname "$0")"

major=$(sw_vers -productVersion | cut -d. -f1)
if (( major < 14 )); then
  echo "TZ Buddy needs macOS 14 (Sonoma) or later. This Mac is on $(sw_vers -productVersion)." >&2
  exit 1
fi

if ! xcrun --find swift >/dev/null 2>&1; then
  echo "Apple's developer tools aren't installed yet."
  echo "Run this, finish the installer that pops up, then run ./install.sh again:"
  echo
  echo "    xcode-select --install"
  exit 1
fi

./scripts/build.sh --install
open "/Applications/TZ Buddy.app"
echo
echo "Done. Look for the globe in your menu bar."
