#!/usr/bin/env bash
# Rove (macOS, Apple Silicon) one-shot installer.
#
# Downloads the exact Roblox build these offsets are locked to (0.751.0.7511587,
# arm64) straight from Roblox's own CDN, then swaps in the single-image
# libmimalloc.3.dylib (mimalloc v3.1.6 + Rove folded into one file). No separate
# injector, no extra dylib. Rove then listens on a loopback socket, first free
# port in 127.0.0.1:7243-7248.
#
# Run it either way:
#   curl -fsSL https://raw.githubusercontent.com/alexkkork/rove-mac/main/install.sh | bash
#   # or:  git clone https://github.com/alexkkork/rove-mac && cd rove-mac && ./install.sh
set -euo pipefail

VERSION="version-946bb971ab374656"   # == Roblox 0.751.0.7511587 (arm64)
URL="https://setup.rbxcdn.com/mac/arm64/${VERSION}-RobloxPlayer.zip"
REPO_RAW="https://raw.githubusercontent.com/alexkkork/rove-mac/main"
APP="/Applications/Roblox.app"

# Script dir when run from a file; empty when piped through `curl | bash`.
HERE=""
if [ -n "${BASH_SOURCE:-}" ] && [ -f "${BASH_SOURCE:-}" ]; then
  HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

c(){ printf '\033[1;36m==>\033[0m %s\n' "$1"; }
die(){ printf '\033[31m✖\033[0m %s\n' "$1" >&2; exit 1; }

[ "$(uname -m)" = "arm64" ] || die "Apple Silicon (arm64) only — this dylib is arm64."

TEMP="$(mktemp -d)"; trap 'rm -rf "$TEMP"' EXIT

# Use the dylib next to the script if present (cloned repo); otherwise fetch it
# from GitHub so the piped one-liner works with nothing on disk.
if [ -n "$HERE" ] && [ -f "$HERE/libmimalloc.3.dylib" ]; then
  DYLIB="$HERE/libmimalloc.3.dylib"
else
  c "Fetching Rove (libmimalloc.3.dylib) from GitHub"
  curl -fsSL "$REPO_RAW/libmimalloc.3.dylib" -o "$TEMP/libmimalloc.3.dylib" || die "failed to download libmimalloc.3.dylib"
  DYLIB="$TEMP/libmimalloc.3.dylib"
fi
[ -s "$DYLIB" ] || die "libmimalloc.3.dylib missing/empty"

c "Stopping any running Roblox"
killall -9 RobloxPlayer 2>/dev/null || true

c "Removing old Roblox (if any)"
[ -e "$APP" ] && rm -rf "$APP"

c "Downloading Roblox 0.751.0.7511587 (arm64) from Roblox CDN (~160 MB)"
curl -# -L "$URL" -o "$TEMP/RobloxPlayer.zip"
unzip -oq "$TEMP/RobloxPlayer.zip" -d "$TEMP"
[ -d "$TEMP/RobloxPlayer.app" ] || die "download/unzip failed (no RobloxPlayer.app)"
mv "$TEMP/RobloxPlayer.app" "$APP"
xattr -cr "$APP" 2>/dev/null || true

c "Installing Rove (single-image libmimalloc.3.dylib)"
cp -f "$DYLIB" "$APP/Contents/MacOS/libmimalloc.3.dylib"

c "Signing (ad-hoc)"
codesign --remove-signature "$APP/Contents/MacOS/RobloxPlayer" 2>/dev/null || true
codesign --force --sign - "$APP/Contents/MacOS/libmimalloc.3.dylib"
codesign --force --deep --sign - "$APP"

c "Done. Launch Roblox, log in, join any game, then send scripts with send.py:"
if [ -n "$HERE" ] && [ -f "$HERE/send.py" ]; then
  echo "      python3 '$HERE/send.py' yourscript.lua"
else
  echo "      curl -fsSL $REPO_RAW/send.py -o ~/rove-send.py"
  echo "      python3 ~/rove-send.py yourscript.lua      # or:  echo 'print(\"hi\")' | python3 ~/rove-send.py -"
fi
