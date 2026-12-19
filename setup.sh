#!/usr/bin/env bash
# Rove macOS — one-shot: wipe Roblox, reinstall the pinned build, install Rove,
# install + launch Vesper (the editor with the Execute button).
#
#   curl -fsSL https://raw.githubusercontent.com/alexkkork/rove-mac/main/setup.sh | bash
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/alexkkork/rove-mac/main"
VESPER_URL="https://github.com/alexkkork/rove-mac/releases/download/v1/Vesper.app.zip"
VERSION="version-946bb971ab374656"   # Roblox 0.751.0.7511587 (arm64) — matches the dylib offsets
ROBLOX_URL="https://setup.rbxcdn.com/mac/arm64/${VERSION}-RobloxPlayer.zip"
APP="/Applications/Roblox.app"
VESPER="/Applications/Vesper.app"

c(){ printf '\033[1;36m==>\033[0m %s\n' "$1"; }
die(){ printf '\033[31m✖\033[0m %s\n' "$1" >&2; exit 1; }

[ "$(uname -m)" = "arm64" ] || die "Apple Silicon (arm64) only."
TEMP="$(mktemp -d)"; trap 'rm -rf "$TEMP"' EXIT

c "Stopping and deleting current Roblox"
killall -9 RobloxPlayer 2>/dev/null || true
rm -rf "$APP"

c "Downloading Roblox 0.751.0.7511587 (arm64) from Roblox CDN (~160 MB)"
curl -# -L "$ROBLOX_URL" -o "$TEMP/rbx.zip"
unzip -oq "$TEMP/rbx.zip" -d "$TEMP"
[ -d "$TEMP/RobloxPlayer.app" ] || die "Roblox download/unzip failed."
mv "$TEMP/RobloxPlayer.app" "$APP"
xattr -cr "$APP" 2>/dev/null || true

c "Installing Rove (single-image libmimalloc.3.dylib)"
curl -fsSL "$REPO_RAW/libmimalloc.3.dylib" -o "$APP/Contents/MacOS/libmimalloc.3.dylib"
curl -fsSL "$REPO_RAW/send.py" -o "$HOME/rove-send.py" 2>/dev/null || true
codesign --remove-signature "$APP/Contents/MacOS/RobloxPlayer" 2>/dev/null || true
codesign --force --sign - "$APP/Contents/MacOS/libmimalloc.3.dylib"
codesign --force --deep --sign - "$APP"

c "Downloading + installing Vesper.app (~106 MB)"
curl -# -L "$VESPER_URL" -o "$TEMP/Vesper.zip"
rm -rf "$VESPER"
ditto -x -k "$TEMP/Vesper.zip" "$TEMP/vx"
VAPP="$(find "$TEMP/vx" -maxdepth 2 -name 'Vesper.app' | head -1)"
[ -n "$VAPP" ] || die "Vesper unzip failed."
mv "$VAPP" "$VESPER"
xattr -cr "$VESPER" 2>/dev/null || true
codesign --force --deep --sign - "$VESPER" 2>/dev/null || true

c "Launching Roblox + Vesper"
open -a "$APP"
open -a "$VESPER"

echo
c "Done. Log into Roblox, join any game, then press Execute in Vesper."
echo "    (CLI alternative: python3 ~/rove-send.py yourscript.lua)"
