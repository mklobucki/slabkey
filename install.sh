#!/bin/sh
# SlabKey installer: curl -fsSL https://mklobucki.github.io/slabkey/install.sh | sh
# Downloads the latest release, puts SlabKey.app in /Applications and starts it.
set -eu

[ "$(uname -s)" = Darwin ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ] || { echo "SlabKey needs a Mac with an Apple chip (M1 or newer)" >&2; exit 1; }
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || { echo "SlabKey needs macOS 15 or newer" >&2; exit 1; }

URL="https://github.com/mklobucki/slabkey/releases/latest/download/SlabKey.zip"
DEST="/Applications/SlabKey.app"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading SlabKey..."
curl -fL --progress-bar "$URL" -o "$TMP/SlabKey.zip"
ditto -x -k "$TMP/SlabKey.zip" "$TMP"
[ -d "$TMP/SlabKey.app" ] || { echo "The download does not contain SlabKey.app" >&2; exit 1; }

# Quit a running copy before replacing it.
osascript -e 'tell application id "app.slabkey.mac" to quit' >/dev/null 2>&1 || true
sleep 1

echo "Installing to $DEST..."
if [ -w /Applications ]; then
  rm -rf "$DEST" && ditto "$TMP/SlabKey.app" "$DEST"
else
  sudo rm -rf "$DEST" && sudo ditto "$TMP/SlabKey.app" "$DEST"
fi

open "$DEST"
echo "Done. Look for the SlabKey icon in the menu bar."
